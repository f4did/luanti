-- Things you can use: beds you sleep in, seats you sit on, appliances and decoration.
local S, node = afcraft.sounds, afcraft.node
local P, F = "group:planks", "group:fabric"

local function say(player, text) core.chat_send_player(player:get_player_name(), text) end
local function fixed(boxes) return {type = "fixed", fixed = boxes} end
local function shape(boxes, def)
	def.drawtype, def.node_box, def.paramtype = "nodebox", fixed(boxes), "light"
	def.paramtype2 = def.paramtype2 or "facedir"
	return def
end

---------------------------------------------------------------- sitting and lying down
local resting = {} -- player name -> {kind, pos, object}
local fade = {}

local function stand(player, keep_place)
	local name = player:get_player_name()
	local r = resting[name]
	if not r then return false end
	resting[name] = nil
	player:set_detach()
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	player:set_animation({x = 0, y = 0}, 1, 0)
	if fade[name] then player:hud_remove(fade[name]); fade[name] = nil end
	if r.object:is_valid() then r.object:remove() end
	if not keep_place then player:set_pos(r.back) end
	return true
end

core.register_entity("afcraft:rest_spot", {
	initial_properties = {visual = "upright_sprite", textures = {"blank.png", "blank.png"}, pointable = false, static_save = false,
		physical = false, collisionbox = {0, 0, 0, 0, 0, 0}},
	on_activate = function(self) self.object:set_armor_groups({immortal = 1}) end,
	on_step = function(self)
		-- nobody resting here any more
		if not (self.rider and resting[self.rider] and resting[self.rider].object == self.object) then self.object:remove() end
	end})

local function occupied(pos)
	for _, r in pairs(resting) do
		if vector.equals(r.pos, pos) then return true end
	end
	return false
end

-- puts the player at `at`, facing `yaw`
local function rest(player, kind, pos, at, yaw, rotation)
	local name = player:get_player_name()
	if resting[name] or player:get_attach() then return false end
	if occupied(pos) then say(player, "Someone is already using that."); return false end
	local back = player:get_pos()
	local obj = core.add_entity(at, "afcraft:rest_spot")
	if not obj then return false end
	obj:set_yaw(yaw)
	obj:get_luaentity().rider = name
	resting[name] = {kind = kind, pos = vector.new(pos), object = obj, back = back, since = core.get_us_time()}
	player:set_attach(obj, "", {x = 0, y = 0, z = 0}, rotation or {x = 0, y = 0, z = 0})
	player:set_look_horizontal(yaw)
	return true
end

core.register_globalstep(function()
	for _, player in ipairs(core.get_connected_players()) do
		local r = resting[player:get_player_name()]
		if r then
			local c = player:get_player_control()
			if core.get_us_time() - r.since > 400000 and (c.sneak or c.jump) then
				stand(player)
			elseif core.get_node(r.pos).name ~= r.node then
				stand(player)
			end
		end
	end
end)
core.register_on_leaveplayer(function(player) stand(player, true) end)
core.register_on_dieplayer(function(player) stand(player, true) end)
core.register_on_player_hpchange(function(player, change, reason)
	if change < 0 and resting[player:get_player_name()] then
		core.after(0, function() if player:is_valid() then stand(player) end end)
	end
end, false)

local function sit(pos, n, player, height, label)
	if not (player and player:is_player()) then return end
	-- the back of a seat is on its +z side, so the sitter faces the other way
	local dir = vector.multiply(core.facedir_to_dir(n.param2 % 4), -1)
	-- the hips of the character are 0.68 above its feet and the legs are 0.22 thick
	local at = {x = pos.x, y = pos.y + height - 0.57, z = pos.z}
	if rest(player, "seat", pos, at, core.dir_to_yaw(dir)) then
		resting[player:get_player_name()].node = n.name
		player:set_animation({x = 1.5, y = 2}, 1, 0)
		player:set_eye_offset({x = 0, y = -3, z = 0}, {x = 0, y = -3, z = 0})
		say(player, "Sneak or jump to stand up.")
	end
