-- Electricity: sources feed cables, cables feed lamps, doors, launch pads and alarms.
local S = afcraft.sounds
local SOURCE = {["afcraft:lever_on"] = true, ["afcraft:button_on"] = true, ["afcraft:plate_on"] = true, ["afcraft:sun_sensor_on"] = true}
local CABLE = {["afcraft:cable_off"] = true, ["afcraft:cable_on"] = true}
local SIDES = {vector.new(1, 0, 0), vector.new(-1, 0, 0), vector.new(0, 1, 0), vector.new(0, -1, 0), vector.new(0, 0, 1), vector.new(0, 0, -1)}
local LIMIT = 600

local dirty = {}
local function changed(pos) dirty[core.hash_node_position(pos)] = vector.new(pos) end

local function powered(pos)
	for _, d in ipairs(SIDES) do
		local n = core.get_node(vector.add(pos, d)).name
		if SOURCE[n] or n == "afcraft:cable_on" then return true end
	end
	return false
end

local function door(pos, on)
	local node = core.get_node(pos)
	local wood, half, state = node.name:match("^afcraft:door_(%a+)_(%a+)_(%a+)$")
	if not wood then return end
	local other = vector.offset(pos, 0, half == "bottom" and 1 or -1, 0)
	on = on or powered(other)
	local meta = core.get_meta(pos)
	-- act only when the power changes, so doors can still be opened by hand
	if (meta:get_int("powered") == 1) == on then return end
	for _, p in ipairs({pos, other}) do
		local n = core.get_node(p)
		local h = n.name:match("^afcraft:door_" .. wood .. "_(%a+)_")
		if h then
			core.swap_node(p, {name = "afcraft:door_" .. wood .. "_" .. h .. (on and "_open" or "_closed"), param2 = n.param2})
			core.get_meta(p):set_int("powered", on and 1 or 0)
		end
	end
	core.sound_play("af_wood", {pos = pos, gain = 0.8}, true)
end

local function consume(pos)
	local name = core.get_node(pos).name
	if name:find("^afcraft:door_") then
		door(pos, powered(pos))
	elseif name == "afcraft:power_lamp_off" or name == "afcraft:power_lamp_on" then
		local want = powered(pos) and "afcraft:power_lamp_on" or "afcraft:power_lamp_off"
		if name ~= want then core.swap_node(pos, {name = want}) end
	elseif name == "afcraft:launch_pad" or name == "afcraft:alarm" then
		local on, meta = powered(pos), core.get_meta(pos)
		if on == (meta:get_int("powered") == 1) then return end
		meta:set_int("powered", on and 1 or 0)
		if not on then return end
		if name == "afcraft:alarm" then
			core.sound_play("af_metal", {pos = pos, gain = 1.0, pitch = 1.5, max_hear_distance = 48}, true)
			return
		end
		for _, obj in ipairs(core.get_objects_inside_radius(vector.offset(pos, 0, 1, 0), 1.2)) do
			obj:add_velocity(vector.new(0, 16, 0))
			if obj:is_player() then
				-- no fall damage from a launch
				local a = obj:get_armor_groups(); a.fall_damage_add_percent = -100; obj:set_armor_groups(a)
				local who = obj:get_player_name()
				core.after(6, function()
					local p = core.get_player_by_name(who)
					if p then local g = p:get_armor_groups(); g.fall_damage_add_percent = nil; p:set_armor_groups(g) end
				end)
			end
		end
	end
end

