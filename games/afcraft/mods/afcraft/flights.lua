-- Passenger flights: ask at a flight desk and a jet takes you there. An air
-- hostess serves a snack on the way.
local storage = core.get_mod_storage()
local desks = core.deserialize(storage:get_string("desks")) or {}
local FARE, SPEED, HIGH = 10, 18, 40
local flights, shows = {}, {} -- rider name -> flight; planes flying on their own
local open = {}
local F = core.formspec_escape
local X = {}
local function say(name, text) core.chat_send_player(name, text) end
local function save() storage:set_string("desks", core.serialize(desks)) end

local function desk_index(pos)
	for i, d in ipairs(desks) do if d.x == pos.x and d.y == pos.y and d.z == pos.z then return i end end
end

-- where the plane starts and lands: on the airport's runway if it has one
local function runway(d)
	local found = core.find_nodes_in_area(vector.offset(d, -70, -4, -70), vector.offset(d, 70, 4, 70), "afcraft:runway_light")
	local best
	for _, p in ipairs(found) do
		if not best or vector.distance(p, d) < vector.distance(best, d) then best = p end
	end
	if best then
		local i = desk_index(d)
		if i then desks[i].run = {x = best.x, y = best.y, z = best.z}; save() end
		return vector.offset(best, 0, 1, 0)
	end
end