end

local function seat(name, desc, tile, boxes, height, groups, sounds, recipe)
	node(name, desc, "home", shape(boxes, {tiles = {tile}, groups = groups, sounds = sounds,
		on_rightclick = function(pos, n, player, stack) sit(pos, n, player, height) return stack end,
		on_rotate = false}))
	if recipe then core.register_craft({output = "afcraft:" .. name, recipe = recipe}) end
end

local CHAIR = {{-0.38, -0.12, -0.38, 0.38, -0.02, 0.38}, {-0.38, -0.02, 0.28, 0.38, 0.55, 0.38},
	{-0.36, -0.5, -0.36, -0.26, -0.12, -0.26}, {0.26, -0.5, -0.36, 0.36, -0.12, -0.26},
	{-0.36, -0.5, 0.26, -0.26, -0.12, 0.36}, {0.26, -0.5, 0.26, 0.36, -0.12, 0.36}}
local STOOL = {{-0.3, -0.08, -0.3, 0.3, 0.02, 0.3}, {-0.26, -0.5, -0.26, -0.16, -0.08, -0.16}, {0.16, -0.5, -0.26, 0.26, -0.08, -0.16},
	{-0.26, -0.5, 0.16, -0.16, -0.08, 0.26}, {0.16, -0.5, 0.16, 0.26, -0.08, 0.26}}
local SOFA = {{-0.5, -0.4, -0.5, 0.5, -0.05, 0.3}, {-0.5, -0.4, 0.2, 0.5, 0.5, 0.5},
	{-0.5, -0.05, -0.5, -0.36, 0.18, 0.2}, {0.36, -0.05, -0.5, 0.5, 0.18, 0.2},
	{-0.45, -0.5, -0.45, -0.35, -0.4, -0.35}, {0.35, -0.5, -0.45, 0.45, -0.4, -0.35},
	{-0.45, -0.5, 0.35, -0.35, -0.4, 0.45}, {0.35, -0.5, 0.35, 0.45, -0.4, 0.45}}

for _, w in ipairs(afcraft.woods) do
	local id, name = w[1], w[2]
	local planks = "afcraft:" .. id .. "_planks"
	seat("chair_" .. id, name .. " Chair", "af_" .. id .. "_planks.png", CHAIR, -0.02, {wood = 2}, S.wood,
		{{planks, ""}, {planks, planks}, {"afcraft:stick", "afcraft:stick"}})
	seat("stool_" .. id, name .. " Stool", "af_" .. id .. "_planks.png", STOOL, 0.02, {wood = 2}, S.wood,
		{{planks, planks}, {"afcraft:stick", "afcraft:stick"}})
end
for _, c in ipairs(afcraft.colours) do
	local id, name = c[1], c[2]
	local fabric = "afcraft:fabric_" .. id
	seat("sofa_" .. id, name .. " Sofa", "af_cloth_" .. id .. ".png", SOFA, -0.05, {leaves = 2}, S.leaves,
		{{fabric, "", ""}, {fabric, fabric, fabric}, {P, P, P}})
end

---------------------------------------------------------------- beds
local FOOT = {{-0.45, -0.5, -0.45, -0.3, -0.3, -0.3}, {0.3, -0.5, -0.45, 0.45, -0.3, -0.3},
	{-0.5, -0.3, -0.5, 0.5, -0.15, 0.5}, {-0.47, -0.15, -0.44, 0.47, 0.06, 0.5}, {-0.5, -0.3, -0.5, 0.5, 0.14, -0.42}}
local HEAD = {{-0.45, -0.5, 0.3, -0.3, -0.3, 0.45}, {0.3, -0.5, 0.3, 0.45, -0.3, 0.45},
	{-0.5, -0.3, -0.5, 0.5, -0.15, 0.5}, {-0.47, -0.15, -0.5, 0.47, 0.06, 0.44}, {-0.32, 0.06, 0.06, 0.32, 0.14, 0.38},
	{-0.5, -0.3, 0.42, 0.5, 0.42, 0.5}}

