-- Cars, a boat, a helicopter, and a train that follows rails.
local function say(name, text) core.chat_send_player(name, text) end
local V = {}

---------------------------------------------------------------- riders
local rider_of = {} -- player name -> vehicle entity
-- the character sits with its legs forward; this puts its hips on the seat (tenths of a block)
local SEAT = -1
-- under a roof the rider sits lower, so the head stays inside (resizing the player hides them)
local LOW = {bicycle = 0, motorbike = 0, scooter = -1, auto_rickshaw = -5, convertible = -5, supercar = -6, limousine = -5,
	van = -3, ambulance = -3, ice_cream_van = -3, school_bus = -2, double_decker = -2, tractor = 2, garbage_truck = 0, racing_car = -6,
	monster_truck = 4, speedboat = -4, jet_ski = -3, yacht = -3, cargo_plane = 17, supersonic = 8, glider = 3, stunt_plane = 5,
	rescue_helicopter = -2, airship = -5, sedan = -6, taxi = -6, police_car = -6, sports_car = -8, bus = -1, truck = -2, fire_truck = -2, helicopter = -4, train = -3,
	-- in a plane you sit in the open cockpit on top
	prop_plane = 7, biplane = 6, private_jet = 9, airliner = 15, fighter_jet = 5, seaplane = 7, rocket_plane = 7,
	paper_plane = -1, balloon = -6, ufo = 2,
	sultan = -6, sultan_coupe = -6, rosso = -8, rosso_spider = -6, toofan = -8, nawab = -3, dragon = 14}
local function mount(self, player, seat)
	local name = player:get_player_name()
	if rider_of[name] or self.driver or player:get_attach() then return end
	self.driver, rider_of[name] = name, self
	seat = LOW[self.kind] or seat
	player:set_attach(self.object, "", {x = 0, y = seat, z = 0}, {x = 0, y = 0, z = 0})
	player:set_animation({x = 1.5, y = 2}, 1, 0)
	player:set_eye_offset({x = 0, y = seat + 1, z = 0}, {x = 0, y = 8, z = -10})
	self.held = true -- ignore the key that was already down
	self.steer = 0
	-- start by looking where the vehicle points, so it does not swing away
	player:set_look_horizontal(self.object:get_yaw())
	player:set_look_vertical(0.15)
end

local function dismount(self)
	local name = self.driver
	if not name then return end
	self.driver, rider_of[name] = nil, nil
	local player = core.get_player_by_name(name)
	if not player then return end
	player:set_detach()
	player:set_animation({x = 0, y = 0}, 1, 0)
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	local pos = self.object:get_pos()
	if pos then
		local side = core.yaw_to_dir(self.object:get_yaw() + math.pi / 2)
		core.after(0.1, function()
			local p = core.get_player_by_name(name)
			if p then p:set_pos(vector.new(pos.x + side.x * 1.6, pos.y + 1, pos.z + side.z * 1.6)) end
		end)
	end
end
core.register_on_leaveplayer(function(p) local v = rider_of[p:get_player_name()]; if v then dismount(v) end end)
core.register_on_dieplayer(function(p) local v = rider_of[p:get_player_name()]; if v then dismount(v) end end)

-- A quick hit gets you in. To pick an empty vehicle up, long press on a phone, or hold
-- Shift and hit it with a keyboard: a stray tap must never make it vanish.
local function pick_up(self, puncher, seat)
	if not (puncher and puncher:is_player()) then return true end
	local info = core.get_player_window_information and core.get_player_window_information(puncher:get_player_name())
	local long_press = info and info.touch_controls and not core.registered_tools[puncher:get_wielded_item():get_name()]
	if not (long_press or puncher:get_player_control().sneak) then
		mount(self, puncher, seat or SEAT)
		return true
	end
	if self.driver then return true end
	local name = puncher:get_player_name()
	if core.is_protected(vector.round(self.object:get_pos()), name) or not afcraft.guests.full(name) then return true end
	if not core.is_creative_enabled(name) then
		local left = puncher:get_inventory():add_item("main", "afcraft:" .. self.kind)
		if not left:is_empty() then say(name, "Your inventory is full.") return true end
	end
	if self.cars then for _, o in ipairs(self.cars) do o:remove() end end
	self.object:remove()
	return true
