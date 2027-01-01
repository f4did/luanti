-- People you place get on with their day: they walk between the things in their building,
-- work at them, sit down, and visitors go home at night.
local L = {}
afcraft.life = L

local DOING = {
	police = {"Writing a report", "Keeping watch", "Checking a case file"}, policewoman = {"Writing a report", "Keeping watch", "Checking a case file"},
	officer = {"Signing files", "Reading a petition"}, doctor = {"Examining a patient", "Reading test reports", "Writing a prescription"},
	nurse = {"Preparing medicine", "Checking on patients"}, firefighter = {"Checking equipment", "Rolling hoses"},
	teacher = {"Teaching the class", "Marking homework"}, chef = {"Cooking", "Chopping vegetables", "Plating food"},
	shopkeeper = {"Stocking shelves", "Counting stock"}, petkeeper = {"Feeding the pets", "Cleaning cages"},
	banker = {"Counting notes", "Updating a passbook"},
	farmer = {"Sorting seeds", "Checking the crop"}, mason = {"Measuring a wall", "Mixing mortar"}, trader = {"Checking prices", "Packing goods"},
	man = {"Looking around", "Waiting for a friend"}, woman = {"Looking around", "Choosing something"},
	visit = {"Shopping", "Looking around", "Chatting"}, student = {"Studying", "Reading", "Writing notes"},
	patient = {"Waiting for the doctor", "Resting"},
	pilot = {"Checking the weather", "Reading the flight plan"}, air_hostess = {"Greeting passengers", "Preparing the trolley"},
	steward = {"Helping with bags", "Preparing drinks"}, ground_crew = {"Checking the fuel", "Loading bags"},
	scientist = {"Running a test", "Writing results"}, engineer = {"Reading a drawing", "Testing a part"},
	painter = {"Painting", "Mixing colours"}, singer = {"Practising a song"}, gardener = {"Watering plants", "Trimming"},
	grandma = {"Knitting", "Resting"}, grandpa = {"Resting", "Telling a story"}, boy = {"Playing"}, girl = {"Playing"}, clown = {"Juggling"}}
local ALL_NIGHT = {police = true, policewoman = true, doctor = true, nurse = true, firefighter = true, chef = true, pilot = true, air_hostess = true, steward = true, ground_crew = true}

function L.night()
	local t = core.get_timeofday() or 0.5
	return t < 0.22 or t > 0.81
end

local function free(p)
	local n = core.get_node(p).name
	local def = core.registered_nodes[n]
	return def and (not def.walkable or n:find("carpet", 1, true)) and def.liquidtype == "none"
end
local function can_stand(p)
	local below = core.registered_nodes[core.get_node(vector.offset(p, 0, -1, 0)).name]
	return free(p) and free(vector.offset(p, 0, 1, 0)) and below and below.walkable
end
-- can you walk there in a straight line?
local function clear(a, b)
	local d = vector.subtract(b, a)
	local len = math.sqrt(d.x * d.x + d.z * d.z)
	if len < 0.1 then return true end
	local sx, sz = -d.z / len * 0.28, d.x / len * 0.28
	for i = 1, math.ceil(len / 0.4) do
		local t = i / math.ceil(len / 0.4)
		for _, o in ipairs({-1, 1}) do
			local p = vector.round(vector.new(a.x + d.x * t + sx * o, a.y, a.z + d.z * t + sz * o))
			if not can_stand(p) then return false end
		end
	end
	return true
end