local function is_bed(name) return core.get_item_group(name, "bed") > 0 end

local function partner(pos, n)
	local dir = core.facedir_to_dir(n.param2 % 4)
	local head = core.get_item_group(n.name, "bed") == 2
	local other = head and vector.subtract(pos, dir) or vector.add(pos, dir)
	local want = head and n.name:gsub("_head", "") or (n.name .. "_head"):gsub("^(afcraft:bed)(.*)_head$", "%1_head%2")
	return other, core.get_node(other).name == want
end

local function danger(pos)
	for _, obj in ipairs(core.get_objects_inside_radius(pos, 10)) do
		local e = obj:get_luaentity()
		if e and (e.name == "afcraft:zib" or e.name == "afcraft:thief" or e.name == "afcraft:watcher") then return true end
	end
	return false
end

local function night()
	local t = core.get_timeofday()
	return t > 0.78 or t < 0.22
end

local function sleepers()
	local n = 0
	for _, r in pairs(resting) do if r.kind == "bed" then n = n + 1 end end
	return n
end

local wake_timer = 0
core.register_globalstep(function(dt)
	local players = core.get_connected_players()
	if #players == 0 or sleepers() < #players or not night() then wake_timer = 0 return end
	wake_timer = wake_timer + dt
	if wake_timer < 3 then return end
	wake_timer = 0
	core.set_timeofday(0.23)
	for _, player in ipairs(players) do
		player:set_hp(player:get_properties().hp_max)
		stand(player)
		say(player, "Good morning! You feel rested.")
	end
end)

local function lie_down(pos, n, player)
	if not (player and player:is_player()) or resting[player:get_player_name()] then return end
	local name = player:get_player_name()
	-- always start from the foot, whichever half was clicked
	local dir = core.facedir_to_dir(n.param2 % 4)
	if core.get_item_group(n.name, "bed") == 2 then
		local other, ok = partner(pos, n)
		if ok then pos, n = other, core.get_node(other) end
	end
	player:get_meta():set_string("afcraft:spawn", core.pos_to_string(pos))
	if danger(pos) then say(player, "Respawn point saved, but you can't rest with danger nearby.") return end
	-- feet towards the foot end, head on the pillow
	local at = vector.add(pos, vector.multiply(dir, -0.35))
	at.y = pos.y + 0.22
	-- the body tips over backwards, so the character faces the foot end to put its head on the pillow
	if not rest(player, "bed", pos, at, core.dir_to_yaw(vector.multiply(dir, -1)), {x = -90, y = 0, z = 0}) then return end
	resting[name].node = n.name
	player:set_animation({x = 0, y = 0}, 1, 0)
	player:set_eye_offset({x = 0, y = -12, z = 0}, {x = 0, y = -12, z = 0})
	if night() then
		fade[name] = player:hud_add({type = "image", position = {x = 0.5, y = 0.5}, scale = {x = -100, y = -100},
			text = "[fill:1x1:#050816^[opacity:150", z_index = 900})
		local asleep, total = sleepers(), #core.get_connected_players()
		if asleep < total then
			core.chat_send_all(("%s is asleep (%d/%d). Everyone must sleep to reach morning."):format(name, asleep, total))
		else
			say(player, "Sleeping... Sneak or jump to get up.")
		end
	else
		say(player, "Respawn point saved. You can sleep until morning after dark. Sneak or jump to get up.")
	end
end

local function remove_partner(pos, n)
	local other, ok = partner(pos, n)
	-- swap, so that removing one half never calls back into the other
	if ok then core.swap_node(other, {name = "air"}) end
end