end

local function vehicle_item(kind, label, recipe, on_rail)
	core.register_craftitem("afcraft:" .. kind, {description = label .. "\nPlace it, then right-click to get in.",
		af_cat = "item", inventory_image = "af_icon_" .. kind .. ".png", stack_max = 1,
		on_place = function(stack, placer, pointed)
			if pointed.type ~= "node" then return stack end
			local name = placer:get_player_name()
			local pos = on_rail and vector.new(pointed.under) or vector.new(pointed.above)
			if core.is_protected(pos, name) then return stack end
			if on_rail and core.get_node(pos).name ~= "afcraft:rail" then say(name, "Place the train on a rail.") return stack end
			if not on_rail then pos.y = pos.y - 0.45 end
			local obj = core.add_entity(pos, "afcraft:" .. kind)
			if obj then
				obj:set_yaw(math.floor(placer:get_look_horizontal() / (math.pi / 2) + 0.5) * math.pi / 2)
				if not core.is_creative_enabled(name) then stack:take_item() end
			end
			return stack
		end})
	if recipe then core.register_craft({type = recipe.shapeless and "shapeless" or "shaped", output = "afcraft:" .. kind,
		recipe = recipe.shapeless or recipe}) end
end

---------------------------------------------------------------- road, water and air
local I, G, W = "afcraft:iron_ingot", "afcraft:glass", "group:planks"
local function road(dye)
	return {{"", G, ""}, {I, "afcraft:dye_" .. dye, I}, {"afcraft:coal", I, "afcraft:coal"}}
