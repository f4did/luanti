-- Showpiece places, modelled on the reference pictures: a pool villa, a fairytale castle,
-- a snow village, a neon city, a crystal cavern, glowing falls and a lift tower.
local S = afcraft.sounds
local P = afcraft.presets
local make, canvas, block = P.make, P.canvas, P.block

local function plant(name, desc, tex, light, box)
	core.register_node("afcraft:" .. name, {description = desc, af_cat = "nature", drawtype = "plantlike", tiles = {tex},
		inventory_image = tex, paramtype = "light", sunlight_propagates = true, walkable = false, buildable_to = false,
		light_source = light, groups = {leaves = 3}, sounds = S.leaves, selection_box = {type = "fixed", fixed = box}})
end
plant("glow_vine", "Glowing Vine", "af_glow_vine.png", 9, {-0.4, -0.5, -0.4, 0.4, 0.5, 0.4})
plant("cluster_purple", "Purple Crystal Cluster", "af_cluster_purple.png", 10, {-0.35, -0.5, -0.35, 0.35, 0.3, 0.35})
plant("cluster_blue", "Blue Crystal Cluster", "af_cluster_blue.png", 10, {-0.35, -0.5, -0.35, 0.35, 0.3, 0.35})

local function who(x, y, z, role) return {x, y, z, "afcraft:villager_" .. role, "stay"} end
local function add(id, label, visitors, fn)
	make[id] = function()
		local c = fn()
		c.entities = c.entities or {}
		if visitors > 0 then afcraft.life.fill(c, visitors) end
		return c
	end
	table.insert(P.list, {id, label})
end
local function lamp_post(c, x, z) c:box(x, 1, z, x, 3, z, "pole"); c:set(x, 4, z, "lamp") end
local function pine(c, x, z, h)
	c:box(x, 1, z, x, h, z, "pine_log")
	for y = 3, h, 2 do
		local r = y < h - 1 and 2 or 1
		c:box(x - r, y, z - r, x + r, y, z + r, "pine_leaves"); c:set(x, y, z, "pine_log")
		if y + 1 <= h then c:box(x - 1, y + 1, z - 1, x + 1, y + 1, z + 1, "pine_leaves"); c:set(x, y + 1, z, "pine_log") end
	end
	c:set(x, h + 1, z, "pine_leaves"); c:set(x, h + 2, z, "season_snow")
end

add("pool_villa", "Infinity Pool Villa", 3, function()
	local c = canvas(31, 14, 25)
	c:box(0, 0, 0, 30, 0, 24, "grass_block")
	c:box(2, 0, 8, 28, 0, 22, "concrete_white")
	-- ground floor: glass lounge with a sunken sofa pit
	c:box(3, 5, 12, 22, 5, 22, "concrete_white")
	c:box(3, 1, 22, 22, 4, 22, "concrete_white"); c:box(3, 1, 13, 3, 4, 22, "concrete_white")
	c:box(22, 1, 13, 22, 4, 22, "glass_cyan"); c:box(4, 4, 13, 21, 4, 13, "glass_cyan")
	c:box(6, 0, 15, 12, 0, 20, "carpet_grey")
	c:box(6, 1, 20, 12, 1, 20, "sofa_blue", 0); c:box(6, 1, 16, 6, 1, 19, "sofa_blue", 3); c:box(9, 1, 17, 10, 1, 18, "table")
	c:box(15, 1, 21, 19, 1, 21, "counter"); c:set(20, 1, 21, "fridge"); c:set(14, 1, 21, "fireplace_on")
	c:set(17, 1, 17, "table"); c:set(16, 1, 17, "chair_birch", 3); c:set(18, 1, 17, "chair_birch", 1)
	for _, x in ipairs({7, 13, 18}) do c:set(x, 4, 18, "lamp") end
	-- upper floor, stepped out over the pool
	c:box(8, 9, 9, 28, 9, 20, "concrete_white")
	c:box(8, 6, 20, 28, 8, 20, "concrete_white"); c:box(8, 6, 9, 8, 8, 20, "concrete_white"); c:box(28, 6, 9, 28, 8, 20, "concrete_white")
	c:box(9, 7, 9, 27, 8, 9, "glass_cyan")
	c:box(8, 5, 9, 28, 5, 20, "parquet_oak")
	c:box(11, 6, 19, 16, 8, 19, "pine_planks")
	c:bed(12, 6, 17, "blue"); c:set(19, 6, 18, "computer_on"); c:set(19, 6, 17, "chair_birch"); c:set(25, 6, 18, "tv_on"); c:set(25, 6, 15, "sofa_red", 2)
	for _, x in ipairs({12, 20, 26}) do c:set(x, 9, 14, "lamp") end
	-- the pool with glass walls
	c:walls(16, 1, 2, 27, 2, 9, "glass_blue"); c:box(16, 0, 2, 27, 0, 9, "concrete_cyan"); c:box(17, 1, 3, 26, 2, 8, "water_source")
	for _, x in ipairs({5, 8, 11}) do c:set(x, 1, 9, "bench", 0) end
	for x = 2, 12, 3 do c:set(x, 0, 2, "polished_marble"); c:set(x, 0, 3, "polished_marble") end
	lamp_post(c, 1, 8); lamp_post(c, 29, 23)
	c.lift = {x = 23, z = 19, floors = 2, sh = 5}
	c.entities = {{6, 1, 4, "afcraft:sports_car"}, who(16, 1, 20, "chef")}
	c:sign(14, 1, 1, "Pool Villa")
	return c
end)

