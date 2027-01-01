-- What makes AFCRAFT its own: weight, looks, thirst, cold, the Sky Hook and village life.
for _, n in ipairs({"snow", "snowy_grass"}) do core.override_item("afcraft:" .. n, {sounds = afcraft.sounds.snow}) end
core.override_item("afcraft:iron_block", {sounds = afcraft.sounds.metal})

local function survival(name)
	return not core.is_creative_enabled(name) and core.settings:get_bool("enable_damage")
end
local function say(name, text) core.chat_send_player(name, text) end

---------------------------------------------------------------- weight and looks
local function dress(player)
	local meta = player:get_meta()
	local g = meta:get_string("afcraft:gender") == "f" and "f" or "m"
	local coat = meta:get_int("afcraft:coat") == 1 and "_coat" or ""
	local skin = "af_player_" .. g .. coat .. ".png"
	player:set_properties({visual = "mesh", mesh = "af_player_" .. g .. ".glb",
		textures = {skin, skin, skin, skin, skin}, visual_size = {x = 10, y = 10}})
end

local function choose(name)
	local fs = {"formspec_version[6]size[9,7.6]style_type[label;font=bold;font_size=+6]label[0.6,0.75;Choose your character]" ..
		"style_type[label;font=normal;font_size=+0]box[0.6,1.2;1.6,0.07;#ffc348]"}
	for i, g in ipairs({{"m", "Male"}, {"f", "Female"}}) do
		local x = 0.6 + (i - 1) * 4.05
		fs[#fs + 1] = ("image[%f,1.55;3.75,4.1;af_btn.png;15]image[%f,1.7;2.28,3.8;af_portrait_%s.png]" ..
			"button_exit[%f,5.85;3.75,0.9;%s;%s]"):format(x, x + 0.73, g[1], x, g[1], g[2])
	end
	fs[#fs + 1] = "label[0.6,7.15;Change it any time with /character]"
	core.show_formspec(name, "afcraft:looks", table.concat(fs))
end
core.register_chatcommand("character", {description = "Choose male or female", func = function(name) choose(name) return true end})

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	-- heavier than the engine default: quicker falls, same one-block jump
	player:set_physics_override({gravity = 1.3, jump = 1.13, acceleration_air = 0.8})
	dress(player)
	-- new players are asked after the welcome screen; others shortly after joining
	local meta = player:get_meta()
	if meta:get_string("afcraft:gender") == "" and meta:get_int("afcraft:welcomed") == 1 then
		core.after(3, function() if core.get_player_by_name(name) then choose(name) end end)
	end
end)

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname == "afcraft:welcome" and fields.quit and player:get_meta():get_string("afcraft:gender") == "" then
		local name = player:get_player_name()
		core.after(0.3, function() if core.get_player_by_name(name) then choose(name) end end)
	end
	if formname ~= "afcraft:looks" then return end
	local g = fields.m and "m" or fields.f and "f"
	if g then player:get_meta():set_string("afcraft:gender", g); dress(player) end
	return true
end)

---------------------------------------------------------------- thirst
local MAX = 20
local water, bar = {}, {}
local function set_water(player, v)
	local name = player:get_player_name()
	water[name] = math.max(0, math.min(MAX, v))
	player:get_meta():set_int("afcraft:water", water[name] + 1)
	if bar[name] then player:hud_change(bar[name], "number", water[name]) end
end

afcraft.thirst = {
	get = function(name) return water[name] end,
	add = function(player, n) local v = water[player:get_player_name()] if v then set_water(player, v + n) end end,
	full = MAX}

local function is_water(name) return core.get_item_group(name, "water") > 0 end
local function flask(name, desc, image, on_use)
	core.register_craftitem("afcraft:" .. name, {description = desc, af_cat = "item", inventory_image = image,
		liquids_pointable = true, on_use = on_use, stack_max = 1})
end
local function pointed_water(pointed)
	return pointed.type == "node" and is_water(core.get_node(pointed.under).name)