end
local FLEET = {
	-- kind, label, top speed, pick-up, turning, half width, height, recipe
	{"sedan", "Family Car", 11, 6, 2.2, 0.75, 1.3, road("blue")},
	{"sports_car", "Sports Car", 19, 11, 2.6, 0.75, 1.0, road("red")},
	{"taxi", "Taxi", 12, 6, 2.2, 0.75, 1.4, road("yellow")},
	{"police_car", "Police Car", 16, 9, 2.4, 0.75, 1.4, road("white")},
	{"jeep", "Jeep", 10, 6, 2.0, 0.75, 1.5, road("green")},
	{"truck", "Truck", 8, 3, 1.5, 0.8, 1.7, road("orange")},
	{"fire_truck", "Fire Truck", 9, 4, 1.5, 0.8, 1.8, {{I, "afcraft:dye_red", I}, {I, I, I}, {"afcraft:coal", "", "afcraft:coal"}}},
	{"bus", "Bus", 8, 3, 1.3, 0.8, 1.9, {{I, G, I}, {I, "afcraft:dye_cyan", I}, {"afcraft:coal", I, "afcraft:coal"}}},
	{"kart", "Racing Kart", 14, 12, 3.2, 0.5, 0.8, road("purple")},
	{"boat", "Boat", 9, 4, 1.8, 0.7, 0.6, {{W, "", W}, {W, W, W}}, water = true},
	{"helicopter", "Helicopter", 14, 6, 2.0, 0.75, 1.8, {{I, I, I}, {"", I, G}, {I, I, I}}, air = true},
	-- planes need speed before they lift (plane = that speed)
	{"prop_plane", "Propeller Plane", 18, 5, 1.6, 0.9, 1.6, {{"", I, ""}, {I, "afcraft:dye_red", I}, {"", I, "afcraft:coal"}}, plane = 8},
	{"biplane", "Old Biplane", 15, 5, 1.8, 0.9, 1.8, {{I, I, I}, {"", "afcraft:dye_yellow", ""}, {I, I, I}}, plane = 7},
	{"private_jet", "Private Jet", 28, 7, 1.4, 1.0, 1.8, {{"", I, G}, {I, I, I}, {"", I, "afcraft:coal"}}, plane = 11},
	{"airliner", "Jumbo Airliner", 26, 5, 0.9, 1.4, 2.4, {{I, G, I}, {I, I, I}, {"afcraft:coal", I, "afcraft:coal"}}, plane = 12},
	{"fighter_jet", "Fighter Jet", 34, 12, 2.2, 0.9, 1.5, {{"", I, ""}, {I, I, I}, {"afcraft:coal", "", "afcraft:coal"}}, plane = 13},
	{"seaplane", "Seaplane", 17, 5, 1.6, 0.9, 1.6, {{"", I, ""}, {I, "afcraft:dye_orange", I}, {W, "", W}}, plane = 8, water = true},
	{"rocket_plane", "Rocket Plane", 38, 14, 1.5, 0.9, 1.6, {{"", I, ""}, {"afcraft:coal", I, "afcraft:coal"}, {"afcraft:coal", "", "afcraft:coal"}}, plane = 14},
	{"paper_plane", "Giant Paper Plane", 13, 4, 2.2, 0.9, 0.9, {{W, "", ""}, {W, W, ""}, {W, "", ""}}, plane = 5},
	{"balloon", "Hot Air Balloon", 5, 2, 1.0, 0.9, 2.0, {{"afcraft:dye_red", "afcraft:dye_yellow", "afcraft:dye_blue"}, {I, "", I}, {"", W, ""}}, air = true},
	{"ufo", "Flying Saucer", 22, 9, 2.6, 1.2, 1.2, {{"", G, ""}, {I, "afcraft:dye_cyan", I}, {"", I, ""}}, air = true},
	{"bicycle", "Bicycle", 7, 4, 3.0, 0.4, 1.0, {{"", I, ""}, {I, "afcraft:stick", I}}},
	{"motorbike", "Motorbike", 20, 12, 2.8, 0.4, 1.0, {shapeless = {"afcraft:bicycle", "afcraft:coal"}}},
	{"scooter", "Scooter", 12, 8, 3.0, 0.4, 1.0, {shapeless = {"afcraft:bicycle", "afcraft:iron_ingot"}}},
	{"auto_rickshaw", "Auto Rickshaw", 9, 6, 3.0, 0.65, 1.6, {shapeless = {"afcraft:scooter", "afcraft:dye_yellow"}}},
	{"convertible", "Convertible", 16, 9, 2.5, 0.75, 1.1, {shapeless = {"afcraft:sedan", "afcraft:dye_white"}}},
	{"supercar", "Super Car", 24, 14, 2.6, 0.75, 1.0, {shapeless = {"afcraft:sports_car", "afcraft:dye_yellow"}}},
	{"limousine", "Limousine", 12, 5, 1.5, 0.8, 1.6, {shapeless = {"afcraft:sedan", "afcraft:dye_black"}}},
	{"van", "Van", 11, 5, 2.0, 0.8, 1.9, {shapeless = {"afcraft:sedan", "afcraft:iron_ingot"}}},
	{"ambulance", "Ambulance", 15, 7, 2.0, 0.8, 2.0, {shapeless = {"afcraft:van", "afcraft:dye_red"}}},
	{"ice_cream_van", "Ice Cream Van", 8, 4, 2.0, 0.8, 2.0, {shapeless = {"afcraft:van", "afcraft:dye_white"}}},
	{"school_bus", "School Bus", 9, 3, 1.3, 0.8, 2.0, {shapeless = {"afcraft:bus", "afcraft:dye_yellow"}}},
	{"double_decker", "Double Decker Bus", 8, 3, 1.2, 0.85, 3.1, {shapeless = {"afcraft:bus", "afcraft:dye_red"}}},
	{"tractor", "Tractor", 6, 3, 2.0, 0.75, 1.6, {shapeless = {"afcraft:jeep", "afcraft:iron_ingot"}}},
	{"garbage_truck", "Garbage Truck", 7, 3, 1.4, 0.85, 2.0, {shapeless = {"afcraft:truck", "afcraft:iron_ingot"}}},
	{"racing_car", "Formula Racer", 30, 16, 2.8, 0.65, 0.9, {shapeless = {"afcraft:sports_car", "afcraft:dye_blue"}}},
	{"monster_truck", "Monster Truck", 13, 8, 2.0, 1.1, 2.3, {shapeless = {"afcraft:jeep", "afcraft:dye_black"}}},
	{"speedboat", "Speed Boat", 18, 9, 2.2, 0.75, 0.8, {shapeless = {"afcraft:boat", "afcraft:iron_ingot"}}, water = true},
	{"jet_ski", "Jet Ski", 15, 10, 3.0, 0.45, 0.8, {shapeless = {"afcraft:boat", "afcraft:dye_yellow"}}, water = true},
	{"yacht", "Yacht", 10, 3, 1.2, 1.3, 1.6, {shapeless = {"afcraft:boat", "afcraft:glass"}}, water = true},
	{"cargo_plane", "Cargo Plane", 22, 4, 0.9, 1.5, 2.6, {shapeless = {"afcraft:airliner", "afcraft:chest"}}, plane = 12},
	{"supersonic", "Supersonic Jet", 40, 12, 1.4, 1.0, 1.7, {shapeless = {"afcraft:private_jet", "afcraft:coal"}}, plane = 14},
	{"glider", "Glider", 14, 4, 1.6, 0.7, 1.2, {shapeless = {"afcraft:paper_plane", "afcraft:glass"}}, plane = 6},
	{"stunt_plane", "Stunt Plane", 22, 8, 2.6, 0.8, 1.9, {shapeless = {"afcraft:prop_plane", "afcraft:dye_blue"}}, plane = 8},
	{"rescue_helicopter", "Rescue Helicopter", 16, 7, 2.2, 0.75, 2.1, {shapeless = {"afcraft:helicopter", "afcraft:dye_red"}}, air = true},
	{"airship", "Airship", 8, 2, 0.9, 1.4, 2.4, {shapeless = {"afcraft:balloon", "afcraft:iron_ingot"}}, air = true},
	{"sultan", "Sultan RS", 26, 13, 2.6, 0.8, 1.4, {shapeless = {"afcraft:sedan", "afcraft:dye_blue", "afcraft:iron_ingot"}}},
	{"sultan_coupe", "Sultan Coupe", 25, 13, 2.7, 0.8, 1.4, {shapeless = {"afcraft:sultan", "afcraft:dye_black"}}},
	{"rosso", "Rosso V8", 30, 15, 2.8, 0.8, 1.15, {shapeless = {"afcraft:sports_car", "afcraft:dye_red", "afcraft:iron_ingot"}}},
	{"rosso_spider", "Rosso Spider", 28, 15, 2.8, 0.8, 1.0, {shapeless = {"afcraft:rosso", "afcraft:glass"}}},
	{"toofan", "Toofan Hypercar", 36, 18, 2.7, 0.8, 1.15, {shapeless = {"afcraft:supercar", "afcraft:iron_ingot"}}},
	{"nawab", "Nawab Luxury SUV", 17, 8, 2.1, 0.85, 2.0, {shapeless = {"afcraft:jeep", "afcraft:glass"}}},
	{"dragon", "Dragon", 24, 10, 2.4, 0.9, 2.2, {shapeless = {"afcraft:airship", "afcraft:crystal"}}, air = true},
}