add("fairy_castle", "Fairytale Castle", 8, function()
	local c = canvas(37, 36, 33)
	c:box(0, 0, 0, 36, 0, 32, "grass_block"); c:box(16, 0, 0, 20, 0, 7, "footpath")
	-- outer wall with battlements
	c:walls(2, 1, 6, 34, 6, 30, "stone_brick")
	for x = 2, 34, 2 do c:set(x, 7, 6, "stone_brick"); c:set(x, 7, 30, "stone_brick") end
	for z = 8, 28, 2 do c:set(2, 7, z, "stone_brick"); c:set(34, 7, z, "stone_brick") end
	c:box(16, 1, 6, 20, 4, 6, "air"); c:box(17, 5, 6, 19, 5, 6, "air")
	local function tower(x, z, r, h)
		c:walls(x - r, 1, z - r, x + r, h, z + r, "stone_brick")
		for _, y in ipairs({h - 4, h - 1}) do
			c:set(x, y, z - r, "glass_purple"); c:set(x, y, z + r, "glass_purple"); c:set(x - r, y, z, "glass_purple"); c:set(x + r, y, z, "glass_purple")
		end
		c:walls(x - r - 1, h + 1, z - r - 1, x + r + 1, h + 1, z + r + 1, "polished_limestone")
		-- tall pointed roof
		for i = 0, r + 1 do
			local k = r + 1 - i
			c:box(x - k, h + 2 + i * 2, z - k, x + k, h + 3 + i * 2, z + k, "roof_purple")
		end
		c:set(x, h + 4 + (r + 1) * 2, z, "lamp")
	end
	for _, p in ipairs({{3, 7}, {33, 7}, {3, 29}, {33, 29}}) do tower(p[1], p[2], 2, 11) end
	tower(13, 7, 2, 9); tower(23, 7, 2, 9)
	-- the keep
	c:walls(10, 1, 15, 26, 13, 28, "polished_limestone")
	c:box(11, 7, 16, 25, 7, 27, "oak_planks"); c:box(11, 0, 16, 25, 0, 27, "checker_red")
	for x = 12, 24, 3 do c:box(x, 3, 15, x, 5, 15, "glass_purple"); c:box(x, 9, 15, x, 11, 15, "glass_purple") end
	c:box(17, 1, 15, 19, 4, 15, "air")
	for i = 0, 6 do c:box(10 + i, 14 + i, 15, 26 - i, 14 + i, 28, "roof_purple") end
	for i = 1, 5 do c:box(10 + i + 1, 14 + i - 1, 16, 26 - i - 1, 14 + i - 1, 27, "air") end
	tower(10, 28, 2, 18); tower(26, 28, 2, 18); tower(18, 28, 2, 23)
	-- throne hall
	c:box(17, 1, 18, 19, 1, 25, "carpet_red")
	c:set(18, 1, 26, "concrete_yellow"); c:set(18, 2, 27, "concrete_yellow"); c:set(18, 3, 27, "concrete_yellow")
	for _, x in ipairs({13, 23}) do for z = 19, 25, 3 do c:box(x, 1, z, x, 5, z, "polished_marble"); c:set(x, 6, z, "lantern") end end
	c.lift = {x = 24, z = 17, floors = 2, sh = 7}
	c.entities = {who(17, 1, 4, "police"), who(19, 1, 4, "police")}
	c:sign(15, 2, 5, "Castle")
	return c
end)