-- "bed" is the red one; its name is kept so beds in older worlds stay beds
local BEDS = {{"", "Red", "red"}, {"_blue", "Blue", "blue"}, {"_green", "Green", "green"}, {"_white", "White", "white"}, {"_purple", "Purple", "purple"}}
for _, b in ipairs(BEDS) do
	local suffix, cname, col = b[1], b[2], b[3]
	local item = "afcraft:bed" .. suffix
	local function tiles(part)
		local side = "af_bed_side_" .. col .. ".png"
		return {"af_bed_" .. part .. "_" .. col .. ".png", "af_oak_planks.png", side, side, side, side}
	end
	node("bed" .. suffix, cname .. " Bed", "home", shape(FOOT, {tiles = tiles("foot"), groups = {wood = 3, bed = 1}, sounds = S.wood,
		inventory_image = "af_bed_head_" .. col .. ".png", wield_image = "af_bed_head_" .. col .. ".png",
		on_place = function(stack, placer, pointed)
			if pointed.type ~= "node" or not placer then return stack end
			local under = core.get_node(pointed.under)
			local udef = core.registered_nodes[under.name]
			if udef and udef.on_rightclick and not placer:get_player_control().sneak then
				return udef.on_rightclick(pointed.under, under, placer, stack, pointed) or stack
			end
			local pos = udef and udef.buildable_to and pointed.under or pointed.above
			local p2 = core.dir_to_facedir(placer:get_look_dir())
			local head = vector.add(pos, core.facedir_to_dir(p2))
			local name = placer:get_player_name()
			for _, p in ipairs({pos, head}) do
				local d = core.registered_nodes[core.get_node(p).name]
				if not (d and d.buildable_to) then say(placer, "A bed needs two free blocks in a row.") return stack end
				if core.is_protected(p, name) then core.record_protection_violation(p, name) return stack end
			end
			core.set_node(pos, {name = item, param2 = p2})
			core.set_node(head, {name = "afcraft:bed_head" .. suffix, param2 = p2})
			afcraft.guests.mark(pos, name); afcraft.guests.mark(head, name)
			core.sound_play("af_place", {pos = pos, gain = 0.5}, true)
			if not core.is_creative_enabled(name) then stack:take_item() end
			return stack
		end,
		on_rightclick = function(pos, n, player, stack) lie_down(pos, n, player) return stack end,
		after_dig_node = remove_partner, on_rotate = false}))
	node("bed_head" .. suffix, cname .. " Bed", "home", shape(HEAD, {tiles = tiles("head"), drop = item,
		groups = {wood = 3, bed = 2, not_in_creative_inventory = 1}, sounds = S.wood,
		on_rightclick = function(pos, n, player, stack) lie_down(pos, n, player) return stack end,
		after_dig_node = remove_partner, on_rotate = false}))
	core.register_craft({output = item, recipe = {{"afcraft:fabric_" .. col, "afcraft:fabric_" .. col, "afcraft:fabric_" .. col}, {P, P, P}}})
end
core.register_craft({output = "afcraft:bed", recipe = {{F, F, F}, {P, P, P}}})

core.register_on_respawnplayer(function(player)
	local p = core.string_to_pos(player:get_meta():get_string("afcraft:spawn"))
	if p and core.get_node_or_nil(p) == nil then core.load_area(p) end
	if p and is_bed(core.get_node(p).name) then
		player:set_pos({x = p.x, y = p.y + 0.6, z = p.z})
		return true
	end
end)