end
flask("flask_empty", "Empty Flask\nUse on water to fill.", "af_flask_empty.png", function(stack, user, pointed)
	if user and pointed_water(pointed) then return ItemStack("afcraft:flask_full") end
	return stack
end)
flask("flask_full", "Water Flask\nUse to drink.", "af_flask_full.png", function(stack, user, pointed)
	local name = user and user:get_player_name()
	if not (name and water[name]) or water[name] >= MAX then return stack end
	set_water(user, water[name] + 10)
	core.sound_play("af_eat", {to_player = name, gain = 0.6, pitch = 0.7}, true)
	return ItemStack("afcraft:flask_empty")
end)
core.register_craft({output = "afcraft:flask_empty", recipe = {{"group:planks", "", "group:planks"}, {"", "group:planks", ""}}})

local apple = core.registered_items["afcraft:apple"].on_use
core.override_item("afcraft:apple", {on_use = function(stack, user, pointed)
	local name = user and user:get_player_name()
	local before = stack:get_count()
	local result = apple(stack, user, pointed)
	-- juicy: an apple also quenches a little, even on a full stomach
	if name and water[name] and water[name] < MAX then
		set_water(user, water[name] + 2)
		if result:get_count() == before then result:take_item() end
	end
	return result
end})

---------------------------------------------------------------- cold
core.register_craftitem("afcraft:coat", {description = "Warm Coat\nUse to put on or take off.", af_cat = "item",
	inventory_image = "af_coat.png", stack_max = 1,
	on_use = function(stack, user)
		if not user then return stack end
		local meta = user:get_meta()
		local on = meta:get_int("afcraft:coat") == 1 and 0 or 1
		meta:set_int("afcraft:coat", on)
		dress(user)
		say(user:get_player_name(), on == 1 and "You put the warm coat on." or "You took the coat off.")
		return stack
	end})
local F = "group:fabric"
core.register_craft({output = "afcraft:coat", recipe = {{F, "", F}, {F, F, F}, {F, F, F}}})

-- you keep the coat on only while you still carry one
local function warm(player, pos)
	if player:get_meta():get_int("afcraft:coat") == 1 and player:get_inventory():contains_item("main", "afcraft:coat") then return true end
	return core.find_node_near(pos, 4, {"afcraft:torch", "afcraft:furnace_lit", "afcraft:lamp"}, true) ~= nil
end
local function freezing(pos)
	local b = core.get_biome_data(pos)
	local n = b and core.get_biome_name(b.biome)
	if n == "snow" or n == "taiga" then return true end
	-- winter is cold everywhere under the open sky
	return afcraft.world and afcraft.world.season() == "winter" and core.get_node_light(pos, 0.5) == 15
end

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	if not survival(name) then return end
	local meta = player:get_meta()
	local stored = meta:get_int("afcraft:water")
	water[name] = stored > 0 and stored - 1 or MAX
	bar[name] = player:hud_add({type = "statbar", position = {x = 0.5, y = 1}, text = "af_drop.png",
		text2 = "af_drop_gone.png", number = water[name], item = MAX, direction = 0,
		size = {x = 24, y = 24}, offset = {x = 25, y = -(48 + 48 + 16 + 4)}})
	if stored == 0 then player:get_inventory():add_item("main", "afcraft:flask_full") end
end)
core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	water[name], bar[name] = nil, nil
end)
core.register_on_respawnplayer(function(player)
	if water[player:get_player_name()] then set_water(player, MAX) end
end)