local things
local function thing_names()
	if things then return things end
	things = {}
	local pats = {"^afcraft:counter", "^afcraft:table", "^afcraft:computer", "^afcraft:bookshelf", "^afcraft:bed", "^afcraft:fridge",
		"^afcraft:sink", "^afcraft:crate", "^afcraft:cabinet", "^afcraft:furnace", "^afcraft:chest", "^afcraft:tv", "^afcraft:chair_",
		"^afcraft:sofa_", "^afcraft:stool_", "^afcraft:bench", "^afcraft:cash_register", "^afcraft:treadmill", "^afcraft:pot_"}
	for name in pairs(core.registered_nodes) do
		for _, p in ipairs(pats) do if name:find(p) then things[#things + 1] = name break end end
	end
	return things
end
local function is_seat(name) return name:find("^afcraft:chair_") or name:find("^afcraft:sofa_") or name:find("^afcraft:stool_") or name == "afcraft:bench" end

local function scan(home)
	local points = {}
	local found = core.find_nodes_in_area(vector.offset(home, -7, 0, -7), vector.offset(home, 7, 0, 7), thing_names())
	table.shuffle(found)
	for _, n in ipairs(found) do
		for _, d in ipairs({{0, -1}, {-1, 0}, {1, 0}, {0, 1}}) do
			local a = vector.offset(n, d[1], 0, d[2])
			if can_stand(a) and clear(home, a) then
				points[#points + 1] = {stand = a, look = n, seat = is_seat(core.get_node(n).name) and true or false}
				break
			end
		end
		if #points >= 14 then break end
	end
	-- and a few spots just to stroll to
	for _ = 1, 40 do
		local a = vector.offset(home, math.random(-4, 4), 0, math.random(-4, 4))
		if can_stand(a) and clear(home, a) then points[#points + 1] = {stand = a} end
		if #points >= 18 then break end
	end
	return points
end

local function stop(obj) local v = obj:get_velocity(); obj:set_velocity({x = 0, y = v.y, z = 0}) end
local function pose(self, what)
	if self.anim == what then return end
	self.anim = what
	if what == "work" then self.object:set_animation({x = 2.5, y = 3.5}, 0.8, 0.2, true)
	elseif what == "sit" then self.object:set_animation({x = 1.5, y = 2}, 1, 0.2, true)
	elseif what == "walk" then self.object:set_animation({x = 0, y = 1}, 0.9, 0.1, true)
	else self.object:set_animation({x = 0, y = 0}, 1, 0.1, true) end
end
local function label(self, text)
	if self.label == text then return end
	self.label = text
	self.object:set_nametag_attributes({text = text, color = "#fff2c0", bgcolor = "#1c2038c0"})
end

local function get_up(self)
	local task = self.task
	if task and task.seated then
		self.object:set_properties({physical = true})
		self.object:set_pos(vector.offset(task.stand, 0, -0.45, 0))
		self.object:set_acceleration({x = 0, y = -9.8, z = 0})
	end
	self.task = nil
end

local function visible(self, yes)
	if (self.hidden or false) == not yes then return end
	self.hidden = not yes
	self.object:set_properties({is_visible = yes, pointable = yes})
end

local function arrive(self, obj, task)
	stop(obj)
	self.wait = math.random(5, 11)
	task.arrived = true
	if task.look then obj:set_yaw(core.dir_to_yaw(vector.subtract(task.look, task.stand))) end
	if task.seat then
		local taken = false
		for _, o in ipairs(core.get_objects_inside_radius(vector.offset(task.look, 0, -0.57, 0), 0.35)) do
			if o ~= obj and not o:is_player() then taken = true end
		end
		if not taken then
			task.seated = true
			local n = core.get_node(task.look)
			obj:set_properties({physical = false})
			obj:set_velocity(vector.zero()); obj:set_acceleration(vector.zero())
			obj:set_pos(vector.offset(task.look, 0, -0.57, 0))
			obj:set_yaw(core.dir_to_yaw(vector.multiply(core.facedir_to_dir(n.param2 % 4), -1)))
			pose(self, "sit")
			return
		end
	end
	pose(self, task.look and "work" or "stand")
end

-- returns true when it has moved the person itself
function L.step(self, pos, dt)
	if core.settings:get_bool("afcraft_busy") == false then return false end
	if self.scared > 0 then if self.task then get_up(self) end label(self, "") return false end
	local role = self.name:match("villager_(.+)$")
	if not role or not self.home then return false end
	local kind = self.visitor or role
	local obj = self.object
	if L.night() then
		if self.visitor then
			if self.task then get_up(self) end
			label(self, ""); visible(self, false); stop(obj); pose(self, "stand")
			return true
		end
		if not ALL_NIGHT[role] then
			if self.task then get_up(self) end
			local d = vector.subtract(self.home, obj:get_pos())
			if math.abs(d.x) + math.abs(d.z) > 0.6 then
				obj:set_yaw(core.dir_to_yaw(d))
				local dir = core.yaw_to_dir(obj:get_yaw())
				obj:set_velocity({x = dir.x * 0.6, y = obj:get_velocity().y, z = dir.z * 0.6}); pose(self, "walk")
			else stop(obj); pose(self, "stand") end
			label(self, "")
			return true
		end
	end
	visible(self, true)
	local near = false
	for _, p in ipairs(core.get_connected_players()) do if vector.distance(p:get_pos(), pos) < 6 then near = true end end
	local task = self.task
	if task and task.arrived then
		self.wait = self.wait - dt
		if not task.seated then stop(obj) end
		label(self, near and self.doing or "")
		if self.wait <= 0 then get_up(self) pose(self, "stand") end
		return true
	end
	if not task then
		if not self.points or math.random() < 0.02 then self.points = scan(vector.round(self.home)) end
		if #self.points == 0 then return false end
		local pick = self.points[math.random(#self.points)]
		if not clear(vector.round(pos), pick.stand) then
			-- go home first, from where every spot can be reached
			pick = {stand = vector.round(self.home)}
			if not clear(vector.round(pos), pick.stand) then self.points = nil return false end
		end
		task = {stand = pick.stand, look = pick.look, seat = pick.seat, age = 0}
		self.task = task
		local list = DOING[kind] or DOING.man
		self.doing = list[math.random(#list)]
	end
	task.age = task.age + dt
	local to = vector.subtract(task.stand, pos)
	if math.abs(to.x) < 0.25 and math.abs(to.z) < 0.25 then
		arrive(self, obj, task)
	elseif task.age > 12 then
		self.task = nil
		stop(obj); pose(self, "stand")
	else
		obj:set_yaw(core.dir_to_yaw(to))
		local dir = core.yaw_to_dir(obj:get_yaw())
		local speed = math.min(0.9, math.sqrt(to.x * to.x + to.z * to.z) * 3)
		obj:set_velocity({x = dir.x * speed, y = obj:get_velocity().y, z = dir.z * speed})
		pose(self, "walk")
		label(self, "")
	end
	return true
end

---------------------------------------------------------------- filling a place with people
-- floor cells with head room, away from the ones in `taken`; `ok` checks a cell
local function spread(cells, n, taken, seed)
	local r, out = PseudoRandom(seed), {}
	for _ = 1, 4000 do
		if #out >= n or #cells == 0 then break end
		local c = cells[r:next(1, #cells)]
		local far = true
		for _, t in ipairs(taken) do if math.abs(t[1] - c[1]) <= 1 and t[2] == c[2] and math.abs(t[3] - c[3]) <= 1 then far = false break end end
		if far then out[#out + 1] = c; taken[#taken + 1] = c end
	end
	return out
end

-- add visitors to a building drawing (used by ready-made places)
function L.fill(c, count, kind)
	local column = {}
	for _, cell in pairs(c.cells) do
		if cell.name ~= "air" then
			local k = cell.x .. "," .. cell.z
			column[k] = math.max(column[k] or -10, cell.y)
		end
	end
	local spots = {}
	local function at(x, y, z) local e = c.cells[x .. "," .. y .. "," .. z]; return e and e.name end
	local top = math.min(c.h or 16, 24)
	for y = 1, top do for z = 1, c.d - 2 do for x = 1, c.w - 2 do
		local below = at(x, y - 1, z)
		local def = below and core.registered_nodes[below]
		if at(x, y, z) == "air" and at(x, y + 1, z) == "air" and def and below ~= "air" and def.walkable
				and not below:find("fence") and not below:find("stair") and (y == 1 or (column[x .. "," .. z] or 0) > y + 1) then
			spots[#spots + 1] = {x, y, z}
		end
	end end end
	c.entities = c.entities or {}
	local taken = {}
	for _, e in ipairs(c.entities) do taken[#taken + 1] = {e[1], e[2], e[3]} end
	for i, s in ipairs(spread(spots, count, taken, c.w * 131 + c.d * 7 + count)) do
		c.entities[#c.entities + 1] = {s[1], s[2], s[3], "afcraft:villager_" .. (i % 2 == 0 and "woman" or "man"), "stay",
			kind and ("visit:" .. kind) or "visit"}
	end
	return c
end

-- add visitors around where you stand, for places that already exist
function L.populate(player, count)
	local here = vector.round(player:get_pos())
	local spots = {}
	for x = -10, 10 do for z = -10, 10 do
		local p = vector.offset(here, x, 0, z)
		if (math.abs(x) > 1 or math.abs(z) > 1) and can_stand(p) then spots[#spots + 1] = {p.x, p.y, p.z} end
	end end
	local made = 0
	for i, s in ipairs(spread(spots, count, {}, math.random(1, 99999))) do
		local p = vector.new(s[1], s[2], s[3])
		if not core.is_protected(p, player:get_player_name()) and core.add_entity(vector.offset(p, 0, -0.45, 0),
				"afcraft:villager_" .. (i % 2 == 0 and "woman" or "man"), "stay:" .. core.pos_to_string(p) .. "|visit") then
			made = made + 1
		end
	end
	return made
end