---------------------------------------------------------------- floors, lights and walls
for _, c in ipairs(afcraft.colours) do
	local id, name = c[1], c[2]
	node("carpet_" .. id, name .. " Carpet", "home", shape({{-0.5, -0.5, -0.5, 0.5, -0.44, 0.5}}, {tiles = {"af_cloth_" .. id .. ".png"},
		paramtype2 = "none", groups = {leaves = 3, attached_node = 1}, sounds = S.leaves, sunlight_propagates = true}))
	core.register_craft({output = "afcraft:carpet_" .. id .. " 3", recipe = {{"afcraft:fabric_" .. id, "afcraft:fabric_" .. id}}})
	node("checker_" .. id, name .. " Checker Tile", "colour", {groups = {stone = 2}, sounds = S.stone})
	core.register_craft({type = "shapeless", output = "afcraft:checker_" .. id .. " 4",
		recipe = {"afcraft:stone", "afcraft:stone", "afcraft:dye_" .. id}})
	node("cbrick_" .. id, name .. " Bricks", "colour", {groups = {stone = 2}, sounds = S.stone})
	core.register_craft({type = "shapeless", output = "afcraft:cbrick_" .. id .. " 4",
		recipe = {"afcraft:brick", "afcraft:brick", "afcraft:brick", "afcraft:brick", "afcraft:dye_" .. id}})
	node("neon_" .. id, name .. " Neon Block", "colour", {groups = {cracky = 3}, sounds = S.glass, paramtype = "light", light_source = 12})
	core.register_craft({output = "afcraft:neon_" .. id .. " 4", recipe = {
		{"", "afcraft:glass", ""}, {"afcraft:glass", "afcraft:dye_" .. id, "afcraft:glass"}, {"", "afcraft:torch", ""}}})
end
for _, w in ipairs(afcraft.woods) do
	node("parquet_" .. w[1], w[2] .. " Parquet", "build", {groups = {wood = 2}, sounds = S.wood})
	local p = "afcraft:" .. w[1] .. "_planks"
	core.register_craft({output = "afcraft:parquet_" .. w[1] .. " 4", recipe = {{p, p}, {p, p}}})
end

---------------------------------------------------------------- storage
local function storage(name, desc, slots, def, recipe)
	def.on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:get_inventory():set_size("main", slots)
		meta:set_string("infotext", desc)
		local rows = slots / 8
		meta:set_string("formspec", ("formspec_version[4]size[10.75,%f]label[0.5,0.5;%s]list[context;main;0.5,0.9;8,%d;]" ..
			"list[current_player;main;0.5,%f;8,4;]listring[context;main]listring[current_player;main]"):format(
			rows * 1.25 + 6.4, desc, rows, rows * 1.25 + 1.2))
	end
	def.can_dig = function(pos) return core.get_meta(pos):get_inventory():is_empty("main") end
	node(name, desc, "home", def)
	core.register_craft({output = "afcraft:" .. name, recipe = recipe})
end
local I = "afcraft:iron_ingot"
storage("barrel", "Barrel", 24, shape({{-0.4, -0.5, -0.4, 0.4, 0.5, 0.4}}, {tiles = {"af_barrel_top.png", "af_barrel_top.png", "af_barrel_side.png"},
	groups = {wood = 2}, sounds = S.wood}), {{P, "", P}, {P, "", P}, {P, P, P}})
storage("crate", "Crate", 16, {tiles = {"af_crate.png"}, groups = {wood = 2}, sounds = S.wood},
	{{P, "afcraft:stick", P}, {"afcraft:stick", "", "afcraft:stick"}, {P, "afcraft:stick", P}})
storage("cabinet", "Cabinet", 16, {tiles = {"af_oak_planks.png", "af_oak_planks.png", "af_oak_planks.png", "af_oak_planks.png",
	"af_oak_planks.png", "af_cabinet_front.png"}, paramtype2 = "facedir", groups = {wood = 2}, sounds = S.wood},
	{{P, P, P}, {P, "afcraft:stick", P}, {P, P, P}})
storage("counter", "Kitchen Counter", 8, {tiles = {"af_counter_top.png", "af_oak_planks.png", "af_counter_front.png",
	"af_counter_front.png", "af_counter_front.png", "af_counter_front.png"}, paramtype2 = "facedir", groups = {wood = 2}, sounds = S.wood},
	{{"afcraft:stone", "afcraft:stone", "afcraft:stone"}, {P, "", P}, {P, P, P}})