add("snow_village", "Alpine Snow Village", 7, function()
	local c = canvas(41, 18, 35)
	c:box(0, 0, 0, 40, 0, 34, "snow")
	c:box(0, 0, 3, 40, 0, 7, "water_source"); c:box(0, 0, 3, 40, 0, 7, "season_ice")
	c:box(19, 1, 2, 21, 1, 8, "stone_brick")
	c:box(19, 0, 9, 21, 0, 34, "footpath")
	local function chalet(ox, oz, wall)
		c:walls(ox, 1, oz, ox + 8, 4, oz + 7, wall)
		for _, x in ipairs({ox, ox + 8}) do for _, z in ipairs({oz, oz + 7}) do c:box(x, 1, z, x, 4, z, "pine_log") end end
		c:box(ox + 1, 0, oz + 1, ox + 7, 0, oz + 6, "pine_planks")
		c:door(ox + 4, 1, oz, "pine")
		for _, x in ipairs({ox + 1, ox + 6}) do c:box(x, 2, oz, x + 1, 3, oz, "glass_yellow") end
		for i = 0, 4 do
			c:box(ox - 1 + i, 5 + i, oz - 1, ox - 1 + i, 5 + i, oz + 8, "roof_red")
			c:box(ox + 9 - i, 5 + i, oz - 1, ox + 9 - i, 5 + i, oz + 8, "roof_red")
			c:set(ox - 1 + i, 6 + i, oz - 1, "season_snow"); c:set(ox + 9 - i, 6 + i, oz - 1, "season_snow")
			if i < 4 then c:box(ox + i, 5 + i, oz, ox + 8 - i, 5 + i, oz, wall); c:box(ox + i, 5 + i, oz + 7, ox + 8 - i, 5 + i, oz + 7, wall) end
		end
		c:box(ox + 4, 9, oz - 1, ox + 4, 9, oz + 8, "roof_red")
		c:set(ox + 2, 1, oz + 6, "fireplace_on"); c:bed(ox + 6, 1, oz + 6, "blue"); c:set(ox + 2, 1, oz + 3, "table"); c:set(ox + 3, 1, oz + 3, "chair_pine", 1)
		c:set(ox + 4, 4, oz + 4, "lantern")
	end
	chalet(6, 11, "polished_limestone"); chalet(26, 11, "brick"); chalet(6, 24, "pine_planks"); chalet(26, 24, "polished_limestone")
	for _, p in ipairs({{2, 12}, {2, 22}, {2, 31}, {38, 12}, {38, 21}, {38, 31}, {23, 31}, {17, 31}}) do pine(c, p[1], p[2], 8) end
	for _, z in ipairs({10, 19, 28}) do lamp_post(c, 17, z); lamp_post(c, 23, z) end
	c.entities = {who(18, 1, 20, "man"), who(22, 1, 15, "woman")}
	return c
end)