local function in_water(pos) return core.get_item_group(core.get_node(pos).name, "water") > 0 end
local function wet_at(pos) return in_water(vector.offset(pos, 0, -0.3, 0)) or in_water(vector.offset(pos, 0, 0.1, 0)) end

for _, v in ipairs(FLEET) do
	local kind, label, top, pickup, turn = v[1], v[2], v[3], v[4], v[5]
	V[kind] = v
	local box = {-v[6], 0, -v[6], v[6], v[7], v[6]}
	core.register_entity("afcraft:" .. kind, {
		initial_properties = {visual = "mesh", mesh = "af_" .. kind .. ".obj", textures = {"af_palette.png"},
			visual_size = {x = 1, y = 1}, physical = true, collide_with_objects = true, collisionbox = box,
			selectionbox = box, use_texture_alpha = true, stepheight = (v.water or v.air) and 0.3 or 1.1, static_save = true, backface_culling = false},
		on_activate = function(self)
			self.kind, self.speed, self.flies = kind, 0, v.air
			self.object:set_armor_groups({immortal = 1})
		end,
		get_staticdata = function() return "parked" end,
		on_rightclick = function(self, clicker)
			if not (clicker and clicker:is_player()) then return end
			if self.driver == clicker:get_player_name() then dismount(self) else mount(self, clicker, SEAT) end
		end,
		on_punch = function(self, puncher) return pick_up(self, puncher) end,
		on_step = function(self, dt, moveresult)
			local obj = self.object
			local pos = obj:get_pos()
			local player = self.driver and core.get_player_by_name(self.driver)
			local c = player and player:get_player_control() or {}
			local ground = moveresult and moveresult.touching_ground
			if c.sneak and not self.held and (not (v.air or v.plane) or ground or (v.water and wet_at(pos))) then dismount(self) player, c = nil, {} end
			if not (c.sneak or c.jump) then self.held = false end
			if kind == "dragon" then afcraft.fun.dragon(self, dt, player, c) end
			local wet = in_water(vector.offset(pos, 0, 0.1, 0))
			-- speed
			local limit = top
			local flying = v.plane and not ground and not wet_at(pos)
			if flying then -- no water or road rules in the sky
			elseif v.water and not wet and not in_water(vector.offset(pos, 0, -0.4, 0)) then limit = v.plane and top or 1 end
			if not v.water and not v.air and wet then limit = 2 end
			-- good roads are faster
			if not v.water and not v.air and core.get_node(vector.offset(pos, 0, -0.4, 0)).name:find("^afcraft:road") then limit = limit * 1.3 end
			local ask = player and afcraft.drive.read(player, v.air) or {}
			if v.plane then ask.hand = false end
			local s = self.speed
			if ask.brake or ask.hand then
				local stop = pickup * (ask.hand and 4 or 2.6) * dt
				s = s > 0 and math.max(0, s - stop) or math.min(0, s + stop)
			elseif ask.gas then s = s + pickup * (s < 0 and 2.2 or 1) * dt
			elseif ask.reverse then s = s - pickup * (s > 0 and 2.2 or 0.8) * dt
			elseif flying then s = s - s * math.min(1, dt * 0.03) -- planes keep cruising
			else s = s - s * math.min(1, dt * 0.7) end
			s = math.max(-limit * 0.4, math.min(limit, s))
			-- walls stop the vehicle
			if moveresult and moveresult.collides then
				for _, hit in ipairs(moveresult.collisions) do
					if hit.axis ~= "y" and hit.type == "node" then
						local now = obj:get_velocity()
						if math.abs(now.x) + math.abs(now.z) < math.abs(s) * 0.3 then s = 0 end
					end
				end
			end
			self.speed = s
			local yaw = obj:get_yaw()
			-- the wheel turns smoothly and springs back
			local want = (ask.left and 1 or 0) - (ask.right and 1 or 0)
			-- easy driving: no wheel needed, the vehicle goes where you look
			local follow = player and afcraft.drive.options(player).mode == "easy" and want == 0 and
				(v.air or (not v.plane and (ask.gas or ask.reverse)) or math.abs(s) > 0.5)
			if follow then
				local diff = (player:get_look_horizontal() - yaw + math.pi) % (2 * math.pi) - math.pi
				if math.abs(diff) > 0.02 then
					local step = turn * 1.3 * dt * afcraft.drive.sensitivity(player)
					if not (v.air or v.water) then step = step * math.max(0.25, math.min(1, math.abs(s) / 3)) end
					yaw = yaw + math.max(-step, math.min(step, diff))
					obj:set_yaw(yaw)
				end
				want = 0
				self.steer_to = math.max(-1, math.min(1, diff * 2))
			else
				self.steer_to = nil
			end
			local now = self.steer or 0
			now = now + math.max(-dt * 4, math.min(dt * 4, want - now))
			self.steer = now
			if follow then
				self.steer = self.steer_to
			elseif math.abs(now) > 0.02 then
				local grip = (v.air or v.water) and 1 or math.max(-1, math.min(1, s / 4))
				local by = now * turn * grip * dt * (player and afcraft.drive.sensitivity(player) or 1)
				yaw = yaw + by
				obj:set_yaw(yaw)
				if player then player:set_look_horizontal(player:get_look_horizontal() + by) end
			end
			local dir = core.yaw_to_dir(yaw)
			local vy = obj:get_velocity().y
			local ay = -12
			if v.air and player then
				ay = 0
				vy = c.jump and 5 or (c.sneak and not self.held and -5 or 0)
			elseif v.plane and player and (flying or math.abs(s) >= v.plane) then
				-- look up to climb, down to dive; space and sneak work too
				ay = 0
				if s >= v.plane * 0.8 then
					vy = -math.sin(player:get_look_vertical() - 0.12) * s * 0.8
					if c.jump and not afcraft.drive.is_touch(self.driver) then vy = 7 end
					if c.sneak and not self.held then vy = -7 end
					if not flying and vy < 0.5 then vy, ay = 0, -12 end
				else
					vy = -3 -- too slow: glide gently down
				end
			elseif v.plane and flying then
				ay, vy = 0, -3
			elseif v.water and wet then
				ay, vy = 0, 1.2
			elseif v.water and in_water(vector.offset(pos, 0, -0.15, 0)) then
				ay, vy = 0, 0
			end
			obj:set_acceleration({x = 0, y = ay, z = 0})
			obj:set_velocity({x = dir.x * s, y = math.max(vy, -20), z = dir.z * s})
		end,
	})
	vehicle_item(kind, label, v[8])
