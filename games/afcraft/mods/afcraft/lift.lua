-- Up and down: stacked touch buttons, double tap for the jetpack, and working lifts.
local S = afcraft.sounds
local storage = core.get_mod_storage()
local F = core.formspec_escape
local L = {}
afcraft.lift = L

local function host(name) return core.is_singleplayer() or name == core.settings:get("name") end

---------------------------------------------------------------- lifts
core.register_node("afcraft:lift", {description = "Lift Floor\nPlace one on each floor, one above another.\nWalk into the cabin and press up or down.",
	af_cat = "build", tiles = {"af_lift_top.png", "af_lift_side.png", "af_lift_side.png"}, paramtype = "light",
	light_source = 6, groups = {stone = 2}, sounds = S.metal or S.stone,
	on_rightclick = function(pos, _, player)
		if player and player:is_player() then L.panel(player, pos) end
	end})
core.register_craft({output = "afcraft:lift 2", recipe = {{"afcraft:iron_ingot", "afcraft:iron_ingot", "afcraft:iron_ingot"},
	{"afcraft:iron_ingot", "afcraft:lamp", "afcraft:iron_ingot"}}})

local function open_above(p)
	for dy = 1, 2 do
		local def = core.registered_nodes[core.get_node({x = p.x, y = p.y + dy, z = p.z}).name]
		if not def or def.walkable then return false end
	end
	return true
end