storage("fridge", "Fridge", 16, shape({{-0.44, -0.5, -0.4, 0.44, 0.5, 0.44}}, {tiles = {"af_fridge_side.png", "af_fridge_side.png",
	"af_fridge_side.png", "af_fridge_side.png", "af_fridge_side.png", "af_fridge_front.png"}, groups = {stone = 2},
	sounds = afcraft.sounds.metal}), {{I, I, I}, {I, "afcraft:snow", I}, {I, I, I}})

---------------------------------------------------------------- appliances
local function toggle(name, desc, boxes, off, on, light, sounds, recipe)
	for _, state in ipairs({"", "_on"}) do
		local lit = state == "_on"
		local def = {tiles = lit and on or off, groups = {stone = 2, not_in_creative_inventory = lit and 1 or nil},
			sounds = sounds, paramtype = "light", paramtype2 = "facedir", light_source = lit and light or 0, drop = "afcraft:" .. name,
			on_rightclick = function(pos, n, _, stack)
				core.swap_node(pos, {name = "afcraft:" .. name .. (lit and "" or "_on"), param2 = n.param2})
				core.sound_play("af_place", {pos = pos, gain = 0.5, pitch = lit and 0.8 or 1.3}, true)
				return stack
			end}
		if boxes then def.drawtype, def.node_box = "nodebox", fixed(boxes) end
		node(name .. state, desc, "home", def)
	end
	core.register_craft({output = "afcraft:" .. name, recipe = recipe})
end
local function moving(tex, length)
	return {name = tex, animation = {type = "vertical_frames", aspect_w = 16, aspect_h = 16, length = length}}
end
local function faces(side, front) return {side, side, side, side, side, front} end
local dark = "af_concrete_black.png"
local TV = {{-0.5, -0.32, 0.0, 0.5, 0.38, 0.14}, {-0.06, -0.44, 0.04, 0.06, -0.32, 0.1}, {-0.24, -0.5, -0.08, 0.24, -0.44, 0.22}}
toggle("tv", "Television", TV, faces(dark, "af_tv_off.png"), faces(dark, moving("af_tv_on.png", 3)), 7, S.glass,
	{{I, I, I}, {I, "afcraft:glass", I}, {"", "afcraft:cable_off", ""}})
local PC = {{-0.36, -0.28, 0.1, 0.36, 0.3, 0.2}, {-0.05, -0.44, 0.13, 0.05, -0.28, 0.18}, {-0.2, -0.5, 0.05, 0.2, -0.44, 0.28},
	{-0.36, -0.5, -0.32, 0.36, -0.44, -0.06}}
toggle("computer", "Computer", PC, faces(dark, "af_tv_off.png"), faces(dark, moving("af_pc_on.png", 2)), 6, S.glass,
	{{"", "afcraft:glass", ""}, {I, "afcraft:cable_off", I}})
toggle("fireplace", "Fireplace", nil, faces("af_brick.png", "af_fireplace_off.png"), faces("af_brick.png", moving("af_fireplace_on.png", 0.7)),
	13, S.stone, {{"afcraft:brick", "afcraft:brick", "afcraft:brick"}, {"afcraft:brick", "", "afcraft:brick"}, {"afcraft:brick", "afcraft:coal", "afcraft:brick"}})

node("sink", "Sink", "home", {tiles = {"af_sink_top.png", "af_oak_planks.png", "af_counter_front.png"}, paramtype2 = "facedir",
	groups = {stone = 2}, sounds = S.stone,
	on_rightclick = function(pos, _, player, stack)
		core.sound_play("af_eat", {pos = pos, gain = 0.5, pitch = 0.6}, true)
		if stack:get_name() == "afcraft:flask_empty" then
			say(player, "Flask filled.")
			return ItemStack("afcraft:flask_full")
		end
		afcraft.special.set_water(player, 20)
		say(player, "You drink some fresh water.")
		return stack
	end})
