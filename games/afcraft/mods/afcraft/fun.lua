-- The wild stuff: dragon fire, jump pads, grappling hook, parachute and fireworks (0.22).
local F = {}
afcraft.fun = F

local COLOURS = {"#ff4d6d", "#ffd23f", "#3ee6a0", "#46c8ff", "#c77dff", "#ff8c42"}
local function spark(pos, colour, n, spread, life, size)
	core.add_particlespawner({amount = n, time = 0.05, minpos = pos, maxpos = pos,
		minvel = {x = -spread, y = -spread, z = -spread}, maxvel = {x = spread, y = spread, z = spread},
		minacc = {x = 0, y = -4, z = 0}, maxacc = {x = 0, y = -4, z = 0}, minexptime = life * 0.5, maxexptime = life,
		minsize = size * 0.6, maxsize = size, glow = 14, texture = "[fill:4x4:" .. colour})
end
local function burst(pos)
	local c = COLOURS[math.random(#COLOURS)]
	spark(pos, c, 130, 9, 2.0, 8)
	spark(pos, "#ffffff", 30, 4, 1.2, 6)
	core.sound_play("af_place", {pos = pos, gain = 1.0, pitch = 0.5, max_hear_distance = 60}, true)
end

---------------------------------------------------------------- soft landings
-- after a launch, a swing or a parachute drop the next fall does not hurt
local soft = {}
local function cushion(name, seconds) soft[name] = core.get_us_time() / 1e6 + (seconds or 20) end
core.register_on_player_hpchange(function(player, change, reason)
	if change < 0 and reason.type == "fall" then
		local until_t = soft[player:get_player_name()]
		if until_t and core.get_us_time() / 1e6 < until_t then return 0 end
	end
	return change
end, true)

---------------------------------------------------------------- dragon
-- wings beat, and break or place makes it breathe fire (it burns nothing)
function F.dragon(self, dt, player, c)
	self.beat = (self.beat or 0) + dt * (math.abs(self.speed or 0) > 1 and 2 or 0.8)
	local up = player and self.beat % 1 < 0.5
	if up ~= self.up then
		self.up = up
		self.object:set_properties({mesh = up and "af_dragon_up.obj" or "af_dragon.obj"})
	end
	self.fire = math.max(0, (self.fire or 0) - dt)
	if player and (c.dig or c.place) and self.fire == 0 then
		self.fire = 0.25
		local dir = player:get_look_dir()
		local mouth = vector.add(vector.offset(self.object:get_pos(), 0, 2.2, 0), vector.multiply(core.yaw_to_dir(self.object:get_yaw()), 3.2))
		for _, col in ipairs({"#ff3b1f", "#ff8c1f", "#ffd23f"}) do
			core.add_particlespawner({amount = 25, time = 0.25, minpos = mouth, maxpos = mouth,
				minvel = vector.subtract(vector.multiply(dir, 16), 2), maxvel = vector.add(vector.multiply(dir, 24), 2),
				minexptime = 0.4, maxexptime = 0.9, minsize = 3, maxsize = 7, glow = 14, texture = "[fill:4x4:" .. col})
		end
	end
end

---------------------------------------------------------------- jump pad
core.register_node("afcraft:jump_pad", {description = "Jump Pad\nStep on it and fly!", af_cat = "build",
	tiles = {"af_jump_pad.png", "af_concrete_black.png", "af_concrete_black.png"},
	light_source = 10, groups = {stone = 2, fall_damage_add_percent = -100}})
core.register_craft({output = "afcraft:jump_pad 2", recipe = {{"afcraft:coal", "afcraft:coal"}, {"afcraft:iron_ingot", "afcraft:iron_ingot"}}})
local launched = {}
core.register_globalstep(function()
	local now = core.get_us_time() / 1e6
	for _, player in ipairs(core.get_connected_players()) do
		local name = player:get_player_name()
		local p = player:get_pos()
		if (launched[name] or 0) < now and not player:get_attach()
				and core.get_node(vector.round(vector.offset(p, 0, -0.3, 0))).name == "afcraft:jump_pad" then
			launched[name] = now + 1
			cushion(name)
			player:add_velocity({x = 0, y = 26, z = 0})
			spark(p, "#3ee6a0", 40, 4, 0.8, 3)
		end
	end
end)

---------------------------------------------------------------- grappling hook
local REACH = 60
function F.grapple(player, target)
	local from = vector.offset(player:get_pos(), 0, 1.4, 0)
	local gap = vector.subtract(target, from)
	local far = vector.length(gap)
	if far < 2 or far > REACH + 2 then return false end
	local dir = vector.normalize(gap)
	local speed = math.min(34, 10 + far * 0.7)
	local push = vector.multiply(dir, speed)
	push.y = push.y + 6 -- a swing carries you up and over the edge
	player:add_velocity(vector.subtract(push, player:get_velocity()))
	cushion(player:get_player_name())
	for i = 1, math.floor(far), 2 do
		core.add_particle({pos = vector.add(from, vector.multiply(dir, i)), expirationtime = 0.5, size = 1.5, glow = 8,
			texture = "[fill:4x4:#d8dce6"})
	end
	return true
end
local function hook(stack, user)
	if not (user and user:is_player()) or user:get_attach() then return stack end
	local eye = vector.offset(user:get_pos(), 0, 1.5, 0)
	for hit in core.raycast(eye, vector.add(eye, vector.multiply(user:get_look_dir(), REACH)), false, false) do
		if hit.type == "node" then F.grapple(user, hit.above) break end
	end
	return stack
end
core.register_tool("afcraft:grapple", {description = "Grappling Hook\nAim at a wall or ledge and use it.", af_cat = "item",
	inventory_image = "af_grapple.png", range = 4, on_use = hook, on_place = hook, on_secondary_use = hook})
core.register_craft({output = "afcraft:grapple", recipe = {{"afcraft:iron_ingot"}, {"afcraft:stick"}, {"afcraft:stick"}}})

---------------------------------------------------------------- parachute
local open = {} -- player name -> {gravity before, canopy}
local function close(player)
	local name = player:get_player_name()
	local o = open[name]
	if not o then return end
	player:set_physics_override({gravity = o.gravity})
	if o.hud then player:hud_remove(o.hud) end
	open[name] = nil
end
function F.parachute(player)
	local name = player:get_player_name()
	if open[name] then close(player) return end
	if player:get_attach() then return end
	open[name] = {gravity = player:get_physics_override().gravity, t = 0,
		hud = player:hud_add({type = "text", position = {x = 0.5, y = 0.2}, offset = {x = 0, y = 0},
			text = "Parachute open", number = 0xFFC348, style = 1, size = {x = 2, y = 2}})}
	player:set_physics_override({gravity = 0.04})
	local v = player:get_velocity()
	-- stop a climb or a hard dive at once, then drift down
	if v.y < -3 or v.y > 0 then player:add_velocity({x = 0, y = -3 - v.y, z = 0}) end
	cushion(name, 120)
end
local function chute(stack, user) if user and user:is_player() then F.parachute(user) end return stack end
core.register_tool("afcraft:parachute", {description = "Parachute\nJump off something tall, then use it.", af_cat = "item",
	inventory_image = "af_parachute.png", range = 0, on_use = chute, on_place = chute, on_secondary_use = chute})
core.register_craft({output = "afcraft:parachute", recipe = {{"afcraft:stick", "afcraft:stick", "afcraft:stick"}, {"afcraft:dye_red", "", "afcraft:dye_red"}, {"", "afcraft:iron_ingot", ""}}})
core.register_globalstep(function(dt)
	for name, o in pairs(open) do
		local player = core.get_player_by_name(name)
		if not player then open[name] = nil else
			o.t = o.t + dt
			local v = player:get_velocity()
			-- the speed we read is a little old, so correct it only now and then or the pushes stack up
			if v.y < -4 and o.t - (o.fixed or 0) > 0.5 then o.fixed = o.t; player:add_velocity({x = 0, y = -3 - v.y, z = 0}) end
			local below = core.registered_nodes[core.get_node(vector.round(vector.offset(player:get_pos(), 0, -0.6, 0))).name]
			if o.t > 0.6 and below and (below.walkable or below.liquidtype ~= "none") then close(player) end
		end
	end
end)
core.register_on_leaveplayer(function(player) close(player); soft[player:get_player_name()] = nil end)
core.register_on_dieplayer(function(player) close(player) end)

---------------------------------------------------------------- fireworks
core.register_entity("afcraft:firework", {
	initial_properties = {visual = "sprite", textures = {"[fill:4x4:#ffd23f"}, visual_size = {x = 0.4, y = 0.4},
		physical = false, static_save = false, glow = 14, pointable = false},
	on_step = function(self, dt)
		self.age = (self.age or 0) + dt
		self.fuse = self.fuse or (1.0 + math.random() * 0.8)
		local pos = self.object:get_pos()
		core.add_particle({pos = pos, expirationtime = 0.5, size = 2, glow = 14, texture = "[fill:4x4:#ff8c42"})
		if self.age > self.fuse then burst(pos) self.object:remove() end
	end})
function F.launch(pos)
	local o = core.add_entity(pos, "afcraft:firework")
	if o then o:set_velocity({x = math.random() * 4 - 2, y = 18, z = math.random() * 4 - 2}) end
	return o
end
core.register_craftitem("afcraft:firework", {description = "Firework\nUse it on the ground to set off a show.", af_cat = "item",
	inventory_image = "af_firework.png", stack_max = 99,
	on_place = function(stack, placer, pointed)
		if pointed.type ~= "node" then return stack end
		for i = 0, 2 do core.after(i * 0.35, F.launch, vector.new(pointed.above)) end
		if not core.is_creative_enabled(placer:get_player_name()) then stack:take_item() end
		return stack
	end})
core.register_craft({type = "shapeless", output = "afcraft:firework 4", recipe = {"afcraft:coal", "afcraft:stick", "afcraft:dye_yellow"}})
