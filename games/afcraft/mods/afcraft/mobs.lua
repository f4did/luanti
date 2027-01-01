-- Simple creatures. They are not saved to disk; the spawner repopulates around players.
local mobs = {}

-- swing legs and arms while moving
function afcraft.walk(state, obj, moving, rate)
	local want = moving and rate or 0
	if state.anim == want then return end
	state.anim = want
	obj:set_animation({x = 0, y = moving and 1 or 0}, moving and rate or 1, 0.1, true)
end

local function players_near(pos, r)
	for _, p in ipairs(core.get_connected_players()) do
		if vector.distance(p:get_pos(), pos) < r then return p end
	end
end

local function register(name, d)
	local full = "afcraft:" .. name
	mobs[full] = d
	core.register_entity(full, {
		initial_properties = {visual = "mesh", mesh = "af_" .. name .. ".glb", textures = {"af_mob_" .. name .. ".png", "af_mob_" .. name .. ".png", "af_mob_" .. name .. ".png",
				"af_mob_" .. name .. ".png", "af_mob_" .. name .. ".png", "af_mob_" .. name .. ".png"},
			visual_size = {x = 10, y = 10}, collisionbox = d.box, selectionbox = d.box, physical = true,
			collide_with_objects = true, stepheight = 1.1, hp_max = d.hp, static_save = false,
			makes_footstep_sound = true, backface_culling = false},
		on_rightclick = d.rightclick,
		on_activate = function(self, staticdata)
			local data, shop = (staticdata or ""):match("^stay:([^|]*)|?(.*)$")
			if data then
				-- someone placed on purpose: saved with the world and never wanders off
				self.placed, self.home, self.shop = true, core.string_to_pos(data), shop ~= "" and shop or nil
				if self.shop and self.shop:sub(1, 5) == "visit" then
					-- a visitor: shops, looks around and goes home at night
					self.visitor, self.shop = self.shop:sub(7) ~= "" and self.shop:sub(7) or "visit", nil
					if self.visitor == "student" then self.object:set_properties({visual_size = {x = 7.8, y = 7.8}}) end
				end
				self.object:set_properties({static_save = true})
			else
				self.home = d.tether and core.string_to_pos(staticdata or "") or nil
			end
			self.object:set_armor_groups({fleshy = 100})
			self.object:set_acceleration({x = 0, y = -9.8, z = 0})
			self.t, self.turn, self.cool, self.scared = 0, 0, 0, 0
			-- animals come as male and female
			if d.sexed then
				local male = math.random() < 0.5
				self.object:set_properties({mesh = "af_" .. name .. (male and "_m" or "") .. ".glb",
					infotext = (male and "Male " or "Female ") .. name})
			end
		end,
		get_staticdata = function(self)
			if not self.home then return "" end
			local at = core.pos_to_string(self.home)
			local extra = self.visitor and (self.visitor == "visit" and "visit" or ("visit:" .. self.visitor)) or self.shop or ""
			return self.placed and ("stay:" .. at .. "|" .. extra) or at
		end,
		on_step = function(self, dt)
			self.t = self.t + dt
			if self.t < 0.25 then return end
			local step = self.t
			self.t = 0
			local obj = self.object
			local pos = obj:get_pos()
			if not self.placed and not players_near(pos, 80) then obj:remove() return end
			if self.placed and d.npc and not players_near(pos, 48) then
				obj:set_velocity({x = 0, y = math.max(obj:get_velocity().y, -8), z = 0})
				self.t = -1.75 -- look again in two seconds
				return
			end
			self.turn, self.cool, self.scared = self.turn - step, self.cool - step, self.scared - step
			if self.placed and d.npc and afcraft.life and afcraft.life.step(self, pos, step) then return end
			local speed = d.speed
			local target = d.hostile and players_near(pos, 14)
			if target and core.is_creative_enabled(target:get_player_name()) then target = nil end
			if target then
				local to = vector.subtract(target:get_pos(), pos)
				self.yaw = core.dir_to_yaw(to)
				if vector.length(to) < 1.6 and self.cool <= 0 then
					self.cool = 1.5
					target:punch(obj, 1, {full_punch_interval = 1, damage_groups = {fleshy = d.damage}})
				end
			elseif self.scared > 0 then
				speed = speed * 2.5
			elseif self.turn <= 0 then
				self.turn = math.random(2, 6)
				self.yaw = math.random() * 6.283
				self.idle = math.random() < 0.4
			end
			if d.hostile and (core.get_node_light(pos) or 0) > 13 and math.random() < 0.1 then obj:remove() return end
			local v = obj:get_velocity()
			if self.idle and not target and self.scared <= 0 then speed = 0 end
			local chasing = false
			if d.think then
				local yaw, pace = d.think(self, pos)
				if not obj:get_pos() then return end
				if yaw then self.yaw, speed, chasing = yaw, pace, true end
			end
			-- villagers stay near home
			if self.home and not chasing and self.scared <= 0 and vector.distance(pos, self.home) > (self.placed and 2.5 or d.tether) then
				self.yaw = core.dir_to_yaw(vector.subtract(self.home, pos))
				speed = d.speed
			end
			local dir = core.yaw_to_dir(self.yaw or 0)
			obj:set_yaw(self.yaw or 0)
			local vy = v.y
			local node = core.registered_nodes[core.get_node(pos).name]
			if node and node.liquidtype ~= "none" then vy = 1.5 end
			obj:set_velocity({x = dir.x * speed, y = math.max(vy, -8), z = dir.z * speed})
			afcraft.walk(self, obj, speed > 0.1, math.max(0.8, speed))
		end,
		on_punch = function(self, puncher)
			self.scared = 4
			local p = puncher and puncher:get_pos()
			if p then self.yaw = core.dir_to_yaw(vector.subtract(self.object:get_pos(), p)) end
			core.sound_play("af_" .. d.voice, {object = self.object, gain = 0.7}, true)
			if d.punched then d.punched(self, puncher) end
			-- sneak and punch sends away someone you placed
			if self.placed and d.npc and puncher and puncher:is_player() and puncher:get_player_control().sneak
					and not core.is_protected(vector.round(self.object:get_pos()), puncher:get_player_name()) then
				self.object:remove()
				return true
			end
			if d.npc then return true end -- villagers cannot be hurt
		end,
		on_death = function(self)
			for _, item in ipairs(d.drops) do
				if math.random() < item[2] then core.add_item(self.object:get_pos(), item[1]) end
			end
		end,
	})
