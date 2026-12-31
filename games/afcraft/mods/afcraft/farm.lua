-- Animal families: feed a male and a female of the same kind and they have a baby that grows up.
local FOOD = {woolly = {["afcraft:wheat"] = true, ["afcraft:tall_grass"] = true}, clucker = {["afcraft:seeds"] = true}}
local HINT = {woolly = "wheat", clucker = "wheat seeds"}
local LIMIT, GROW = 14, 120

local function hearts(pos)
	core.add_particlespawner({amount = 8, time = 0.6, texture = "heart.png", glow = 10,
		minpos = vector.offset(pos, -0.4, 0.8, -0.4), maxpos = vector.offset(pos, 0.4, 1.2, 0.4),
		minvel = {x = 0, y = 0.4, z = 0}, maxvel = {x = 0, y = 0.9, z = 0}, minexptime = 0.8, maxexptime = 1.4, minsize = 1.5, maxsize = 2.5})
end

local function dress(self, kind)
	local size = self.baby and 5.5 or 10
	self.object:set_properties({mesh = "af_" .. kind .. (self.male and "_m" or "") .. ".glb", visual_size = {x = size, y = size},
		infotext = (self.baby and "Baby " or (self.male and "Male " or "Female ")) .. kind})
end

-- family animals are kept with the world and stay near where they were fed
local function keep(self)
	self.placed, self.home = true, self.home or vector.round(self.object:get_pos())
	self.object:set_properties({static_save = true})
end

local function crowd(pos)
	local n = 0
	for _, o in ipairs(core.get_objects_inside_radius(pos, 24)) do
		local e = o:get_luaentity()
		if e and FOOD[e.name:match("^afcraft:(.+)$") or ""] then n = n + 1 end
	end
	return n
end

local function breed(self, kind)
	local pos = self.object:get_pos()
	for _, o in ipairs(core.get_objects_inside_radius(pos, 6)) do
		local e = o:get_luaentity()
		if e and e ~= self and e.name == self.name and e.ready and e.male ~= self.male then
			self.ready, e.ready = nil, nil
			self.wait, e.wait = 90, 90
			local mid = vector.multiply(vector.add(pos, o:get_pos()), 0.5)
			local child = core.add_entity(vector.offset(mid, 0, 0.3, 0), self.name)
			if child then
				local b = child:get_luaentity()
				b.baby, b.age, b.male = true, 0, math.random() < 0.5
				keep(b)
				dress(b, kind)
				hearts(mid)
			end
			return true
		end
	end
	return false
end

for kind, food in pairs(FOOD) do
	local def = core.registered_entities["afcraft:" .. kind]
	local activate, step, save = def.on_activate, def.on_step, def.get_staticdata
	def.on_activate = function(self, staticdata, dtime)
		local data, male, age = (staticdata or ""):match("^farm:([^|]*)|(%a)|(%-?%d+)$")
		if not data then
			activate(self, staticdata, dtime)
			self.male = (self.object:get_properties().infotext or ""):sub(1, 4) == "Male"
			return
		end
		activate(self, "stay:" .. data .. "|", dtime)
		self.male = male == "m"
		self.age = tonumber(age)
		self.baby = self.age >= 0
		dress(self, kind)
	end
	def.get_staticdata = function(self)
		if not (self.placed and self.home) then return save(self) end
		return ("farm:%s|%s|%d"):format(core.pos_to_string(self.home), self.male and "m" or "f", self.baby and math.floor(self.age) or -1)
	end
	def.on_step = function(self, dt, ...)
		if self.wait then self.wait = self.wait - dt; if self.wait <= 0 then self.wait = nil end end
		if self.ready then self.ready = self.ready - dt; if self.ready <= 0 then self.ready = nil end end
		if self.baby then
			self.age = self.age + dt
			if self.age >= GROW then self.baby = nil; dress(self, kind) end
		end
		return step(self, dt, ...)
	end
	def.on_rightclick = function(self, clicker)
		if not (clicker and clicker:is_player()) then return end
		local name = clicker:get_player_name()
		local stack = clicker:get_wielded_item()
		if not food[stack:get_name()] then
			core.chat_send_player(name, "[Farm] Hold " .. HINT[kind] .. " and tap to feed. Feed a male and a female to start a family.")
			return
		end
		if self.baby or self.wait or self.ready then return end
		if crowd(self.object:get_pos()) >= LIMIT then core.chat_send_player(name, "[Farm] There are enough animals here.") return end
		if not core.is_creative_enabled(name) then stack:take_item(); clicker:set_wielded_item(stack) end
		keep(self)
		self.ready = 60
		hearts(self.object:get_pos())
		breed(self, kind)
	end
end