local drink, hurt, chill, cold_timer = 0, 0, {}, 0
core.register_globalstep(function(dt)
	drink, hurt, cold_timer = drink + dt, hurt + dt, cold_timer + dt
	local d, h, c = drink >= 40, hurt >= 5, cold_timer >= 2
	if d then drink = 0 end
	if h then hurt = 0 end
	if c then cold_timer = 0 end
	if not (d or h or c) then return end
	for _, player in ipairs(core.get_connected_players()) do
		local name, hp = player:get_player_name(), player:get_hp()
		if water[name] and hp > 0 then
			local pos = vector.round(player:get_pos())
			if d then
				local b = core.get_biome_data(pos)
				set_water(player, water[name] - ((b and b.heat > 75) and 2 or 1))
			end
			if h and water[name] == 0 and hp > 1 then player:set_hp(hp - 1) end
			if c then
				if freezing(pos) and not warm(player, pos) then
					chill[name] = (chill[name] or 0) + 2
					if chill[name] == 2 then say(name, "It is freezing. Wear a Warm Coat or stay near a torch.") end
					if chill[name] >= 30 and chill[name] % 8 == 0 and player:get_hp() > 4 then player:set_hp(player:get_hp() - 1) end
				else
					chill[name] = nil
				end
			end
		end
	end
end)

---------------------------------------------------------------- Sky Hook
local ready, soft = {}, {}
local SPEED = 24

-- the player rides an invisible carrier along the line to the hook point
core.register_entity("afcraft:hook_ride", {
	initial_properties = {visual = "sprite", textures = {"blank.png"}, is_visible = false, physical = false,
		pointable = false, static_save = false},
	on_step = function(self, dt)
		local player = self.rider and core.get_player_by_name(self.rider)
		if not player or not self.goal then self.object:remove() return end
		self.time = (self.time or 0) + dt
		local pos = self.object:get_pos()
		local left = vector.distance(pos, self.goal)
		if left > SPEED * math.max(dt, 0.05) and self.time < 3 and not player:get_player_control().sneak then return end
		player:set_detach()
		player:set_pos(left <= SPEED * math.max(dt, 0.05) and self.goal or pos)
		self.object:remove()
	end})

local function open_at(pos)
	local d = core.registered_nodes[core.get_node(pos).name]
	return d and not d.walkable
end