core.register_craft({output = "afcraft:sink", recipe = {{I, "", I}, {"afcraft:stone", "afcraft:stone", "afcraft:stone"}, {P, P, P}}})

node("clock", "Wall Clock", "home", shape({{-0.3, -0.3, 0.42, 0.3, 0.3, 0.5}}, {tiles = {"af_clock.png"},
	groups = {wood = 3}, sounds = S.wood,
	on_rightclick = function(_, _, player, stack)
		local m = math.floor(core.get_timeofday() * 24 * 60)
		say(player, ("It is %02d:%02d on day %d."):format(math.floor(m / 60), m % 60, core.get_day_count() + 1))
		return stack
	end}))
core.register_craft({output = "afcraft:clock", recipe = {{"", P, ""}, {P, I, P}, {"", P, ""}}})

---------------------------------------------------------------- lights and plants
node("lantern", "Lantern", "home", shape({{-0.22, -0.5, -0.22, 0.22, -0.06, 0.22}, {-0.14, -0.06, -0.14, 0.14, 0.02, 0.14},
	{-0.03, 0.02, -0.03, 0.03, 0.14, 0.03}}, {tiles = {"af_lantern.png"}, paramtype2 = "none", light_source = 13,
	groups = {cracky = 3}, sounds = afcraft.sounds.metal}))
core.register_craft({output = "afcraft:lantern 2", recipe = {{"", I, ""}, {I, "afcraft:torch", I}, {"", I, ""}}})
node("lamp_post", "Lamp Post", "home", shape({{-0.18, -0.5, -0.18, 0.18, -0.38, 0.18}, {-0.06, -0.38, -0.06, 0.06, 1.1, 0.06},
	{-0.22, 1.1, -0.22, 0.22, 1.5, 0.22}}, {tiles = {"af_lamp_post.png"}, paramtype2 = "none", light_source = 14,
	groups = {cracky = 3}, sounds = afcraft.sounds.metal}))
core.register_craft({output = "afcraft:lamp_post", recipe = {{"afcraft:lantern"}, {I}, {I}}})

for _, v in ipairs({{"empty", "Flower Pot"}, {"red", "Potted Red Flower", "afcraft:red_flower"},
		{"yellow", "Potted Yellow Flower", "afcraft:yellow_flower"}, {"bush", "Potted Plant", "afcraft:tall_grass"}}) do
	local id, desc, plant = v[1], v[2], v[3]
	local tex = "af_pot_" .. id .. ".png"
	node("pot_" .. id, desc, "home", {drawtype = "plantlike", tiles = {tex}, inventory_image = tex, paramtype = "light",
		sunlight_propagates = true, walkable = false, groups = {cracky = 3, attached_node = 1}, sounds = S.stone,
		selection_box = fixed({-0.28, -0.5, -0.28, 0.28, 0.3, 0.28}),
		on_rightclick = function(pos, _, player, stack)
			local creative = core.is_creative_enabled(player:get_player_name())
			if plant then
				core.swap_node(pos, {name = "afcraft:pot_empty"})
				if not creative then
					local left = player:get_inventory():add_item("main", plant)
					if not left:is_empty() then core.add_item(pos, left) end
				end
			else
				local kind = ({["afcraft:red_flower"] = "red", ["afcraft:yellow_flower"] = "yellow", ["afcraft:tall_grass"] = "bush"})[stack:get_name()]
				if kind then
					core.swap_node(pos, {name = "afcraft:pot_" .. kind})
					if not creative then stack:take_item() end
				else
					say(player, "Hold a flower or grass and use it on the pot.")
				end
			end
			return stack
		end})
end
core.register_craft({output = "afcraft:pot_empty", recipe = {{"afcraft:clay", "", "afcraft:clay"}, {"", "afcraft:clay", ""}}})

afcraft.furniture = {resting = resting, stand = stand, sit = sit, lie_down = lie_down, is_bed = is_bed} -- used by other files and tests