end

---------------------------------------------------------------- the train
core.register_node("afcraft:rail", {description = "Rail", af_cat = "build", drawtype = "raillike",
	tiles = {"af_rail.png", "af_rail_curve.png", "af_rail_t.png", "af_rail_x.png"}, inventory_image = "af_rail.png",
	wield_image = "af_rail.png", paramtype = "light", sunlight_propagates = true, walkable = false, use_texture_alpha = "clip",
	selection_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, -0.4, 0.5}},
	groups = {cracky = 3, attached_node = 1, connect_to_raillike = core.raillike_group("afrail")}, sounds = afcraft.sounds.metal})
core.register_craft({output = "afcraft:rail 16", recipe = {{I, "", I}, {I, "afcraft:stick", I}, {I, "", I}}})

local WAGONS, GAP, TOP = 3, 1.75, 12
local function is_rail(p) return core.get_node(p).name == "afcraft:rail" end

-- the next rail cell: straight on, then right, then left, level, up or down
local function next_cell(cell, dir)
	for _, d in ipairs({dir, vector.new(dir.z, 0, -dir.x), vector.new(-dir.z, 0, dir.x)}) do
		for _, dy in ipairs({0, 1, -1}) do
			local n = vector.new(cell.x + d.x, cell.y + dy, cell.z + d.z)
			if is_rail(n) then return n, d end
		end
	end