core.register_tool("afcraft:sky_hook", {description = "Sky Hook\nAim at something far and use to swing to it. Sneak to let go.",
	af_cat = "item", inventory_image = "af_sky_hook.png", range = 2,
	on_use = function(stack, user)
		if not user or user:get_attach() then return stack end
		local name = user:get_player_name()
		local now = core.get_us_time()
		if ready[name] and now < ready[name] then return stack end
		local eye = vector.add(user:get_pos(), vector.new(0, user:get_properties().eye_height, 0))
		local dir = user:get_look_dir()
		for hit in core.raycast(vector.add(eye, dir), vector.add(eye, vector.multiply(dir, 40)), false, false) do
			-- end in the free space next to the face that was hit, with room for the head
			local goal = vector.new(hit.above)
			goal.y = goal.y - 0.5
			local head = vector.new(hit.above.x, hit.above.y + 1, hit.above.z)
			if not open_at(head) then goal.y = goal.y - 1 end
			local start = user:get_pos()
			local ride = core.add_entity(start, "afcraft:hook_ride")
			if not ride then break end
			local e = ride:get_luaentity()
			e.rider, e.goal = name, goal
			ride:set_velocity(vector.multiply(vector.direction(start, goal), SPEED))
			user:set_attach(ride, "", {x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
			for i = 1, 20 do
				core.add_particle({pos = vector.add(eye, vector.multiply(vector.subtract(hit.intersection_point, eye), i / 20)),
					expirationtime = 0.6, size = 1.5, texture = "af_snow.png", playername = name})
			end
			core.sound_play("af_metal", {pos = eye, gain = 0.3}, true)
			ready[name] = now + 800000
			-- no fall damage right after a swing
			local armor = user:get_armor_groups()
			armor.fall_damage_add_percent = -100
			user:set_armor_groups(armor)
			soft[name] = (soft[name] or 0) + 1
			local mine = soft[name]
			core.after(6, function()
				local p = core.get_player_by_name(name)
				if p and soft[name] == mine then
					local a = p:get_armor_groups(); a.fall_damage_add_percent = nil; p:set_armor_groups(a)
				end
			end)
			break
		end
		return stack
	end})
core.register_on_leaveplayer(function(player) player:set_detach() end)
core.register_on_dieplayer(function(player) player:set_detach() end)
core.register_craft({output = "afcraft:sky_hook", recipe = {{"afcraft:iron_ingot", "afcraft:iron_ingot"},
	{"", "afcraft:stick"}, {"afcraft:stick", ""}}})

---------------------------------------------------------------- village life
local stolen = {} -- thief object -> item string
local LOOT = {"afcraft:bread", "afcraft:apple", "afcraft:cooked_meat"}

local function give_back(thief, player, how)
	local item = stolen[thief]
	if not item then return end
	stolen[thief] = nil
	local left = player and player:get_inventory():add_item("main", item)
	if left and not left:is_empty() then core.add_item(player:get_pos(), left) end
	if player then say(player:get_player_name(), how) end
end

afcraft.register_mob("thief", {hp = 10, speed = 1.6, voice = "gloom", npc = true, box = {-0.3, 0, -0.3, 0.3, 1.7, 0.3}, drops = {},
	think = function(self, pos)
		if stolen[self.object] then
			-- run from the player who was robbed, until out of sight
			local p = self.victim and core.get_player_by_name(self.victim)
			if not p or vector.distance(p:get_pos(), pos) > 30 then stolen[self.object] = nil; self.object:remove() return end
			return core.dir_to_yaw(vector.subtract(pos, p:get_pos())), 3.2
		end
		for _, p in ipairs(core.get_connected_players()) do
			local name, dist = p:get_player_name(), vector.distance(p:get_pos(), pos)
			if survival(name) and dist < 20 then
				if dist < 1.8 then
					for _, item in ipairs(LOOT) do
						if p:get_inventory():contains_item("main", item) then
							p:get_inventory():remove_item("main", item)
							stolen[self.object], self.victim = item, name
							say(name, "A thief took your food! Catch them, or find an officer.")
							break
						end
					end
					return
				end
				return core.dir_to_yaw(vector.subtract(p:get_pos(), pos)), 1.6
			end
		end
	end,
	punched = function(self, puncher)
		if puncher and puncher:is_player() and stolen[self.object] then
			give_back(self.object, puncher, "You got your food back.")
			self.object:remove()
		end
	end})

afcraft.register_mob("villager_officer", {hp = 20, speed = 1.1, voice = "woolly", npc = true, tether = 14,
	box = {-0.3, 0, -0.3, 0.3, 1.7, 0.3}, drops = {},
	think = function(self, pos)
		for _, o in ipairs(core.get_objects_inside_radius(pos, 24)) do
			local e = o:get_luaentity()
			if e and e.name == "afcraft:thief" then
				local at = o:get_pos()
				if vector.distance(at, pos) < 2 then
					give_back(o, e.victim and core.get_player_by_name(e.victim), "The officer caught the thief and returned your food.")
					o:remove()
					return
				end
				return core.dir_to_yaw(vector.subtract(at, pos)), 3.6
			end
		end
	end,
	rightclick = function(_, clicker)
		if clicker and clicker:is_player() then say(clicker:get_player_name(), "Officer: All quiet. Shout if anyone takes your things.") end
	end})

-- the doctor treats you for two bread
function afcraft.heal(player)
	local name = player:get_player_name()
	if player:get_hp() >= 20 then say(name, "Doctor: You are perfectly healthy.") return false end
	local inv = player:get_inventory()
	if not inv:contains_item("main", "afcraft:bread 2") then say(name, "Doctor: Bring me 2 bread and I will treat you.") return false end
	inv:remove_item("main", "afcraft:bread 2")
	player:set_hp(20)
	say(name, "Doctor: All better.")
	return true
end
afcraft.register_mob("villager_doctor", {hp = 20, speed = 0.6, voice = "woolly", npc = true, tether = 8,
	box = {-0.3, 0, -0.3, 0.3, 1.7, 0.3}, drops = {},
	rightclick = function(_, clicker) if clicker and clicker:is_player() then afcraft.heal(clicker) end end})

-- visitor from elsewhere: give it an apple, get a crystal
afcraft.register_mob("zib", {hp = 10, speed = 1.2, voice = "clucker", npc = true, box = {-0.3, 0, -0.3, 0.3, 1.2, 0.3}, drops = {},
	rightclick = function(self, clicker)
		if not (clicker and clicker:is_player()) then return end
		local inv, name = clicker:get_inventory(), clicker:get_player_name()
		if inv:contains_item("main", "afcraft:apple") then
			inv:remove_item("main", "afcraft:apple")
			local left = inv:add_item("main", "afcraft:crystal")
			if not left:is_empty() then core.add_item(clicker:get_pos(), left) end
			say(name, "Zib chirps happily and leaves you a crystal.")
			self.object:remove()
		else
			say(name, "Zib looks at you, then at its empty tummy. Maybe an apple?")
		end
	end})

-- a silent figure at night that is gone when you come close
afcraft.register_mob("watcher", {hp = 20, speed = 0, voice = "gloom", npc = true, box = {-0.3, 0, -0.3, 0.3, 1.8, 0.3}, drops = {},
	think = function(self, pos)
		local t = core.get_timeofday()
		for _, p in ipairs(core.get_connected_players()) do
			local to = vector.subtract(p:get_pos(), pos)
			if vector.length(to) < 18 or (t > 0.23 and t < 0.77) then self.object:remove() return end
			return core.dir_to_yaw(to), 0
		end
	end})

local function ground_spot(center, lo, hi)
	local a, d = math.random() * 6.283, math.random(lo, hi)
	local x, z = math.floor(center.x + math.cos(a) * d), math.floor(center.z + math.sin(a) * d)
	for y = math.floor(center.y) + 8, math.floor(center.y) - 8, -1 do
		local below = core.registered_nodes[core.get_node({x = x, y = y - 1, z = z}).name]
		if below and below.walkable and core.get_node({x = x, y = y, z = z}).name == "air"
				and core.get_node({x = x, y = y + 1, z = z}).name == "air" then
			return {x = x, y = y, z = z}
		end
	end
end
local function nearby(pos, entity)
	for _, o in ipairs(core.get_objects_inside_radius(pos, 60)) do
		local e = o:get_luaentity()
		if e and e.name == entity then return true end
	end
end

local visit = 0
core.register_globalstep(function(dt)
	visit = visit + dt
	if visit < 30 then return end
	visit = 0
	local t = core.get_timeofday()
	local night = t > 0.8 or t < 0.2
	for _, p in ipairs(core.get_connected_players()) do
		local pos, name = p:get_pos(), p:get_player_name()
		local who
		if afcraft.near_village(pos) and survival(name) and math.random() < 0.12 then who = "afcraft:thief"
		elseif night and math.random() < 0.05 then who = "afcraft:zib"
		elseif night and survival(name) and math.random() < 0.04 then who = "afcraft:watcher" end
		local spot = who and not nearby(pos, who) and ground_spot(pos, 20, 32)
		if spot then core.add_entity(spot, who) end
	end
end)

local gait = {}
core.register_globalstep(function()
	for _, player in ipairs(core.get_connected_players()) do
		local name, v = player:get_player_name(), player:get_velocity()
		if (afcraft.furniture and afcraft.furniture.resting[name]) or (afcraft.vehicles and afcraft.vehicles.riding(name)) then gait[name] = nil else
		gait[name] = gait[name] or {}
		afcraft.walk(gait[name], player, not player:get_attach() and v.x * v.x + v.z * v.z > 1, 1.6)
		end
	end
end)
core.register_on_leaveplayer(function(player) gait[player:get_player_name()] = nil end)

afcraft.special = {water = water, set_water = set_water, dress = dress, freezing = freezing, warm = warm, stolen = stolen} -- used by tests