end

afcraft.register_mob = register
afcraft.mob_defs = mobs

register("woolly", {sexed = true, hp = 8, speed = 0.9, voice = "woolly", box = {-0.4, 0, -0.4, 0.4, 0.95, 0.4},
	drops = {{"afcraft:fabric_white", 1}, {"afcraft:raw_meat 2", 1}}})
register("clucker", {sexed = true, hp = 4, speed = 1.1, voice = "clucker", box = {-0.25, 0, -0.25, 0.25, 0.65, 0.25},
	drops = {{"afcraft:raw_meat", 1}, {"afcraft:egg", 0.7}}})
register("gloom", {hp = 14, speed = 1.7, voice = "gloom", hostile = true, damage = 2, box = {-0.3, 0, -0.3, 0.3, 1.5, 0.3},
	drops = {{"afcraft:coal", 0.6}, {"afcraft:crystal", 0.08}}})

local function count(pos)
	local passive, hostile = 0, 0
	for _, o in ipairs(core.get_objects_inside_radius(pos, 48)) do
		local e = o:get_luaentity()
		local d = e and mobs[e.name]
		if d and not d.npc then if d.hostile then hostile = hostile + 1 else passive = passive + 1 end end
	end
	return passive, hostile
end

local timer = 0
core.register_globalstep(function(dt)
	timer = timer + dt
	if timer < 6 then return end
	timer = 0
	if core.settings:get_bool("afcraft_animals") == false then return end
	for _, player in ipairs(core.get_connected_players()) do
		local pp = player:get_pos()
		local angle, dist = math.random() * 6.283, math.random(18, 40)
		local x, z = math.floor(pp.x + math.cos(angle) * dist), math.floor(pp.z + math.sin(angle) * dist)
		local y0 = math.floor(pp.y)
		local passive, hostile = count(pp)
		for y = y0 + 12, y0 - 12, -1 do
			local below = core.get_node({x = x, y = y - 1, z = z}).name
			if core.get_node({x = x, y = y, z = z}).name == "air" and core.get_node({x = x, y = y + 1, z = z}).name == "air"
					and core.registered_nodes[below] and core.registered_nodes[below].walkable then
				local pos = {x = x, y = y, z = z}
				local light = core.get_node_light(pos) or 0
				if (below == "afcraft:grass_block" or below == "afcraft:snowy_grass") and light >= 10 and passive < 5 then
					core.add_entity(pos, math.random() < 0.55 and "afcraft:woolly" or "afcraft:clucker")
				elseif light <= 5 and hostile < 3 and core.settings:get_bool("enable_damage")
						and not core.is_creative_enabled(player:get_player_name())
						and core.settings:get_bool("only_peaceful_mobs") ~= true then
					core.add_entity(pos, "afcraft:gloom")
				end
				break
			end
		end
	end
end)
