-- City traffic: cars that drive their own loop, wait at red lights and stop for
-- people. Right-click one to ride along; Shift (or the down button) gets out.
local X = {}
afcraft.traffic = X
local KINDS = {"sedan", "taxi", "police_car", "van", "auto_rickshaw", "bus", "scooter", "supercar", "ambulance", "school_bus", "motorbike", "truck", "ice_cream_van", "convertible", "sultan", "double_decker", "rosso", "nawab"}
local count = 0

-- loop: {{x, z}, ...} in design coordinates; start: which corner it begins at
function X.add(t, world)
	local way = {}
	for i, p in ipairs(t.loop) do way[i] = world(p[1], 1, p[2]) end
	local start = (t.start or 1) % #way + 1
	local from, to = way[(start - 2) % #way + 1], way[start]
	local at = vector.add(from, vector.multiply(vector.subtract(to, from), t.along or 0))
	at.y = at.y - 0.45
	for _, o in ipairs(core.get_objects_inside_radius(at, 3)) do
		local le = o:get_luaentity()
		if le and le.name == "afcraft:traffic" then return end
	end
	count = count + 1
	core.add_entity(at, "afcraft:traffic", core.serialize({way = way, i = start, kind = KINDS[(count - 1) % #KINDS + 1]}))
end

local function blocked(self, pos, dir)
	local ahead = vector.add(pos, vector.multiply(dir, 2.8))
	for _, o in ipairs(core.get_objects_inside_radius(ahead, 1.6)) do
		if o ~= self.object and not o:get_attach() then
			local le = o:get_luaentity()
			if o:is_player() or (le and (le.name == "afcraft:traffic" or le.name:find("^afcraft:villager_"))) then return true end
		end
	end
end

-- wait before a zebra crossing while the light there is red
local function red_light(pos, dir)
	local function under(d)
		return core.get_node(vector.round(vector.new(pos.x + dir.x * d, pos.y - 0.4, pos.z + dir.z * d))).name
	end
	if under(0.5) == "afcraft:road_zebra" or under(2.2) ~= "afcraft:road_zebra" then return false end
	return core.find_node_near(vector.round(pos), 7, "afcraft:signal_red") ~= nil
end

local function get_out(self)
	local player = self.rider and core.get_player_by_name(self.rider)
	self.rider = nil
	if not player then return end
	player:set_detach()
	player:set_eye_offset({x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0})
	player:set_animation({x = 0, y = 0}, 1, 0)
	local pos = self.object:get_pos()
	core.after(0.1, function() if player:is_valid() and pos then player:set_pos(vector.offset(pos, 1.5, 1, 0)) end end)
end

core.register_entity("afcraft:traffic", {
	initial_properties = {visual = "mesh", mesh = "af_sedan.obj", textures = {"af_palette.png"}, visual_size = {x = 1, y = 1},
		physical = false, collisionbox = {-0.8, 0, -0.8, 0.8, 1.6, 0.8}, selectionbox = {-0.8, 0, -0.8, 0.8, 1.6, 0.8},
		use_texture_alpha = true, backface_culling = false, static_save = true},
	on_activate = function(self, data)
		local d = data and data ~= "" and core.deserialize(data)
		if not (d and d.way and #d.way > 1) then self.object:remove() return end
		self.way, self.i, self.kind, self.speed, self.wait = d.way, d.i or 1, d.kind or "sedan", 0, 0
		self.object:set_properties({mesh = "af_" .. self.kind .. ".obj"})
		self.object:set_armor_groups({immortal = 1})
	end,
	get_staticdata = function(self) return core.serialize({way = self.way, i = self.i, kind = self.kind}) end,
	on_rightclick = function(self, clicker)
		if not (clicker and clicker:is_player()) then return end
		local name = clicker:get_player_name()
		if self.rider == name then get_out(self) return end
		if self.rider or clicker:get_attach() then return end
		self.rider = name
		clicker:set_attach(self.object, "", {x = 0, y = -4, z = -6}, {x = 0, y = 0, z = 0})
		clicker:set_animation({x = 1.5, y = 2}, 1, 0)
		clicker:set_eye_offset({x = 0, y = -3, z = 0}, {x = 0, y = 8, z = -10})
		core.chat_send_player(name, "Enjoy the ride. Shift (or the down button) gets out.")
	end,
	-- shift and hit takes a car off the road (creative)
	on_punch = function(self, puncher)
		if puncher and puncher:is_player() and puncher:get_player_control().sneak and core.is_creative_enabled(puncher:get_player_name()) then
			get_out(self); self.object:remove()
		end
		return true
	end,
	on_step = function(self, dt)
		if not self.way then return end
		dt = math.min(dt, 0.25)
		if self.rider then
			local p = core.get_player_by_name(self.rider)
			if not p or p:get_player_control().sneak then get_out(self) end
		end
		local obj = self.object
		local pos = obj:get_pos()
		local goal = self.way[self.i]
		local to = vector.new(goal.x - pos.x, 0, goal.z - pos.z)
		local left = vector.length(to)
		if left < 0.4 then self.i = self.i % #self.way + 1 return end
		local dir = vector.normalize(to)
		obj:set_yaw(core.dir_to_yaw(dir))
		local stop = blocked(self, pos, dir) or red_light(pos, dir)
		-- never stuck for ever behind each other
		self.wait = stop and self.wait + dt or 0
		if self.wait > 20 then stop = false end
		local want = stop and 0 or math.min(5, 1.5 + left)
		self.speed = stop and 0 or math.min(want, self.speed + 4 * dt)
		obj:set_velocity(vector.multiply(dir, math.min(self.speed, left / math.max(dt, 0.05))))
	end,
})
