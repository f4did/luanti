-- Homes: let someone rent a flat or villa and collect the rent, or move in yourself.
local F = core.formspec_escape
local RENT_DAYS = 7 -- rent stops piling up after a week
local ROLES = {"man", "woman", "doctor", "teacher", "chef", "banker", "farmer", "nurse"}
local TYPES = {{"flat", "Flat", 5}, {"villa", "Villa", 15}, {"mansion", "Mansion", 30}}
local open = {}
local function say(name, text) core.chat_send_player(name, "[Home] " .. text) end

local function kind_of(pos)
	local n = core.get_node(pos).name
	for _, t in ipairs(TYPES) do if n == "afcraft:home_" .. t[1] then return t end end
end

local function free_at(p)
	for _, dy in ipairs({0, 1}) do
		local def = core.registered_nodes[core.get_node(vector.offset(p, 0, dy, 0)).name]
		if not def or def.walkable then return false end
	end
	local below = core.registered_nodes[core.get_node(vector.offset(p, 0, -1, 0)).name]
	return below and below.walkable
end

-- a place to stand next to the sign
local function beside(pos)
	for r = 1, 3 do
		for x = -r, r do for z = -r, r do
			local p = vector.offset(pos, x, 0, z)
			if math.max(math.abs(x), math.abs(z)) == r and free_at(p) then return p end
		end end
	end
	return pos
end