end

-- where the train is, t of the way from one cell to the next
local function point(e) return vector.add(e.cell, vector.multiply(vector.subtract(e.to or e.cell, e.cell), e.t)) end

-- the history entry the given distance behind the engine
local function behind(self, dist)
	local last, walked, prev = self.trail[1], 0, point(self)
	for _, e in ipairs(self.trail) do
		local p = point(e)
		walked = walked + vector.distance(prev, p)
		prev, last = p, e
		if walked >= dist then break end
	end
	return last
end

local function face(obj, from, to)
	if from and to and (from.x ~= to.x or from.z ~= to.z) then obj:set_yaw(core.dir_to_yaw(vector.subtract(to, from))) end
end

-- swap ends, so a train at the end of the line can drive back
local function reverse(self)
	if not (self.to and self.trail and #self.trail > 1) then
		self.dir = vector.multiply(self.dir, -1)
		self.to, self.t, self.trail = nil, 0, {}
		return
	end
	local path = {{cell = self.cell, to = self.to, t = self.t}}
	local length, walked, prev = WAGONS * GAP, 0, point(self)
	for _, e in ipairs(self.trail) do
		local p = point(e)
		walked = walked + vector.distance(prev, p)
		prev = p
		path[#path + 1] = e
		if walked >= length then break end
	end
	local flipped = {}
	for i = #path, 1, -1 do
		local e = path[i]
		if e.to then flipped[#flipped + 1] = {cell = e.to, to = e.cell, t = 1 - e.t} end
	end
	local head = table.remove(flipped, 1)
	if not head then return end
	self.cell, self.to, self.t = head.cell, head.to, head.t
	self.dir = vector.new(self.to.x - self.cell.x, 0, self.to.z - self.cell.z)
	self.trail = flipped
end

local function drive(self, dt)
	local left = self.speed * dt
	while left > 0 do
		if not self.to then
			local n, d = next_cell(self.cell, self.dir)
			if not n then self.speed = 0 return end
			self.to, self.dir, self.t = n, d, 0
		end
		local step = math.min(left, 1 - self.t)
		self.t, left = self.t + step, left - step
		if self.t >= 1 then self.cell, self.to, self.t = self.to, nil, 0 end
		local newest = self.trail[1]
		if not newest or vector.distance(point(newest), point(self)) >= 0.2 then
			table.insert(self.trail, 1, {cell = self.cell, to = self.to, t = self.t})
			self.trail[60] = nil
		end
	end
end

core.register_entity("afcraft:wagon", {
	initial_properties = {visual = "mesh", mesh = "af_wagon.obj", textures = {"af_palette.png"}, visual_size = {x = 1, y = 1},
		physical = false, collisionbox = {-0.5, 0, -0.5, 0.5, 1, 0.5}, selectionbox = {-0.5, 0, -0.5, 0.5, 1, 0.5},
		static_save = false, backface_culling = false},
	on_activate = function(self) self.object:set_armor_groups({immortal = 1}) end,
	on_rightclick = function(self, clicker)
		if not (clicker and clicker:is_player()) then return end
		if self.driver == clicker:get_player_name() then dismount(self) else mount(self, clicker, 0) end
	end,
	on_punch = function(self, puncher) if puncher and puncher:is_player() then mount(self, puncher, 0) end return true end,
	on_step = function(self)
		if not (self.engine and self.engine:get_pos()) then if self.driver then dismount(self) end self.object:remove() return end
		local player = self.driver and core.get_player_by_name(self.driver)
		local c = player and player:get_player_control() or {}
		if c.sneak and not self.held then dismount(self) end
		if not c.sneak then self.held = false end
	end,
})

core.register_entity("afcraft:train", {
	initial_properties = {visual = "mesh", mesh = "af_locomotive.obj", textures = {"af_palette.png"}, visual_size = {x = 1, y = 1},
		physical = false, collisionbox = {-0.55, 0, -0.55, 0.55, 1.6, 0.55}, selectionbox = {-0.55, 0, -0.55, 0.55, 1.6, 0.55},
		static_save = true, backface_culling = false},
	on_activate = function(self, staticdata)
		self.kind, self.speed, self.t, self.trail, self.cars = "train", 0, 0, {}, {}
		self.object:set_armor_groups({immortal = 1})
		local saved = core.deserialize(staticdata or "", true)
		if saved then self.cell, self.dir = vector.new(saved.cell), vector.new(saved.dir) end
	end,
	get_staticdata = function(self) return self.cell and core.serialize({cell = self.cell, dir = self.dir}) or "" end,
	on_rightclick = function(self, clicker)
		if not (clicker and clicker:is_player()) then return end
		if self.driver == clicker:get_player_name() then dismount(self) else
			mount(self, clicker, 2)
			say(clicker:get_player_name(), "Accelerator: faster. Brake: slower. Back when stopped: turn around. Sneak: get off.")
		end
	end,
	on_punch = function(self, puncher) return pick_up(self, puncher, 2) end,
	on_step = function(self, dt)
		local obj = self.object
		if not self.cell then
			self.cell = vector.round(obj:get_pos())
			self.dir = vector.round(core.yaw_to_dir(obj:get_yaw()))
			if not next_cell(self.cell, self.dir) then self.dir = vector.multiply(self.dir, -1) end
		end
		if #self.cars == 0 then
			for i = 1, WAGONS do
				local car = core.add_entity(obj:get_pos(), "afcraft:wagon")
				if car then car:get_luaentity().engine = obj; self.cars[i] = car end
			end
		end
		local player = self.driver and core.get_player_by_name(self.driver)
		local c = player and player:get_player_control() or {}
		if c.sneak and not self.held then dismount(self) end
		if not c.sneak then self.held = false end
		local ask = player and afcraft.drive.read(player) or {}
		if ask.gas and not self.gas_was and self.speed == 0 and not self.to and not next_cell(self.cell, self.dir) then reverse(self) end
		self.gas_was = ask.gas
		if ask.brake or ask.hand then self.speed = math.max(0, self.speed - 9 * dt)
		elseif ask.gas then self.speed = math.min(TOP, self.speed + 4 * dt)
		elseif ask.reverse then
			if self.speed > 0 then self.speed = math.max(0, self.speed - 8 * dt); self.braked = true
			elseif not self.braked then reverse(self); self.braked = true end
		elseif not self.driver then self.speed = math.max(0, self.speed - 2 * dt)
		else self.speed = math.max(0, self.speed - 0.4 * dt) end
		if not ask.reverse then self.braked = false end
		dt = math.min(dt, 0.2)
		if self.speed > 0 then drive(self, dt) end
		local here = point(self)
		local seen = self.shown or here
		face(obj, seen, here)
		obj:set_pos(vector.offset(here, 0, -0.4, 0))
		self.shown = here
		for i, car in ipairs(self.cars) do
			if car:get_pos() then
				local e = behind(self, i * GAP) or self
				local p = point(e)
				face(car, e.cell, e.to)
				car:set_pos(vector.offset(p, 0, -0.4, 0))
			end
		end
	end,
})
vehicle_item("train", "Train", {{I, "", I}, {I, "afcraft:furnace", I}, {I, I, I}}, true)

afcraft.vehicles = {fleet = FLEET, mount = mount, dismount = dismount, reverse = reverse, point = point} -- used by tests
afcraft.vehicles.riding = function(name) return rider_of[name] end

-- on touch screens a short tap means "use" and a long press means "hit", except with tools
core.register_on_mods_loaded(function()
	for name, def in pairs(core.registered_items) do
		if name == "" or (def.type ~= "tool" and not def.on_use) then
			core.override_item(name, {touch_interaction = {pointed_object = "long_dig_short_place",
				pointed_node = "long_dig_short_place", pointed_nothing = "long_dig_short_place"}})
		end
	end
end)

---------------------------------------------------------------- ready-made places
local P = afcraft.presets
local function add(id, label, fn)
	P.make[id] = fn
	table.insert(P.list, {id, label})
end

add("rail_loop", "Railway Loop with Train", function()
	local c = P.canvas(29, 4, 19)
	c:box(0, 0, 0, 28, 0, 18, "grass_block")
	c:walls(2, 0, 3, 26, 0, 16, "gravel")
	c:walls(2, 1, 3, 26, 1, 16, "rail")
	c:box(9, 1, 0, 19, 1, 1, "polished_slate")
	for _, x in ipairs({9, 19}) do c:box(x, 2, 0, x, 3, 0, "iron_block"); c:set(x, 4, 0, "lamp") end
	c.entities = {{14, 1, 3, "afcraft:train"}}
	return c
end)

add("car_park", "Car Park with Vehicles", function()
	local c = P.canvas(25, 5, 17)
	c:box(0, 0, 0, 24, 0, 16, "concrete_grey")
	for x = 0, 24, 4 do c:box(x, 0, 9, x, 0, 15, "concrete_white") end
	c.entities = {}
	for i, kind in ipairs({"sedan", "sports_car", "taxi", "police_car", "jeep", "kart"}) do
		c.entities[i] = {(i - 1) * 4 + 2, 1, 12, "afcraft:" .. kind}
	end
	for i, kind in ipairs({"truck", "bus", "fire_truck"}) do c.entities[#c.entities + 1] = {i * 6, 1, 5, "afcraft:" .. kind} end
	return c
end)

-- the station has real rails now
local old_station = P.make.station
P.make.station = function()
	local c = old_station()
	c:box(0, 1, 9, 40, 1, 15, "air")
	c:box(0, 1, 12, 40, 1, 12, "rail")
	c.entities = {{20, 1, 12, "afcraft:train"}}
	return c
end