add("neon_city", "Neon Skyline", 12, function()
	local c = canvas(43, 46, 39)
	c:box(0, 0, 0, 42, 0, 38, "footpath")
	c:box(19, 0, 0, 23, 0, 38, "road"); c:box(0, 0, 17, 42, 0, 21, "road")
	for z = 1, 37, 3 do if z < 17 or z > 21 then c:set(21, 0, z, "road_line") end end
	local function skyscraper(ox, oz, w, floors, wall, neon)
		local top = floors * 4
		c:walls(ox, 1, oz, ox + w - 1, top, oz + w - 1, wall)
		for f = 0, floors - 1 do
			local y = f * 4
			c:box(ox + 1, y + 2, oz, ox + w - 2, y + 3, oz, "glass_blue"); c:box(ox + 1, y + 2, oz + w - 1, ox + w - 2, y + 3, oz + w - 1, "glass_blue")
			c:box(ox, y + 2, oz + 1, ox, y + 3, oz + w - 2, "glass_cyan"); c:box(ox + w - 1, y + 2, oz + 1, ox + w - 1, y + 3, oz + w - 2, "glass_cyan")
			if f > 0 then c:box(ox + 1, y, oz + 1, ox + w - 2, y, oz + w - 2, "polished_slate") end
			c:set(ox + 2, y + 4, oz + 2, "lamp")
		end
		c:box(ox, top, oz, ox + w - 1, top, oz + w - 1, "concrete_black")
		for _, x in ipairs({ox, ox + w - 1}) do c:box(x, 1, oz, x, top, oz, neon) end
		c:walls(ox, top + 1, oz, ox + w - 1, top + 1, oz + w - 1, neon)
		c:box(ox + 2, 1, oz, ox + 4, 3, oz, "air")
		c:box(ox + math.floor(w / 2), top + 1, oz + math.floor(w / 2), ox + math.floor(w / 2), top + 4, oz + math.floor(w / 2), "pole")
		c:set(ox + math.floor(w / 2), top + 5, oz + math.floor(w / 2), "neon_red")
		c.lifts[#c.lifts + 1] = {x = ox + w - 3, z = oz + w - 3, floors = floors, sh = 4}
	end
	c.lifts = {}
	skyscraper(3, 3, 11, 10, "concrete_white", "neon_cyan")
	skyscraper(28, 3, 11, 7, "brick", "neon_yellow")
	skyscraper(3, 25, 11, 6, "concrete_purple", "neon_purple")
	skyscraper(28, 25, 11, 9, "polished_slate", "neon_green")
	-- a giant billboard
	for x = 30, 36 do for y = 14, 23 do c:set(x, y, 2, (x == 30 or x == 36 or y == 14 or y == 23) and "neon_yellow" or ((x + y) % 3 == 0 and "neon_blue" or "neon_red")) end end
	for _, p in ipairs({{17, 15}, {25, 15}, {17, 23}, {25, 23}}) do lamp_post(c, p[1], p[2]) end
	c.entities = {{22, 1, 6, "afcraft:taxi"}, {20, 1, 30, "afcraft:sports_car"}, {8, 1, 19, "afcraft:bus"}}
	return c
end)

add("crystal_cavern", "Crystal Cavern", 3, function()
	local c = canvas(33, 17, 33)
	local r = 16
	local h = {}
	-- a stone dome with glowing things growing inside
	for x = 0, 32 do
		for z = 0, 32 do
			local d = math.sqrt((x - r) ^ 2 + (z - r) ^ 2)
			if d <= r then
				local top = math.floor(3 + 12 * math.sqrt(math.max(0, 1 - (d / r) ^ 2)))
				c:box(x, math.max(1, top), z, x, top + 1, z, (x * 5 + z * 3) % 7 < 3 and "concrete_purple" or "nightstone")
				if d > r - 1.6 then c:box(x, 1, z, x, top, z, "nightstone") end
				c:set(x, 0, z, (x * 7 + z * 11) % 13 < 4 and "sand" or "polished_basalt")
				h[x * 100 + z] = top
				if d < r - 2 and (x * 13 + z * 7) % 17 == 0 then c:set(x, 1, z, (x + z) % 3 == 0 and "cluster_blue" or "cluster_purple") end
				if d < r - 2 and (x * 3 + z * 19) % 29 == 0 then c:set(x, top - 1, z, "glow_vine"); c:set(x, top - 2, z, "glow_vine") end
			end
		end
	end
	for _, p in ipairs({{8, 9, 7}, {24, 11, 8}, {9, 23, 9}, {23, 23, 6}}) do
		local x, z, tall = p[1], p[2], p[3]
		for y = 1, tall do
			c:set(x, y, z, "crystal_block")
			if y > 2 and y % 2 == 1 then c:set(x + 1, y, z, "glass_cyan"); c:set(x - 1, y + 1, z, "glass_cyan"); c:set(x, y, z + 1, "glass_blue") end
		end
	end
	c:box(14, 1, 0, 18, 4, 4, "air"); c:box(15, 0, 0, 17, 0, 24, "sand"); c:box(15, 1, 2, 17, 3, 20, "air")
	c:box(12, 0, 24, 20, 0, 27, "water_source")
	c.entities = {{13, 1, 14, "afcraft:pet_rabbit"}, {19, 1, 18, "afcraft:pet_parrot"}, {16, 1, 22, "afcraft:pet_cat"}}
	return c
end)

add("glow_falls", "Glowing Falls", 2, function()
	local c = canvas(29, 20, 25)
	c:box(0, 0, 0, 28, 0, 24, "grass_block")
	-- terraces climbing to a cliff at the back
	for i = 0, 6 do c:box(0, 1, 12 + i * 2, 28, 1 + i * 2, 13 + i * 2, i % 2 == 0 and "stone" or "cobblestone") end
	-- the channel and the falling water
	for i = 0, 6 do c:box(12, 1 + i * 2, 12 + i * 2, 16, 1 + i * 2, 13 + i * 2, "water_source") end
	c:box(10, 0, 3, 18, 0, 11, "water_source"); c:walls(9, 0, 2, 19, 0, 12, "sand")
	for x = 0, 28 do
		if x < 11 or x > 17 then
			for i = 1, 6, 2 do
				if (x * 3 + i) % 4 == 0 then c:box(x, 2 * i - 1, 11 + i * 2, x, 2 * i, 11 + i * 2, "glow_vine") end
				if (x + i) % 3 == 0 then c:set(x, 2 + i * 2, 12 + i * 2, "tall_grass") end
			end
		end
	end
	for _, p in ipairs({{4, 4}, {24, 5}, {6, 9}, {22, 10}}) do
		c:box(p[1], 1, p[2], p[1], 5, p[2], "oak_log"); c:box(p[1] - 2, 5, p[2] - 2, p[1] + 2, 6, p[2] + 2, "oak_leaves"); c:box(p[1] - 1, 7, p[2] - 1, p[1] + 1, 7, p[2] + 1, "oak_leaves")
		c:set(p[1] - 2, 4, p[2], "lantern")
	end
	for x = 1, 27, 2 do if x < 9 or x > 19 then c:set(x, 1, 1 + x % 5, x % 4 == 1 and "red_flower" or "yellow_flower") end end
	c.entities = {{5, 1, 7, "afcraft:pet_dog"}}
	return c
end)

add("lift_tower", "Lift Tower (add beside any building)", 0, function()
	local c = canvas(7, 26, 8)
	for _, p in ipairs({{1, 2}, {5, 2}, {1, 6}, {5, 6}}) do c:box(p[1], 1, p[2], p[1], 25, p[2], "polished_slate") end
	for f = 0, 6 do
		local y = f * 4
		if f > 0 then c:box(1, y, 2, 5, y, 6, "polished_marble"); c:walls(1, y + 1, 2, 5, y + 1, 6, "fence_birch"); c:box(2, y + 1, 2, 4, y + 1, 2, "air") end
		c:set(3, y, 4, "lift"); c:box(3, y + 1, 4, 3, y + 2, 4, "air")
	end
	c:sign(4, 2, 1, "Lift")
	return c
end)

-- the city has a lift in every tower
local city = make.neon_city
make.neon_city = function()
	local c = city()
	for _, l in ipairs(c.lifts) do c.lift = l; afcraft.lift.fit(c) end
	c.lift = nil
	return c
end