-- the waypoints of a flight: up, across, down
local function route(from, to, round)
	local top = math.max(from.y, to.y) + HIGH
	local dir = round and vector.new(1, 0, 0) or vector.direction(vector.new(from.x, 0, from.z), vector.new(to.x, 0, to.z))
	local way = {vector.new(from.x + dir.x * 40, top, from.z + dir.z * 40)}
	if round then
		for _, d in ipairs({{90, 0}, {90, 90}, {-60, 90}, {-60, 0}}) do
			way[#way + 1] = vector.new(from.x + d[1], top, from.z + d[2])
		end
	else
		way[#way + 1] = vector.new(to.x - dir.x * 40, top, to.z - dir.z * 40)
	end
	way[#way + 1] = vector.new(to.x, to.y, to.z)
	return way
end

local function new_plane(at) return core.add_entity(at, "afcraft:flight") end

local function finish(name, f, landed)
	flights[name] = nil
	local player = core.get_player_by_name(name)
	if player then
		player:set_detach()
		player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
		player:set_animation({x = 0, y = 0}, 1, 0)
		local to = f.to
		core.after(0.2, function()
			local p = core.get_player_by_name(name)
			if p then p:set_pos(vector.offset(to, 0, 0.6, 0)) end
		end)
		player:get_meta():set_string("afcraft:flying_from", "")
		if landed then say(name, "Pilot: We have landed. Thank you for flying AFCRAFT Air!") end
	end
	if f.obj and f.obj:get_pos() then f.obj:remove() end
end

-- moves a plane one step along its route; true when it has arrived
local function advance(f, dt)
	local goal = f.way[f.leg]
	local pos = f.obj:get_pos()
	local to = vector.subtract(goal, pos)
	local left = vector.length(to)
	-- a very long way is shortened, so no flight takes more than a minute or so
	if left > 500 and f.leg > 1 then
		f.obj:set_pos(vector.subtract(goal, vector.multiply(vector.normalize(to), 150)))
		return false
	end
	f.speed = math.min(SPEED, (f.speed or 2) + dt * 5)
	local speed = f.leg == #f.way and math.max(5, math.min(f.speed, left * 0.6)) or f.speed
	if left <= math.max(1.5, speed * dt * 1.5) then
		f.leg = f.leg + 1
		return f.leg > #f.way
	end
	local v = vector.multiply(vector.normalize(to), speed)
	f.obj:set_velocity(v)
	if math.abs(v.x) + math.abs(v.z) > 0.5 then f.obj:set_yaw(core.dir_to_yaw(v)) end
	return false
end

function X.fly(player, to, round, desk, land)
	local name = player:get_player_name()
	if flights[name] or player:get_attach() or afcraft.vehicles.riding(name) then return false, "Get out of your seat first." end
	local free = core.is_creative_enabled(name)
	if not free and afcraft.people.coins(player) < FARE then return false, "A ticket costs " .. FARE .. " coins." end
	local from = vector.round(player:get_pos())
	local start = desk and runway(desk) or vector.offset(from, 0, 1, 0)
	local obj = new_plane(start)
	if not obj then return false, "No room for a plane here." end
	if not free then afcraft.people.add_coins(player, -FARE) end
	local f = {obj = obj, way = route(start, land or (round and start) or to, round), leg = 1, to = to, t = 0, served = false}
	flights[name] = f
	player:get_meta():set_string("afcraft:flying_from", core.pos_to_string(from))
	player:set_attach(obj, "", {x = 0, y = 15, z = 0}, {x = 0, y = 0, z = 0})
	player:set_animation({x = 1.5, y = 2}, 1, 0)
	player:set_eye_offset({x = 0, y = 16, z = 0}, {x = 0, y = 12, z = -10})
	player:set_look_horizontal(core.dir_to_yaw(vector.subtract(f.way[1], start)))
	player:set_look_vertical(0.3)
	say(name, "Pilot: Fasten your seat belt. Here we go!")
	return true
end

-- the places you can fly to from here
function X.choices(player, pos)
	local list = {{"Sightseeing circle", nil}}
	local n = 0
	for _, d in ipairs(desks) do
		if vector.distance(d, pos) > 60 then
			n = n + 1
			list[#list + 1] = {("Airport %d  (%d, %d)"):format(n, d.x, d.z), vector.offset(d, 0, 0, -2), d.run and vector.offset(vector.new(d.run.x, d.run.y, d.run.z), 0, 1, 0)}
		end
		if #list >= 6 then break end
	end
	local home = core.string_to_pos(player:get_meta():get_string("afcraft:home"))
	if home and vector.distance(home, pos) > 40 then list[#list + 1] = {"My home", home} end
	if vector.distance(pos, vector.new(0, pos.y, 0)) > 120 then
		local y = core.get_spawn_level and core.get_spawn_level(0, 0)
		if y then list[#list + 1] = {"Where the world began", vector.new(0, y, 0)} end
	end
	return list
end

function X.menu(player, pos)
	local near
	for _, d in ipairs(desks) do if vector.distance(d, pos) < 80 then near = vector.new(d.x, d.y, d.z) end end
	if not near then return false end
	local name = player:get_player_name()
	local list = X.choices(player, near)
	open[name] = {list = list, pos = near}
	local fs = {"formspec_version[6]size[9,", tostring(3.4 + #list * 1.05), "]style_type[label;font=bold;font_size=+6]label[0.6,0.75;AFCRAFT Air]",
		"style_type[label;font=normal;font_size=+0]box[0.6,1.2;1.6,0.07;#ffc348]label[0.6,1.75;",
		F(core.is_creative_enabled(name) and "Where shall we fly?" or ("A ticket costs " .. FARE .. " coins. You have " .. afcraft.people.coins(player) .. ".")), "]"}
	for i, c in ipairs(list) do fs[#fs + 1] = ("button[0.6,%f;7.8,0.9;go%d;%s]"):format(2.2 + (i - 1) * 1.05, i, F(c[1])) end
	fs[#fs + 1] = "label[0.6," .. (2.6 + #list * 1.05) .. ";Build more airports to get more places.]"
	core.show_formspec(name, "afcraft:flight", table.concat(fs))
	return true
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:flight" then return end
	local name = player:get_player_name()
	local o = open[name]
	if not o or fields.quit then open[name] = nil return true end
	for i, c in ipairs(o.list) do
		if fields["go" .. i] then
			open[name] = nil
			core.close_formspec(name, formname)
			if vector.distance(player:get_pos(), o.pos) > 90 then return true end
			local ok, why = X.fly(player, c[2] or vector.round(player:get_pos()), not c[2], o.pos, c[3])
			if not ok then say(name, why) end
			break
		end
	end
	return true
end)

-- one snack and drink a day from the cabin crew
function X.snack(player, role)
	local name = player:get_player_name()
	local who = role == "steward" and "Steward" or "Air Hostess"
	local meta, day = player:get_meta(), core.get_day_count() + 1
	if meta:get_int("afcraft:snack_day") == day then say(name, who .. ": Enjoy your flight!") return end
	local inv = player:get_inventory()
	if not inv:room_for_item("main", "afcraft:sandwich") then say(name, who .. ": Your bag is full.") return end
	meta:set_int("afcraft:snack_day", day)
	inv:add_item("main", "afcraft:sandwich")
	inv:add_item("main", "afcraft:fruit_juice")
	say(name, who .. ": Here is a sandwich and some juice. Welcome aboard!")
end

core.register_entity("afcraft:flight", {
	initial_properties = {visual = "mesh", mesh = "af_airliner.obj", textures = {"af_palette.png"}, visual_size = {x = 1, y = 1},
		physical = false, collisionbox = {-1, 0, -1, 1, 2, 1}, pointable = false, static_save = false, backface_culling = false},
})

core.register_globalstep(function(dt)
	dt = math.min(dt, 0.3)
	for name, f in pairs(flights) do
		local player = core.get_player_by_name(name)
		if not player or not (f.obj and f.obj:get_pos()) then
			finish(name, f, false)
		else
			f.t = f.t + dt
			if not f.served and f.t > 6 then
				f.served = true
				X.snack(player, "air_hostess")
			end
			if advance(f, dt) or f.t > 180 then finish(name, f, true) end
		end
	end
	for key, f in pairs(shows) do
		if not (f.obj and f.obj:get_pos()) or advance(f, dt) or f.t > 120 then
			if f.obj and f.obj:get_pos() then f.obj:remove() end
			shows[key] = nil
		else
			f.t = f.t + dt
		end
	end
end)

-- an airport with someone nearby has a plane take off now and then
local function show_flight(key, d)
	local from = runway(d) or vector.offset(d, 0, 2, -18)
	local obj = new_plane(from)
	if obj then shows[key] = {obj = obj, way = route(from, from, true), leg = 1, t = 0} end
end
local wait = 30
core.register_globalstep(function(dt)
	wait = wait - dt
	if wait > 0 then return end
	wait = 100
	for i = #desks, 1, -1 do
		local d = vector.new(desks[i].x, desks[i].y, desks[i].z)
		local node = core.get_node_or_nil(d)
		if node and node.name ~= "afcraft:flight_desk" then table.remove(desks, i); save()
		elseif node and not shows[i] then
			for _, p in ipairs(core.get_connected_players()) do
				if vector.distance(p:get_pos(), d) < 60 then show_flight(i, d) break end
			end
		end
	end
end)

local function leaving(player)
	local name = player:get_player_name()
	local f = flights[name]
	if not f then return end
	flights[name] = nil
	player:set_detach()
	local from = core.string_to_pos(player:get_meta():get_string("afcraft:flying_from"))
	if from then player:set_pos(from) end
	player:get_meta():set_string("afcraft:flying_from", "")
	if f.obj and f.obj:get_pos() then f.obj:remove() end
end
core.register_on_leaveplayer(function(p) leaving(p); open[p:get_player_name()] = nil end)
core.register_on_dieplayer(leaving)
core.register_on_shutdown(function() for _, p in ipairs(core.get_connected_players()) do leaving(p) end end)

local function register_desk(pos)
	if not desk_index(pos) then desks[#desks + 1] = vector.new(pos); save() end
end
core.register_node("afcraft:flight_desk", {description = "Flight Desk\nUse it to fly somewhere.", af_cat = "build",
	tiles = {"af_flight_desk.png"}, light_source = 6, groups = {cracky = 3}, sounds = afcraft.sounds.metal,
	on_construct = function(pos) core.get_meta(pos):set_string("infotext", "Flight desk - AFCRAFT Air"); register_desk(pos) end,
	on_rightclick = function(pos, node, player, stack)
		if player and player:is_player() then register_desk(pos); X.menu(player, pos) end
		return stack
	end,
	after_dig_node = function(pos)
		local i = desk_index(pos)
		if i then table.remove(desks, i); save() end
	end})
core.register_craft({output = "afcraft:flight_desk", recipe = {{"afcraft:iron_ingot", "afcraft:glass", "afcraft:iron_ingot"}, {"group:planks", "group:planks", "group:planks"}}})

X.desks, X.flights, X.show_flight = desks, flights, show_flight
afcraft.flights = X
-- desks placed by ready-made buildings join the list when their area loads
core.register_lbm({name = "afcraft:flight_desks", nodenames = {"afcraft:flight_desk"}, run_at_every_load = true,
	action = function(pos) register_desk(pos) end})
core.register_node("afcraft:runway_light", {description = "Runway Light", af_cat = "build", tiles = {"af_runway_light.png"},
	light_source = 12, groups = {cracky = 3}, sounds = afcraft.sounds.glass})
core.register_craft({output = "afcraft:runway_light 6", recipe = {{"afcraft:glass"}, {"afcraft:coal"}, {"afcraft:stone"}}})
