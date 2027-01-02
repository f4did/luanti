-- Construction workers put a building up block by block while you watch (0.23).
local C = {jobs = {}}
afcraft.crew = C
local jobs = C.jobs
local TICK = 0.25

local function say(name, text) core.chat_send_player(name, "[Buildings] " .. text) end
local function clock(s)
	s = math.max(0, math.ceil(s))
	return ("%d:%02d"):format(math.floor(s / 60), s % 60)
end
-- bigger buildings take longer: a minute or two for a house, several for a tower, ten for a city
function C.duration(blocks)
	return math.max(60, math.min(600, 40 + math.sqrt(blocks) * 1.4))
end

---------------------------------------------------------------- the workers
local WALK, WORK = {x = 0, y = 1}, {x = 2.5, y = 3.5}
local function animate(self, which)
	if self.anim ~= which then
		self.anim = which
		self.object:set_animation(which, which == WALK and 1.6 or 2, 0)
	end
end
local tex = "af_mob_villager_worker.png"
core.register_entity("afcraft:crew_worker", {
	initial_properties = {visual = "mesh", mesh = "af_villager_worker.glb", textures = {tex, tex, tex, tex, tex, tex},
		visual_size = {x = 7.5, y = 7.5}, physical = false, collisionbox = {-0.3, 0, -0.3, 0.3, 1.8, 0.3},
		static_save = false, backface_culling = false, infotext = "Construction worker"},
	on_activate = function(self)
		self.object:set_armor_groups({immortal = 1})
		animate(self, WORK)
	end,
	on_step = function(self)
		if not self.target then return end
		local pos = self.object:get_pos()
		local gap = vector.subtract(self.target, pos)
		local far = vector.length(gap)
		if far < 0.35 then
			self.object:set_velocity(vector.zero())
			animate(self, WORK)
		else
			-- hurry when the work has moved far away
			self.object:set_velocity(vector.multiply(vector.normalize(gap), math.max(2.5, math.min(14, far * 2))))
			if math.abs(gap.x) + math.abs(gap.z) > 0.3 then self.object:set_yaw(core.dir_to_yaw(gap)) end
			animate(self, WALK)
		end
	end})

-- keeps the part of a tall building the crew is on awake
local function keep(job, k, pos)
	local block = vector.new(math.floor(pos.x / 16), math.floor(pos.y / 16), math.floor(pos.z / 16))
	local had = job.held[k]
	if had and vector.equals(had.block, block) then return end
	if had then core.forceload_free_block(had.pos, true) end
	job.held[k] = core.forceload_block(pos, true) and {pos = pos, block = block} or nil
end

local function send(job, k, block)
	local stand = vector.offset(block, 0, 0.5, 0)
	keep(job, k, stand)
	local o = job.workers[k]
	if not (o and o:get_pos()) then
		o = core.add_entity(stand, "afcraft:crew_worker")
		job.workers[k] = o
	end
	local e = o and o:get_luaentity()
	if e then e.target = stand end
end