-- every lift floor in this column, lowest first
function L.floors(pos)
	local lo, hi = {x = pos.x, y = pos.y - 220, z = pos.z}, {x = pos.x, y = pos.y + 220, z = pos.z}
	core.load_area(lo, hi)
	local list = {}
	for y = lo.y, hi.y do
		local p = {x = pos.x, y = y, z = pos.z}
		if core.get_node(p).name == "afcraft:lift" and open_above(p) then list[#list + 1] = p end
	end
	return list
end

-- one cabin per shaft; it waits at a floor, doors open, and travels when asked
local cabins, trips = {}, {} -- "x,z" -> object; "x,z" -> trip under way
local SPEED, DOOR = 4, 0.5
local function column(p) return p.x .. "," .. p.z end
local function floor_spot(p) return vector.new(p.x, p.y + 0.5, p.z) end
local function doors(obj, shut) obj:set_properties({mesh = shut and "af_lift_car_shut.obj" or "af_lift_car.obj"}) end

-- the side of the shaft that is open faces the cabin's door
local function facing(p)
	for _, d in ipairs({{0, -1}, {-1, 0}, {1, 0}, {0, 1}}) do
		local def = core.registered_nodes[core.get_node({x = p.x + d[1], y = p.y + 1, z = p.z + d[2]}).name]
		if def and not def.walkable then return core.dir_to_yaw(vector.new(d[1], 0, d[2])) end
	end
	return 0
end

local function cabin_at(pad)
	local key = column(pad)
	local obj = cabins[key]
	if obj and obj:get_pos() then return obj end
	obj = core.add_entity(floor_spot(pad), "afcraft:lift_car")
	if obj then obj:set_yaw(facing(pad)); cabins[key] = obj end
	return obj
end

core.register_entity("afcraft:lift_car", {
	initial_properties = {visual = "mesh", mesh = "af_lift_car.obj", textures = {"af_palette.png"}, visual_size = {x = 1, y = 1},
		physical = false, pointable = false, static_save = false, backface_culling = false, glow = 4},
})

local function release(t)
	local player = t.rider and core.get_player_by_name(t.rider)
	if player and player:get_attach() then
		player:set_detach()
		local to = vector.offset(t.to, 0, 0.55, 0)
		player:set_pos(to)
		core.after(0.15, function() if player:is_valid() then player:set_pos(to) end end)
	end
end

-- send the cabin from where it is to another floor, with a rider or empty
local function travel(obj, key, to, rider)
	trips[key] = {obj = obj, to = to, rider = rider, stage = "close", t = 0}
	doors(obj, true)
	if rider then
		local player = core.get_player_by_name(rider)
		player:set_pos(obj:get_pos())
		player:set_attach(obj, "", {x = 0, y = 1, z = 0}, {x = 0, y = 0, z = 0})
		player:set_look_horizontal(obj:get_yaw())
	end
end

local function ride(player, to, from)
	local name = player:get_player_name()
	from = from or L.pad_under(player) or to
	local key = column(to)
	if trips[key] or player:get_attach() or from.y == to.y then return false end
	local obj = cabin_at(from)
	if not obj then return false end
	local at = obj:get_pos()
	if math.abs(at.y - floor_spot(from).y) > 0.3 then
		-- it is on another floor: call it first
		travel(obj, key, from, nil)
		trips[key].next = {rider = name, from = from, to = to}
		core.chat_send_player(name, "[Lift] The lift is coming...")
		return true
	end
	travel(obj, key, to, name)
	core.sound_play("af_lift", {pos = at, gain = 0.5, max_hear_distance = 16}, true)
	return true
end
L.ride, L.cabins, L.trips = ride, cabins, trips

core.register_globalstep(function(dt)
	dt = math.min(dt, 0.2)
	for key, t in pairs(trips) do
		local pos = t.obj:get_pos()
		t.t = t.t + dt
		if not pos then
			release(t); trips[key] = nil
		elseif t.stage == "close" and t.t >= DOOR then
			t.stage = "move"
		elseif t.stage == "move" then
			local goal = floor_spot(t.to).y
			local left = goal - pos.y
			if math.abs(left) < 0.06 then
				t.obj:set_velocity(vector.zero()); t.obj:set_pos(floor_spot(t.to))
				t.stage, t.t = "open", 0
			else
				-- tall towers: the longer the trip, the faster the cabin
				t.top = t.top or math.max(SPEED, math.min(20, math.abs(left) / 7))
				local speed = math.max(0.6, math.min(t.top, math.abs(left) * 2.5, (t.t - DOOR) * 4 + 0.8))
				t.obj:set_velocity(vector.new(0, speed * (left > 0 and 1 or -1), 0))
				if math.abs(left) < speed * dt * 1.5 then t.obj:set_velocity(vector.zero()); t.obj:set_pos(floor_spot(t.to)) end
			end
		elseif t.stage == "open" and t.t >= 0.4 then
			doors(t.obj, false)
			release(t)
			trips[key] = nil
			local n = t.next
			local player = n and core.get_player_by_name(n.rider)
			-- only if the caller is still waiting by the shaft
			if player and vector.distance(player:get_pos(), n.from) < 3 then ride(player, n.to, n.from) end
		end
	end
end)

-- put the cabin into shafts near players, and take away the far ones
local scan = 0
core.register_globalstep(function(dt)
	scan = scan + dt
	if scan < 1.5 then return end
	scan = 0
	local players = core.get_connected_players()
	for _, player in ipairs(players) do
		local p = vector.round(player:get_pos())
		local found = core.find_nodes_in_area(vector.offset(p, -14, -3, -14), vector.offset(p, 14, 3, 14), "afcraft:lift")
		for _, pad in ipairs(found) do
			local obj = cabins[column(pad)]
			if not (obj and obj:get_pos()) and open_above(pad) then cabin_at(pad) end
		end
	end
	for key, obj in pairs(cabins) do
		local pos = obj:get_pos()
		local near = false
		for _, player in ipairs(players) do
			if pos and vector.distance(player:get_pos(), pos) < 60 then near = true end
		end
		local gone = pos and core.get_node(vector.round(vector.offset(pos, 0, -0.5, 0))).name ~= "afcraft:lift"
		if not trips[key] and (not near or gone) then obj:remove(); cabins[key] = nil end
	end
end)

-- dir 1 goes up one floor, -1 goes down one
function L.go(player, pad, dir)
	local list = L.floors(pad)
	for i, p in ipairs(list) do
		if p.y == pad.y then
			local to = list[i + dir]
			if to then ride(player, to, pad) end
			return to ~= nil
		end
	end
	return false
end

core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	for _, t in pairs(trips) do if t.rider == name then release(t); t.rider = nil end end
end)

