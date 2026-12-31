-- Sky Islands: floating land far above the world, reached through a Sky Gate.
local S = afcraft.sounds
local K = {}
afcraft.skylands = K
local HEIGHT, LOW, HIGH, EDGE = 1200, 1150, 1240, 0.42
K.HEIGHT = HEIGHT

local noises
local function noise()
	if not noises then
		noises = {
			land = core.get_value_noise({offset = 0, scale = 1, spread = {x = 80, y = 80, z = 80}, seed = 7701, octaves = 3, persist = 0.5}),
			hill = core.get_value_noise({offset = 0, scale = 1, spread = {x = 34, y = 34, z = 34}, seed = 7702, octaves = 2, persist = 0.5})}
	end
	return noises
end

-- the shape comes only from the world seed, so it is the same every time
function K.column(x, z)
	local n = noise().land:get_2d({x = x, y = z})
	if n <= EDGE then return end
	local rim = math.min(1, (n - EDGE) * 4)
	local top = HEIGHT + math.floor((noise().hill:get_2d({x = x, y = z}) + 1) * 3 * rim)
	return top, math.floor((n - EDGE) * 34) + 1, n
end

local function mix(x, z) return (x * 73856093 + z * 19349663) % 1000 end

core.register_node("afcraft:sky_leaves", {description = "Blossom Leaves", af_cat = "nature", tiles = {"af_sky_leaves.png"},
	drawtype = "allfaces_optional", paramtype = "light", light_source = 3, groups = {leaves = 3}, sounds = S.leaves})

core.register_on_generated(function(minp, maxp)
	if maxp.y < LOW or minp.y > HIGH then return end
	local vm, emin, emax = core.get_mapgen_object("voxelmanip")
	local area = VoxelArea(emin, emax)
	local data = vm:get_data()
	local function id(n) return core.get_content_id("afcraft:" .. n) end
	local grass, dirt, stone, air = id("grass_block"), id("dirt"), id("stone"), core.CONTENT_AIR
	local crystal, log, leaf, vine, cluster = id("crystal_ore"), id("birch_log"), id("sky_leaves"), id("glow_vine"), id("cluster_blue")
	local flower = {id("red_flower"), id("yellow_flower"), id("tall_grass")}
	local function put(x, y, z, c, only_air)
		if not area:contains(x, y, z) then return end
		local i = area:index(x, y, z)
		if not only_air or data[i] == air then data[i] = c end
	end
	for z = minp.z, maxp.z do
		for x = minp.x, maxp.x do
			local top, depth, n = K.column(x, z)
			if top then
				local m = mix(x, z)
				for y = math.max(minp.y, top - depth), math.min(maxp.y, top) do
					local c = y == top and grass or (y > top - 4 and dirt or stone)
					if c == stone and (x * 31 + y * 17 + z * 13) % 83 == 0 then c = crystal end
					put(x, y, z, c)
				end
				if top >= minp.y and top <= maxp.y then
					if n > EDGE + 0.2 and m % 97 == 5 then
						for y = 1, 4 do put(x, top + y, z, log) end
						for dx = -2, 2 do for dz = -2, 2 do for dy = 3, 6 do
							if dx * dx + dz * dz + (dy - 4.4) ^ 2 * 2 <= 6.5 then put(x + dx, top + dy, z + dz, leaf, true) end
						end end end
					elseif m % 11 == 3 then
						put(x, top + 1, z, flower[m % 3 + 1], true)
					end
				end
				-- glowing things hang under the island
				local under = top - depth - 1
				if depth > 2 and m % 29 == 7 then put(x, under, z, vine, true); put(x, under - 1, z, vine, true) end
				if m % 211 == 9 then put(x, top + 1, z, cluster, true) end
			end
		end
	end
	vm:set_data(data)
	vm:calc_lighting()
	vm:write_to_map()
end)

-- nearest column with plenty of land under it
function K.find_island(x, z)
	for r = 0, 900, 12 do
		local steps = math.max(1, math.floor(r / 2))
		for i = 0, steps - 1 do
			local a = i / steps * math.pi * 2
			local px, pz = math.floor(x + math.cos(a) * r), math.floor(z + math.sin(a) * r)
			local top, _, n = K.column(px, pz)
			if top and n > EDGE + 0.14 then return px, pz, top end
		end
	end
end

local function stop(player)
	player:add_velocity(vector.multiply(player:get_velocity(), -1))
end