---------------------------------------------------------------- the job
-- bottom layer first; each layer is shared out so every worker has a stretch of wall
local function order(list, crew)
	table.sort(list, function(a, b)
		local p, q = a.pos, b.pos
		if p.y ~= q.y then return p.y < q.y end
		if p.x ~= q.x then return p.x < q.x end
		if p.x % 2 == 0 then return p.z < q.z end
		return p.z > q.z
	end)
	local out, i = {}, 1
	while i <= #list do
		local j = i
		while j < #list and list[j + 1].pos.y == list[i].pos.y do j = j + 1 end
		local n = j - i + 1
		local per = math.ceil(n / crew)
		for step = 0, per - 1 do
			for k = 0, crew - 1 do
				local at = i + k * per + step
				if at <= j then list[at].who = k + 1; out[#out + 1] = list[at] end
			end
		end
		i = j + 1
	end
	return out
end

local function clear_away(job)
	for _, o in pairs(job.workers) do if o:get_pos() then o:remove() end end
	for _, h in pairs(job.held) do core.forceload_free_block(h.pos, true) end
	local player = core.get_player_by_name(job.name)
	if player and job.hud then player:hud_remove(job.hud) end
	jobs[job.name] = nil
end

local function complete(job)
	clear_away(job)
	afcraft.builder.remember(job.name, job.before)
	say(job.name, job.label .. " is finished. " .. #job.before .. " blocks changed." ..
		(job.skipped > 0 and (" " .. job.skipped .. " skipped.") or ""))
	job.finished()
end

local function lay(job, c)
	core.load_area(c.pos)
	local old = core.get_node(c.pos)
	if old.name == "ignore" or not afcraft.builder.writable(c.pos, job.name) then
		job.skipped = job.skipped + 1
		return
	end
	job.before[#job.before + 1] = {pos = c.pos, node = old}
	core.set_node(c.pos, c.node)
end

function C.start(name, label, changes, finished, stopped)
	local solid, clearing = {}, {}
	for _, c in ipairs(changes) do
		-- digging and the hidden foundation are done at once; the crew builds what you can see
		if c.node.name == "air" or (c.rank or 0) < 0 then clearing[#clearing + 1] = c else solid[#solid + 1] = c end
	end
	local crew = math.max(4, math.min(12, math.floor(math.sqrt(#solid) / 12) + 3))
	local job = {name = name, label = label, before = {}, skipped = 0, at = 0, acc = 0, t = 0, shown = 0,
		workers = {}, held = {}, finished = finished, stopped = stopped, total = C.duration(#solid)}
	-- the site is cleared and founded first, then the crew starts at ground level
	if #clearing > 0 then job.skipped = afcraft.builder.write(name, clearing, job.before) end
	job.list = order(solid, crew)
	job.rate = #job.list / job.total
	local player = core.get_player_by_name(name)
	if player then
		job.hud = player:hud_add({type = "text", position = {x = 0.5, y = 0.12}, offset = {x = 0, y = 0},
			text = "", number = 0xFFC348, style = 1, size = {x = 1, y = 1}})
	end
	jobs[name] = job
	say(name, crew .. " workers are building " .. label .. ". About " .. clock(job.total) ..
		". Open Buildings to finish it now or stop.")
	if #job.list == 0 then complete(job) end
end

function C.finish(name)
	local job = jobs[name]
	if not job then return end
	local rest = {}
	for i = job.at + 1, #job.list do rest[#rest + 1] = job.list[i] end
	if #rest > 0 then job.skipped = job.skipped + afcraft.builder.write(name, rest, job.before) end
	complete(job)
end

function C.stop(name)
	local job = jobs[name]
	if not job then return end
	clear_away(job)
	if #job.before > 0 then afcraft.builder.write(name, job.before, {}) end
	say(name, "Building stopped and the ground put back.")
	if job.stopped then job.stopped() end
end

local timer = 0
core.register_globalstep(function(dtime)
	timer = timer + dtime
	if timer < TICK then return end
	local dt = math.min(timer, 1)
	timer = 0
	for name, job in pairs(jobs) do
		job.t = job.t + dt
		job.acc = job.acc + job.rate * dt
		local last = {}
		while job.acc >= 1 and job.at < #job.list do
			job.at = job.at + 1
			job.acc = job.acc - 1
			local c = job.list[job.at]
			lay(job, c)
			last[c.who] = c.pos
		end
		for k, pos in pairs(last) do
			send(job, k, pos)
			if math.random() < 0.12 then
				core.sound_play("af_place", {pos = pos, gain = 0.5, max_hear_distance = 24}, true)
				core.add_particlespawner({amount = 6, time = 0.2, minpos = pos, maxpos = vector.offset(pos, 0, 1, 0),
					minvel = {x = -1, y = 0, z = -1}, maxvel = {x = 1, y = 1.5, z = 1}, minexptime = 0.4, maxexptime = 0.8,
					minsize = 1, maxsize = 2.5, texture = "[fill:4x4:#d8c9a8"})
			end
		end
		job.shown = job.shown + dt
		local player = core.get_player_by_name(name)
		if player and job.hud and job.shown >= 1 then
			job.shown = 0
			player:hud_change(job.hud, "text", ("Building %s: %d%%, %s left"):format(job.label,
				math.floor(job.at / #job.list * 100), clock((#job.list - job.at) / job.rate)))
		end
		if job.at >= #job.list then complete(job) end
	end
end)

-- nothing is left half built when the player or the world closes
core.register_on_leaveplayer(function(player) C.finish(player:get_player_name()) end)
core.register_on_shutdown(function()
	for name in pairs(table.copy(jobs)) do C.finish(name) end
end)
