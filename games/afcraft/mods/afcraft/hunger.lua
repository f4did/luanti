local MAX = 20
local hud, value = {}, {}

local function survival(name)
	return not core.is_creative_enabled(name) and core.settings:get_bool("enable_damage")
end

local function set(player, v)
	local name = player:get_player_name()
	value[name] = math.max(0, math.min(MAX, v))
	player:get_meta():set_int("afcraft:hunger", value[name] + 1)
	if hud[name] then player:hud_change(hud[name], "number", value[name]) end
end

local function food(name, desc, amount)
	core.register_craftitem("afcraft:" .. name, {description = desc, af_cat = "item", inventory_image = "af_" .. name .. ".png",
		on_use = function(stack, user)
			local n = user and user:get_player_name()
			if not n or not value[n] or not survival(n) or value[n] >= MAX then return stack end
			set(user, value[n] + amount)
			core.sound_play("af_eat", {to_player = n, gain = 0.8}, true)
			stack:take_item()
			return stack
		end})
end
food("apple", "Apple", 3); food("bread", "Bread", 6); food("raw_meat", "Raw Meat", 2); food("cooked_meat", "Cooked Meat", 8)
food("egg", "Egg", 1); food("baked_egg", "Baked Egg", 4)

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	if not survival(name) then return end
	local stored = player:get_meta():get_int("afcraft:hunger")
	value[name] = stored > 0 and stored - 1 or MAX
	hud[name] = player:hud_add({type = "statbar", position = {x = 0.5, y = 1}, text = "af_food.png",
		text2 = "af_food_gone.png", number = value[name], item = MAX, direction = 0,
		size = {x = 24, y = 24}, offset = {x = 25, y = -(48 + 24 + 16)}})
end)
core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	hud[name], value[name] = nil, nil
end)
core.register_on_respawnplayer(function(player)
	if value[player:get_player_name()] then set(player, MAX) end
end)

afcraft.hunger = {
	get = function(name) return value[name] end,
	add = function(player, n) local v = value[player:get_player_name()] if v then set(player, v + n) end end,
	full = MAX}

local drain, heal = 0, 0
core.register_globalstep(function(dt)
	drain, heal = drain + dt, heal + dt
	local d, h = drain >= 45, heal >= 4
	if d then drain = 0 end
	if h then heal = 0 end
	if not (d or h) then return end
	for _, player in ipairs(core.get_connected_players()) do
		local name = player:get_player_name()
		local v, hp = value[name], player:get_hp()
		if v and hp > 0 then
			if d then set(player, v - 1); v = value[name] end
			if h and v == 0 and hp > 1 then player:set_hp(hp - 1)
			elseif h and v >= 16 and hp < 20 then player:set_hp(hp + 1) end
		end
	end
end)