-- recompute every network that touches the changed places
local function update(starts)
	local seen, targets = {}, {}
	local function target(p) targets[core.hash_node_position(p)] = p end
	for _, start in pairs(starts) do
		target(start)
		local around = {start}
		for _, d in ipairs(SIDES) do around[#around + 1] = vector.add(start, d) end
		for _, first in ipairs(around) do
			target(first)
			local key = core.hash_node_position(first)
			if not seen[key] and CABLE[core.get_node(first).name] then
				seen[key] = true
				local net, i, live = {first}, 1, false
				while net[i] do
					for _, d in ipairs(SIDES) do
						local p = vector.add(net[i], d)
						local n = core.get_node(p).name
						if CABLE[n] then
							local k = core.hash_node_position(p)
							if not seen[k] and #net < LIMIT then seen[k] = true; net[#net + 1] = p end
						elseif SOURCE[n] then live = true
						else target(p) end
					end
					i = i + 1
				end
				local want = live and "afcraft:cable_on" or "afcraft:cable_off"
				for _, p in ipairs(net) do
					if core.get_node(p).name ~= want then core.swap_node(p, {name = want}) end
				end
			end
		end
	end
	for _, p in pairs(targets) do consume(p) end
end

core.register_globalstep(function()
	if next(dirty) then
		local now = dirty
		dirty = {}
		update(now)
	end
end)

local function node(name, def)
	def.sounds = def.sounds or S.stone
	def.groups = def.groups or {cracky = 2}
	local construct, destruct = def.on_construct, def.after_destruct
	def.on_construct = function(pos) if construct then construct(pos) end changed(pos) end
	def.after_destruct = function(pos) if destruct then destruct(pos) end changed(pos) end
	core.register_node("afcraft:" .. name, def)
end
local function flip(pos, name) core.swap_node(pos, {name = "afcraft:" .. name}); changed(pos) end

local thin = {-0.12, -0.5, -0.12, 0.12, -0.3, 0.12}
for _, state in ipairs({"off", "on"}) do
	node("cable_" .. state, {description = "Cable", af_cat = "build", tiles = {"af_cable_" .. state .. ".png"}, drawtype = "nodebox",
		paramtype = "light", sunlight_propagates = true, walkable = false, light_source = state == "on" and 3 or 0,
		connects_to = {"group:spark"}, node_box = {type = "connected", fixed = thin,
			connect_front = {-0.12, -0.5, -0.5, 0.12, -0.3, 0}, connect_back = {-0.12, -0.5, 0, 0.12, -0.3, 0.5},
			connect_left = {-0.5, -0.5, -0.12, 0, -0.3, 0.12}, connect_right = {0, -0.5, -0.12, 0.5, -0.3, 0.12},
			connect_top = {-0.1, -0.3, -0.1, 0.1, 0.5, 0.1}, connect_bottom = {-0.1, -0.5, -0.1, 0.1, -0.3, 0.1}},
		drop = "afcraft:cable_off", groups = {dig_immediate = 3, spark = 1, not_in_creative_inventory = state == "on" and 1 or 0}})

	node("lever_" .. state, {description = "Power Lever\nRight-click to switch.", af_cat = "build",
		tiles = {"af_lever_" .. state .. ".png"}, drop = "afcraft:lever_off",
		groups = {cracky = 2, spark = 1, not_in_creative_inventory = state == "on" and 1 or 0},
		on_rightclick = function(pos)
			flip(pos, state == "off" and "lever_on" or "lever_off")
			core.sound_play("af_place", {pos = pos, gain = 0.6}, true)
		end})

	node("button_" .. state, {description = "Power Button\nGives power for two seconds.", af_cat = "build",
		tiles = {"af_button_" .. state .. ".png"}, drop = "afcraft:button_off",
		groups = {cracky = 2, spark = 1, not_in_creative_inventory = state == "on" and 1 or 0},
		on_rightclick = function(pos)
			if state == "off" then
				flip(pos, "button_on")
				core.get_node_timer(pos):start(2)
				core.sound_play("af_place", {pos = pos, gain = 0.6}, true)
			end
		end,
		on_timer = function(pos) flip(pos, "button_off") end})

	node("plate_" .. state, {description = "Pressure Plate\nPowered while someone stands on it.", af_cat = "build",
		tiles = {"af_plate_" .. state .. ".png"}, drawtype = "nodebox", paramtype = "light", walkable = false,
		node_box = {type = "fixed", fixed = {-0.45, -0.5, -0.45, 0.45, state == "on" and -0.47 or -0.42, 0.45}},
		drop = "afcraft:plate_off", groups = {cracky = 2, spark = 1, not_in_creative_inventory = state == "on" and 1 or 0},
		on_construct = function(pos) core.get_node_timer(pos):start(0.25) end,
		on_timer = function(pos)
			local down = false
			for _, o in ipairs(core.get_objects_inside_radius(pos, 0.9)) do
				local e = o:get_luaentity()
				if o:is_player() or (e and e.name ~= "__builtin:item") then down = true end
			end
			if down and state == "off" then flip(pos, "plate_on"); core.sound_play("af_place", {pos = pos, gain = 0.4}, true)
			elseif not down and state == "on" then flip(pos, "plate_off") end
			core.get_node_timer(pos):start(state == "on" and 0.6 or 0.25)
		end})

	node("sun_sensor" .. (state == "on" and "_on" or ""), {description = "Sun Sensor\nGives power at night.", af_cat = "build",
		tiles = {"af_sun_sensor.png"}, drop = "afcraft:sun_sensor",
		groups = {cracky = 2, spark = 1, not_in_creative_inventory = state == "on" and 1 or 0},
		on_construct = function(pos) core.get_node_timer(pos):start(1) end,
		on_timer = function(pos)
			local t = core.get_timeofday()
			local night = t < 0.23 or t > 0.77
			if night ~= (state == "on") then flip(pos, night and "sun_sensor_on" or "sun_sensor") end
			core.get_node_timer(pos):start(4)
		end})

	node("power_lamp_" .. state, {description = "Power Lamp", af_cat = "build", tiles = {"af_power_lamp_" .. state .. ".png"},
		paramtype = "light", light_source = state == "on" and 14 or 0, drop = "afcraft:power_lamp_off",
		groups = {cracky = 2, spark = 1, not_in_creative_inventory = state == "on" and 1 or 0}})
end

node("launch_pad", {description = "Launch Pad\nThrows you upward when powered.", af_cat = "build",
	tiles = {"af_launch_pad.png", "af_iron_block.png"}, groups = {cracky = 2, spark = 1}})
node("alarm", {description = "Alarm\nRings when powered.", af_cat = "build", tiles = {"af_alarm.png"}, groups = {cracky = 2, spark = 1}})

-- doors placed next to live cables open straight away
core.register_on_placenode(function(pos) changed(pos) end)
core.register_on_dignode(function(pos) changed(pos) end)

local I = "afcraft:iron_ingot"
core.register_craft({output = "afcraft:cable_off 12", recipe = {{I, I, I}}})
core.register_craft({output = "afcraft:lever_off", recipe = {{"afcraft:stick"}, {I}, {"group:planks"}}})
core.register_craft({output = "afcraft:button_off 2", recipe = {{I}, {"group:planks"}}})
core.register_craft({output = "afcraft:plate_off", recipe = {{"group:planks", "group:planks"}, {I, ""}}})
core.register_craft({output = "afcraft:sun_sensor", recipe = {{"afcraft:glass", "afcraft:glass"}, {I, I}}})
core.register_craft({output = "afcraft:power_lamp_off", recipe = {{"", I, ""}, {I, "afcraft:torch", I}, {"", I, ""}}})
core.register_craft({output = "afcraft:launch_pad", recipe = {{"", I, ""}, {I, I, I}, {"", "afcraft:cable_off", ""}}})
core.register_craft({output = "afcraft:alarm", recipe = {{I, I}, {I, "afcraft:cable_off"}}})

---------------------------------------------------------------- ready-made
local P = afcraft.presets
P.make.smart_home = function()
	local c, mid = P.block({w = 11, d = 9, wall = "concrete_white", trim = "concrete_cyan", window = "glass_cyan",
		label = "Smart Home", floor = "birch_planks"})
	-- a plate in front of and behind the door opens it
	for _, z in ipairs({0, 2}) do c:set(mid - 1, 1, z, "plate_off") end
	-- lever by the wall, cable under the ceiling to three lamps
	c:set(1, 1, 7, "lever_off"); c:set(1, 2, 7, "cable_off"); c:set(1, 3, 7, "cable_off")
	for x = 1, 9 do c:set(x, 3, 7, "cable_off") end
	for _, x in ipairs({2, 5, 8}) do c:set(x, 4, 7, "power_lamp_off") end
	-- street lamps that light up by themselves at night
	for _, x in ipairs({0, 10}) do c:set(x, 1, 0, "sun_sensor"); c:set(x, 2, 0, "cable_off"); c:set(x, 3, 0, "power_lamp_off") end
	c:set(8, 1, 3, "launch_pad"); c:set(9, 1, 3, "button_off")
	return c
end
table.insert(P.list, {"smart_home", "Smart Home (electricity)"})

afcraft.power = {update = update, powered = powered} -- used by tests