local panels = {}
function L.panel(player, pos)
	local name = player:get_player_name()
	local list = L.floors(pos)
	if #list < 2 then
		core.chat_send_player(name, "[Lift] Place another Lift Floor straight above or below this one.")
		return
	end
	panels[name] = list
	-- tall towers get several columns, ground floor bottom left
	local rows = math.min(#list, 10)
	local cols = math.ceil(#list / rows)
	local fs = {("formspec_version[6]size[%f,%f]"):format(math.max(6, 1.2 + cols * 3), 1.8 + rows * 0.85) ..
		"style_type[label;font=bold;font_size=+5]label[0.6,0.75;Lift]style_type[label;font=normal;font_size=+0]"}
	local width = cols == 1 and 4.8 or 2.85
	for i = 1, #list do
		local label = i == 1 and "Ground floor" or ("Floor " .. (i - 1))
		if cols > 1 then label = i == 1 and "G" or tostring(i - 1) end
		if list[i].y == pos.y then label = label .. " (here)" end
		local col, row = math.floor((i - 1) / rows), (i - 1) % rows
		fs[#fs + 1] = ("button_exit[%f,%f;%f,0.75;floor_%d;%s]"):format(0.6 + col * 3, 1.3 + (rows - 1 - row) * 0.85, width, i, F(label))
	end
	core.show_formspec(name, "afcraft:lift", table.concat(fs))
end
-- the floor of this shaft that the player is nearest to
local function pos_of(player, list)
	local best = list[1]
	for _, p in ipairs(list) do
		if math.abs(player:get_pos().y - p.y) < math.abs(player:get_pos().y - best.y) then best = p end
	end
	return best
end
core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:lift" then return end
	local list = panels[player:get_player_name()] or {}
	for i, p in ipairs(list) do
		if fields["floor_" .. i] then
			-- only from beside the lift
			if vector.distance(player:get_pos(), {x = p.x, y = player:get_pos().y, z = p.z}) < 6 then ride(player, p, pos_of(player, list)) end
		end
	end
	return true
end)

-- the lift floor the player is standing on (or has just hopped off)
function L.pad_under(player)
	local pos = player:get_pos()
	-- straight down from the feet; a hop may already have started, so look a little way
	for dy = 0.1, 1.8, 0.4 do
		local p = vector.round({x = pos.x, y = pos.y - dy, z = pos.z})
		local name = core.get_node(p).name
		if name == "afcraft:lift" then return p end
		local def = core.registered_nodes[name]
		if def and def.walkable then return end -- solid ground that is not a lift
	end
end

-- designs made with several floors get a lift in the back corner
local function fit(c)
	local l = c.lift
	if not l then return c end
	for f = 0, l.floors - 1 do
		local y = f * l.sh
		c:set(l.x, y, l.z, "lift")
		c:set(l.x, y + 1, l.z, "air")
		c:set(l.x, y + 2, l.z, "air")
	end
	for i = #(c.entities or {}), 1, -1 do
		local e = c.entities[i]
		if e[1] == l.x and e[3] == l.z then table.remove(c.entities, i) end
	end
	return c
end
L.fit = fit
core.register_on_mods_loaded(function()
	for id, make in pairs(afcraft.presets.make) do
		afcraft.presets.make[id] = function(...) return fit(make(...)) end
	end
end)

---------------------------------------------------------------- jetpack
local state = {} -- player name -> {jump, sneak, tap times, on}

local function get(name)
	state[name] = state[name] or {jump = false, sneak = false, t_jump = -9, t_sneak = -9}
	return state[name]
end

local function soften(player, on)
	local groups = player:get_armor_groups()
	groups.fall_damage_add_percent = on and -100 or nil
	player:set_armor_groups(groups)
end

local function set_jetpack(player, on)
	local name = player:get_player_name()
	local s = get(name)
	if (s.on or false) == on then return end
	s.on = on
	local privs = core.get_player_privs(name)
	if on then
		if not privs.fly then privs.fly, s.gave = true, true; core.set_player_privs(name, privs) end
		if host(name) then
			core.settings:set("free_move", "true")
		else
			player:set_physics_override({gravity = 0})
			s.guest = true
		end
		soften(player, true)
		s.landing = nil
		s.hud = player:hud_add({type = "text", position = {x = 0.5, y = 0.86}, offset = {x = 0, y = -40},
			text = "JETPACK ON  -  double tap up or down to stop", number = 0xFFC348, style = 1, z_index = 50})
	else
		if host(name) then core.settings:set("free_move", "false") end
		if s.guest then player:set_physics_override({gravity = 1}); s.guest = nil end
		if s.gave and not core.is_creative_enabled(name) then privs.fly = nil; core.set_player_privs(name, privs) end
		s.gave = nil
		s.landing = 1 -- no fall damage until the ground is reached
		if s.hud then player:hud_remove(s.hud); s.hud = nil end
	end
	core.sound_play("af_jetpack", {to_player = name, gain = 0.35}, true)
end
L.set_jetpack = set_jetpack
function L.jetpack(name) return get(name).on or false end

local function flames(player)
	local p = player:get_pos()
	core.add_particlespawner({amount = 6, time = 0.15, texture = "af_flame.png", glow = 12,
		minpos = vector.offset(p, -0.15, 0.5, -0.15), maxpos = vector.offset(p, 0.15, 0.7, 0.15),
		minvel = {x = -0.3, y = -4, z = -0.3}, maxvel = {x = 0.3, y = -2, z = 0.3},
		minexptime = 0.15, maxexptime = 0.35, minsize = 1, maxsize = 2.2})
end

local function grounded(player)
	local def = core.registered_nodes[core.get_node(vector.round(vector.offset(player:get_pos(), 0, -0.3, 0))).name]
	return def and (def.walkable or def.liquidtype ~= "none" or def.climbable)
end

local DOUBLE = 0.45
local now, puff = 0, 0
function L.step(dt)
	now = now + dt
	puff = puff + dt
	local smoke = puff > 0.12
	if smoke then puff = 0 end
	for _, player in ipairs(core.get_connected_players()) do
		local name = player:get_player_name()
		local s = get(name)
		local c = player:get_player_control()
		local free = not player:get_attach() and not afcraft.vehicles.riding(name) and player:get_hp() > 0
		for _, key in ipairs({"jump", "sneak"}) do
			if c[key] and not s[key] and free then
				local pad = not s.on and L.pad_under(player)
				if pad then
					L.go(player, pad, key == "jump" and 1 or -1)
					s["t_" .. key] = -9
				elseif now - s["t_" .. key] < DOUBLE then
					s["t_" .. key] = -9
					set_jetpack(player, not s.on)
				else
					s["t_" .. key] = now
				end
			end
			s[key] = c[key]
		end
		if s.on then
			if not free then
				set_jetpack(player, false)
			else
				if s.guest then
					local want = c.jump and 6 or (c.sneak and -6 or 0)
					player:add_velocity({x = 0, y = want - player:get_velocity().y, z = 0})
				end
				if smoke and not grounded(player) then flames(player) end
			end
		elseif s.landing then
			s.landing = s.landing + dt
			if s.landing > 1.6 and grounded(player) then s.landing = nil; soften(player, false) end
		end
	end
end
core.register_globalstep(L.step)

---------------------------------------------------------------- the two buttons, one above the other
-- only moved once, so a layout you edit yourself afterwards is left alone
function L.stacked_layout(saved)
	local data = saved and saved ~= "" and core.parse_json(saved, nil, false)
	local function at(x, y) return {position_x = 1, position_y = 1, offset_x = x, offset_y = y} end
	local layout = data and data.layout or {dig = at(-2, -2.75), place = at(-2, -4.25), zoom = at(-0.75, -3.9), overflow = at(-0.75, -5)}
	layout.jump = at(-1, -1.7)
	layout.sneak = at(-1, -0.6)
	layout.aux1 = at(-2.4, -0.6)
	return core.write_json({version = 1, layout = layout})
end

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	soften(player, false)
	if not host(name) then return end
	core.settings:set("free_move", "false")
	core.settings:set("doubletap_jump", "false") -- the jetpack handles double taps itself
	if core.settings:get("afcraft_lift_buttons") ~= "1" then
		core.settings:set("touch_layout", L.stacked_layout(core.settings:get("touch_layout")))
		core.settings:set("afcraft_lift_buttons", "1")
	end
end)
core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	if state[name] and state[name].on then set_jetpack(player, false) end
	state[name], panels[name] = nil, nil
end)
core.register_on_shutdown(function()
	for name, s in pairs(state) do
		if s.on and host(name) then core.settings:set("free_move", "false") end
	end
end)