local function tenant_objects(pos, meta)
	local list = {}
	local at = core.string_to_pos(meta:get_string("spot"))
	if not at then return list end
	for _, obj in ipairs(core.get_objects_inside_radius(at, 16)) do
		local e = obj:get_luaentity()
		if e and e.name == "afcraft:villager_" .. meta:get_string("tenant") and e.home and vector.equals(vector.round(e.home), at) then
			list[#list + 1] = obj
		end
	end
	return list
end

local function due(meta, rent)
	if meta:get_string("tenant") == "" then return 0 end
	return math.max(0, math.min(RENT_DAYS, core.get_day_count() - meta:get_int("paid"))) * rent
end

local function label(pos)
	local meta, t = core.get_meta(pos), kind_of(pos)
	if not t then return end
	local who = meta:get_string("tenant")
	local text = who ~= "" and (t[2] .. ": rented by " .. meta:get_string("tname") .. " (" .. meta:get_string("owner") .. " collects " .. t[3] .. " coins a day)")
		or (meta:get_string("owner") ~= "" and (t[2] .. ": " .. meta:get_string("owner") .. " lives here") or (t[2] .. " - free. Use this sign."))
	meta:set_string("infotext", text)
end

local function show(name, pos, note)
	local t = kind_of(pos)
	if not t then return end
	open[name] = pos
	local meta = core.get_meta(pos)
	local tenant, owner = meta:get_string("tenant"), meta:get_string("owner")
	local fs = {"formspec_version[6]size[9,8.2]style_type[label;font=bold;font_size=+6]label[0.6,0.75;", F(t[2]),
		"]style_type[label;font=normal;font_size=+0]box[0.6,1.2;1.6,0.07;#ffc348]",
		"label[0.6,1.75;", F("Rent: " .. t[3] .. " coins a day. Your coins: " .. afcraft.people.coins(core.get_player_by_name(name))), "]"}
	local function button(y, id, text) fs[#fs + 1] = ("button[0.6,%f;7.8,0.9;%s;%s]"):format(y, id, F(text)) end
	if owner ~= "" and owner ~= name then
		fs[#fs + 1] = "label[0.6,3;" .. F("This home belongs to " .. owner .. ".") .. "]"
	elseif tenant ~= "" then
		fs[#fs + 1] = "label[0.6,2.4;" .. F(meta:get_string("tname") .. " lives here.") .. "]"
		button(2.9, "collect", "Collect rent (" .. due(meta, t[3]) .. " coins)")
		button(4.0, "leave", "Ask them to move out")
	else
		if owner == "" then button(2.5, "rent", "Let someone live here and pay rent") end
		button(3.6, "live", owner == name and "This is my home" or "Live here myself")
		if owner == name then
			button(4.7, "rent", "Move out and rent it to someone")
			button(5.8, "give_up", "Move out")
		end
	end
	button(6.9, "go_home", "Go to my home")
	if note then fs[#fs + 1] = "label[0.6,2.15;" .. F(note) .. "]" end
	core.show_formspec(name, "afcraft:home", table.concat(fs))
end

local function go_home(player)
	local p = core.string_to_pos(player:get_meta():get_string("afcraft:home"))
	if not p then return false, "You have no home yet. Use a home sign." end
	if player:get_attach() then return false, "Get out of your seat first." end
	player:set_pos(vector.offset(p, 0, -0.45, 0))
	return true, "Welcome home."
end
core.register_chatcommand("home", {description = "Go to your home", func = function(name)
	return go_home(core.get_player_by_name(name)) end})
core.register_on_respawnplayer(function(player)
	if go_home(player) then return true end
end)

local function act(player, pos, what)
	local name = player:get_player_name()
	local t, meta = kind_of(pos), core.get_meta(pos)
	if not t then return end
	if what == "go_home" then return select(2, go_home(player)) end
	local owner = meta:get_string("owner")
	if (owner ~= "" and owner ~= name) or not afcraft.guests.may_join(name) then return "This home is not yours." end
	local note
	if what == "rent" and meta:get_string("tenant") == "" then
		local role = ROLES[math.random(#ROLES)]
		local spot = beside(pos)
		local obj = core.add_entity(vector.offset(spot, 0, -0.45, 0), "afcraft:villager_" .. role, "stay:" .. core.pos_to_string(spot) .. "|")
		if not obj then return "No room for anyone here." end
		local tname = role
		for _, r in ipairs(afcraft.people.roles) do if r[1] == role then tname = r[2] end end
		meta:set_string("owner", name); meta:set_string("tenant", role); meta:set_string("tname", "a " .. tname:lower())
		meta:set_string("spot", core.pos_to_string(spot)); meta:set_int("paid", core.get_day_count())
		if player:get_meta():get_string("afcraft:home_sign") == core.pos_to_string(pos) then
			player:get_meta():set_string("afcraft:home", ""); player:get_meta():set_string("afcraft:home_sign", "")
		end
		note = "A " .. tname:lower() .. " moved in. Rent is due each new day."
	elseif what == "collect" and meta:get_string("tenant") ~= "" then
		local n = due(meta, t[3])
		if n > 0 then
			afcraft.people.add_coins(player, n); meta:set_int("paid", core.get_day_count())
			note = "You collected " .. n .. " coins."
		else
			note = "Nothing yet. Rent is due after a day passes."
		end
	elseif what == "leave" then
		afcraft.people.add_coins(player, due(meta, t[3]))
		for _, obj in ipairs(tenant_objects(pos, meta)) do obj:remove() end
		for _, key in ipairs({"tenant", "tname", "owner", "spot"}) do meta:set_string(key, "") end
		note = "They moved out."
	elseif what == "live" and meta:get_string("tenant") == "" then
		meta:set_string("owner", name)
		player:get_meta():set_string("afcraft:home", core.pos_to_string(beside(pos)))
		player:get_meta():set_string("afcraft:home_sign", core.pos_to_string(pos))
		note = "You live here now. You return here after a fall, or with /home."
	elseif what == "give_up" then
		meta:set_string("owner", "")
		player:get_meta():set_string("afcraft:home", ""); player:get_meta():set_string("afcraft:home_sign", "")
		note = "You moved out."
	end
	label(pos)
	return note
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:home" then return end
	local name = player:get_player_name()
	local pos = open[name]
	if not pos or fields.quit then open[name] = nil return true end
	if vector.distance(player:get_pos(), pos) > 10 then core.close_formspec(name, formname) open[name] = nil return true end
	for _, what in ipairs({"rent", "live", "collect", "leave", "give_up", "go_home"}) do
		if fields[what] then
			local note = act(player, pos, what)
			show(name, pos, note)
			break
		end
	end
	return true
end)

for _, t in ipairs(TYPES) do
	local tex = "af_home_" .. t[1] .. ".png"
	core.register_node("afcraft:home_" .. t[1], {description = t[2] .. " Sign\nRent it out, or live there.", af_cat = "home",
		drawtype = "nodebox", paramtype = "light", sunlight_propagates = true, walkable = false, light_source = 5,
		tiles = {tex}, inventory_image = tex, groups = {wood = 3}, sounds = afcraft.sounds.wood,
		node_box = {type = "fixed", fixed = {{-0.05, -0.5, -0.05, 0.05, 0, 0.05}, {-0.35, 0, -0.08, 0.35, 0.5, 0.08}}},
		selection_box = {type = "fixed", fixed = {-0.35, -0.5, -0.1, 0.35, 0.5, 0.1}},
		on_construct = label,
		on_rightclick = function(pos, node, player, stack)
			if player and player:is_player() then label(pos); show(player:get_player_name(), pos) end
			return stack
		end,
		can_dig = function(pos, player)
			local owner = core.get_meta(pos):get_string("owner")
			return owner == "" or (player and owner == player:get_player_name())
		end,
		after_dig_node = function(pos, node, old)
			local m = old and old.fields
			if m and m.tenant and m.tenant ~= "" then
				for _, obj in ipairs(tenant_objects(pos, {get_string = function(_, k) return m[k] or "" end})) do obj:remove() end
			end
		end})
end
core.register_craft({output = "afcraft:home_flat", recipe = {{"group:planks", "group:planks"}, {"", "afcraft:stick"}}})

afcraft.homes = {act = act, due = due, label = label} -- used by tests