local busy = {}
function K.go_up(player, gate)
	local name = player:get_player_name()
	if busy[name] then return end
	local x, z, top = K.find_island(gate.x, gate.z)
	if not x then core.chat_send_player(name, "[Sky] No island could be found from here.") return end
	busy[name] = true
	player:get_meta():set_string("afcraft:sky_home", core.pos_to_string(vector.offset(gate, 0, 0, -1)))
	core.chat_send_player(name, "[Sky] Opening the way up...")
	core.emerge_area({x = x - 8, y = top - 8, z = z - 8}, {x = x + 8, y = top + 12, z = z + 8}, function(_, _, left)
		if left > 0 then return end
		core.after(0.2, function()
			busy[name] = nil
			if not player:is_valid() then return end
			-- a small stone landing with the gate home, unless one is there already
			local base = {x = x, y = top, z = z}
			local found = core.find_nodes_in_area(vector.offset(base, -3, -2, -3), vector.offset(base, 3, 10, 3), {"afcraft:sky_gate"})
			local land
			if found[1] then
				land = vector.offset(found[1], 0, 0, -1)
			else
				for dx = -2, 2 do for dz = -2, 2 do
					core.set_node({x = x + dx, y = top, z = z + dz}, {name = "afcraft:polished_marble"})
					for dy = 1, 5 do core.remove_node({x = x + dx, y = top + dy, z = z + dz}) end
				end end
				core.set_node({x = x, y = top + 1, z = z + 2}, {name = "afcraft:sky_gate"})
				land = {x = x, y = top + 1, z = z}
			end
			local meta = player:get_meta()
			meta:set_string("afcraft:sky_land", core.pos_to_string(land))
			meta:set_int("afcraft:in_sky", 1)
			stop(player)
			player:set_pos(vector.offset(land, 0, 0.1, 0))
			core.sound_play("af_lift", {to_player = name, gain = 0.5, pitch = 0.6}, true)
			core.chat_send_player(name, "[Sky] Welcome to the Sky Islands. Tap the gate to go home.")
		end)
	end)
end

function K.go_home(player)
	local meta = player:get_meta()
	local home = core.string_to_pos(meta:get_string("afcraft:sky_home")) or core.setting_get_pos("static_spawnpoint")
	meta:set_int("afcraft:in_sky", 0)
	if not home then
		local y = core.get_spawn_level(0, 0) or 20
		home = {x = 0, y = y, z = 0}
	end
	stop(player)
	player:set_pos(vector.offset(home, 0, 0.1, 0))
end

core.register_node("afcraft:sky_gate", {description = "Sky Gate\nTap to visit the Sky Islands, tap again up there to come home.",
	af_cat = "deco", tiles = {"af_sky_gate.png"}, paramtype = "light", light_source = 12, groups = {stone = 2}, sounds = S.glass,
	on_rightclick = function(pos, _, player)
		if not (player and player:is_player()) then return end
		if pos.y >= LOW then K.go_home(player) else K.go_up(player, pos) end
	end})
core.override_item("afcraft:sky_gate", {af_cat = "build"})
core.register_craft({output = "afcraft:sky_gate", recipe = {{"afcraft:stone", "afcraft:crystal", "afcraft:stone"},
	{"afcraft:crystal", "afcraft:lamp", "afcraft:crystal"}, {"afcraft:stone", "afcraft:crystal", "afcraft:stone"}}})

-- anyone who steps off an island is carried back
local t = 0
core.register_globalstep(function(dt)
	t = t + dt
	if t < 0.3 then return end
	t = 0
	for _, player in ipairs(core.get_connected_players()) do
		local meta = player:get_meta()
		if meta:get_int("afcraft:in_sky") == 1 and player:get_pos().y < LOW - 20 then
			local land = core.string_to_pos(meta:get_string("afcraft:sky_land"))
			if not land or afcraft.lift.jetpack(player:get_player_name()) then
				meta:set_int("afcraft:in_sky", 0) -- flying down on purpose
			else
				stop(player)
				player:set_pos(vector.offset(land, 0, 0.1, 0))
				core.chat_send_player(player:get_player_name(), "[Sky] Caught you.")
			end
		end
	end
end)
core.register_on_dieplayer(function(player) player:get_meta():set_int("afcraft:in_sky", 0) end)

local P = afcraft.presets
function P.make.sky_gate()
	local c = P.canvas(7, 7, 3)
	c:box(0, 0, 0, 6, 0, 2, "polished_marble")
	for _, x in ipairs({1, 5}) do c:box(x, 1, 1, x, 4, 1, "polished_marble"); c:set(x, 5, 1, "lamp") end
	c:box(2, 4, 1, 4, 4, 1, "polished_marble"); c:box(3, 5, 1, 3, 5, 1, "crystal_block")
	c:set(3, 1, 1, "sky_gate")
	return c
end
table.insert(P.list, {"sky_gate", "Sky Gate"})
