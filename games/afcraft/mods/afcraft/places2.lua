-- Sixteen more ready-made places, each with people in it.
local P = afcraft.presets
local make, canvas, block = P.make, P.canvas, P.block
local function who(x, y, z, role, shop) return {x, y, z, "afcraft:villager_" .. role, "stay", shop} end
local function ents(c, list) c.entities = c.entities or {} for _, e in ipairs(list) do c.entities[#c.entities + 1] = e end end
-- visitors: how many, and what kind
local function add(id, label, visitors, fn, kind)
	make[id] = function()
		local c = fn()
		if visitors > 0 then afcraft.life.fill(c, visitors, kind) end
		return c
	end
	table.insert(P.list, {id, label})
end
local function lamp_post(c, x, z) c:box(x, 1, z, x, 3, z, "pole"); c:set(x, 4, z, "lamp") end
local function tree(c, x, z, h)
	c:box(x - 2, h, z - 2, x + 2, h + 1, z + 2, "oak_leaves"); c:box(x - 1, h + 2, z - 1, x + 1, h + 2, z + 1, "oak_leaves")
	c:box(x, 1, z, x, h, z, "oak_log")
end
-- a sloping roof of coloured tiles over x 0..w-1, z z1..z2, starting at height y
local function pitched(c, w, z1, z2, y, name)
	for i = 0, math.floor((w - 1) / 2) do
		c:box(i, y + i, z1, i, y + i, z2, name); c:box(w - 1 - i, y + i, z1, w - 1 - i, y + i, z2, name)
		if i > 0 and i < w - 1 - i then c:box(i, y + i - 1, z1, w - 1 - i, y + i - 1, z1, name); c:box(i, y + i - 1, z2, w - 1 - i, y + i - 1, z2, name) end
	end
end

add("modern_house", "Modern House", 2, function()
	local c = block({w = 15, d = 13, floors = 2, wall = "concrete_white", trim = "concrete_black", window = "glass_cyan", label = "Modern House", floor = "parquet_oak", double = true})
	c:set(2, 1, 10, "fridge"); c:set(3, 1, 10, "sink"); c:box(4, 1, 10, 5, 1, 10, "counter"); c:set(6, 1, 10, "fireplace_on")
	c:box(9, 1, 8, 11, 1, 8, "sofa_blue"); c:set(10, 1, 10, "tv_on"); c:set(10, 1, 9, "carpet_blue")
	c:set(3, 1, 4, "table"); c:set(2, 1, 4, "chair_oak", 3); c:set(4, 1, 4, "chair_oak", 1)
	c:bed(2, 6, 10, "blue"); c:bed(10, 6, 10); c:set(5, 6, 3, "computer_on"); c:set(5, 6, 4, "chair_birch")
	c:set(12, 6, 3, "pot_bush")
	return c
end)

add("log_cabin", "Log Cabin", 1, function()
	local c = block({w = 9, d = 9, wall = "pine_log", trim = "pine_log", roof = "pine_planks", label = "Cabin", floor = "pine_planks", wood = "pine"})
	pitched(c, 9, 1, 8, 5, "roof_green")
	c:set(2, 1, 7, "fireplace_on"); c:bed(6, 1, 7); c:set(2, 1, 3, "table"); c:set(3, 1, 3, "chair_pine", 1)
	return c
end)

add("farmhouse", "Farmhouse with Fields", 1, function()
	local c = canvas(31, 12, 21)
	c:box(0, 0, 0, 30, 0, 20, "grass_block")
	local home = block({w = 11, d = 11, wall = "brick", trim = "oak_log", label = "Farmhouse", floor = "oak_planks"})
	home:bed(2, 1, 9); home:set(8, 1, 9, "furnace", 1); home:set(5, 1, 7, "table")
	pitched(home, 11, 1, 10, 5, "roof_red")
	c:stamp(home, 0, 4)
	c:walls(13, 1, 1, 29, 1, 19, "fence_oak"); c:box(13, 1, 9, 13, 1, 10, "air")
	for x = 15, 27 do
		if x % 4 == 2 then c:box(x, 0, 3, x, 0, 17, "water_source") else c:box(x, 0, 3, x, 0, 17, "farmland"); c:box(x, 1, 3, x, 1, 17, "wheat_1") end
	end
	ents(c, {who(14, 1, 5, "farmer"), who(14, 1, 14, "farmer")})
	return c
end)

add("haveli", "Courtyard Haveli", 6, function()
	local c = canvas(25, 12, 25)
	c:box(0, 0, 0, 24, 0, 24, "polished_marble")
	c:walls(0, 1, 1, 24, 9, 24, "concrete_yellow"); c:walls(5, 1, 6, 19, 9, 19, "concrete_yellow")
	c:box(1, 5, 2, 23, 5, 23, "oak_planks"); c:box(6, 5, 7, 18, 5, 18, "air")
	for x = 2, 22, 4 do c:box(x, 2, 1, x + 1, 3, 1, "glass_purple"); c:box(x, 7, 1, x + 1, 8, 1, "glass_purple") end
	-- arches into the courtyard
	for k = 7, 17, 3 do c:box(k, 1, 6, k + 1, 3, 6, "air"); c:box(k, 1, 19, k + 1, 3, 19, "air"); c:box(5, 1, k + 1, 5, 3, k + 2, "air"); c:box(19, 1, k + 1, 19, 3, k + 2, "air") end
	c:box(11, 1, 1, 13, 4, 1, "air"); c:box(11, 1, 6, 13, 3, 6, "air")
	c:walls(0, 10, 1, 24, 10, 24, "roof_orange")
	c:walls(10, 1, 11, 14, 1, 14, "polished_slate"); c:box(11, 0, 12, 13, 0, 13, "water_source")
	for _, p in ipairs({{7, 8}, {17, 8}, {7, 17}, {17, 17}}) do c:set(p[1], 1, p[2], "pot_red") end
	for _, x in ipairs({2, 22}) do c:bed(x, 1, 22); c:set(x, 1, 10, "table"); c:set(x, 1, 16, "lantern") end
	return c
end)

add("dhaba", "Highway Dhaba", 5, function()
	local c = canvas(27, 8, 19)
	c:box(0, 0, 0, 26, 0, 18, "footpath"); c:box(0, 0, 0, 26, 0, 4, "road")
	for x = 1, 25, 3 do c:set(x, 0, 2, "road_line", 1) end
	for _, x in ipairs({3, 10, 17, 23}) do c:box(x, 1, 8, x, 3, 8, "oak_log") end
	c:box(2, 4, 7, 24, 4, 17, "roof_red")
	c:box(5, 1, 15, 21, 1, 15, "counter"); c:set(7, 1, 16, "fireplace_on"); c:set(11, 1, 16, "fireplace_on"); c:set(15, 1, 16, "fridge"); c:set(19, 1, 16, "barrel")
	for _, x in ipairs({5, 10, 15, 20}) do c:set(x, 1, 11, "table"); c:set(x - 1, 1, 11, "bench", 3); c:set(x + 1, 1, 11, "bench", 1) end
	c:sign(13, 2, 6, "Dhaba"); lamp_post(c, 1, 6); lamp_post(c, 25, 6)
	ents(c, {who(9, 1, 16, "chef", "food"), who(17, 1, 16, "chef", "food"), {6, 1, 6, "afcraft:truck"}, {21, 1, 3, "afcraft:jeep"}})
	return c
end)

add("supermarket", "Supermarket", 9, function()
	local c = block({w = 25, d = 19, sh = 6, wall = "concrete_white", trim = "concrete_green", window = "glass_cyan", label = "Supermarket", floor = "polished_marble", double = true})
	for x = 4, 16, 4 do
		c:box(x, 1, 7, x, 1, 14, "cabinet", 1)
		for z = 7, 14 do c:set(x, 2, z, z % 2 == 0 and "crate" or "barrel") end
		c:set(x, 3, 7, ({"neon_green", "neon_yellow", "neon_red", "neon_blue"})[x / 4])
	end
	for z = 7, 14 do c:set(22, 1, z, "fridge", 1) end
	for x = 4, 16, 4 do c:set(x, 1, 4, "counter"); c:set(x, 2, 4, "cash_register") end
	for x = 4, 18, 2 do c:set(x, 1, 16, "crate") end
	c:set(2, 1, 16, "vending_machine")
	ents(c, {who(5, 1, 5, "shopkeeper", "general"), who(9, 1, 5, "shopkeeper", "food"), who(13, 1, 5, "shopkeeper", "general"), who(17, 1, 5, "woman")})
	return c
end)

add("museum", "Museum", 8, function()
	local c = block({w = 23, d = 17, sh = 7, wall = "polished_marble", trim = "polished_slate", window = "glass_blue", label = "Museum", floor = "polished_slate", double = true})
	local shows = {"gold_block", "crystal_block", "iron_block", "nightstone", "polished_basalt", "neon_cyan"}
	for i, name in ipairs(shows) do
		local x, z = 4 + ((i - 1) % 3) * 7, i <= 3 and 6 or 12
		if not core.registered_nodes["afcraft:" .. name] then name = "crystal_block" end
		c:set(x, 1, z, "polished_marble"); c:set(x, 2, z, name)
		c:walls(x - 1, 1, z - 1, x + 1, 1, z + 1, "fence_birch")
	end
	for _, x in ipairs({7, 15}) do c:set(x, 1, 9, "bench") end
	ents(c, {who(2, 1, 3, "police"), who(12, 1, 3, "woman")})
	return c
end)

add("court", "Court House", 7, function()
	local c = block({w = 19, d = 17, sh = 7, wall = "concrete_white", trim = "polished_marble", label = "Court", floor = "parquet_oak", double = true})
	c:box(7, 1, 13, 11, 1, 13, "counter"); c:set(9, 1, 14, "chair_oak"); c:box(8, 2, 15, 10, 4, 15, "concrete_red")
	for _, x in ipairs({3, 13}) do c:box(x, 1, 10, x + 2, 1, 10, "table") end
	for z = 4, 7, 3 do for x = 3, 15, 3 do c:set(x, 1, z, "bench", 2) end end
	for _, x in ipairs({2, 16}) do c:box(x, 1, 2, x, 5, 2, "polished_marble") end
	ents(c, {who(9, 1, 15, "officer"), who(4, 1, 11, "man"), who(14, 1, 11, "woman"), who(16, 1, 13, "police")})
	return c
end)

add("playground", "Children's Playground", 10, function()
	local c = canvas(27, 10, 23)
	c:box(0, 0, 0, 26, 0, 22, "grass_block"); c:walls(0, 1, 0, 26, 1, 22, "fence_birch"); c:box(12, 1, 0, 14, 1, 0, "air")
	c:box(3, 0, 3, 11, 0, 10, "sand")
	-- slide
	for i = 0, 3 do c:set(6 + i, 4 - i, 6, "roof_blue") end
	for y = 1, 4 do c:set(5, y, 6, "ladder", 3) end
	c:box(5, 4, 7, 5, 4, 7, "roof_blue")
	-- swings
	for _, x in ipairs({16, 23}) do c:box(x, 1, 6, x, 4, 6, "pole") end
	c:box(16, 5, 6, 23, 5, 6, "pine_log")
	for _, x in ipairs({18, 21}) do c:box(x, 3, 6, x, 4, 6, "pole"); c:set(x, 2, 6, "stool_oak") end
	for _, x in ipairs({5, 9, 17, 21}) do c:set(x, 1, 19, "bench") end
	tree(c, 4, 16, 4); tree(c, 22, 16, 4); lamp_post(c, 13, 11)
	return c
end, "student")

add("cricket", "Cricket Ground", 8, function()
	local c = canvas(45, 10, 41)
	c:box(0, 0, 0, 44, 0, 40, "grass_block")
	for x = 0, 44 do for z = 0, 40 do
		local d = math.sqrt(((x - 22) / 18) ^ 2 + ((z - 20) / 16) ^ 2)
		if d > 0.97 and d < 1.03 then c:set(x, 0, z, "concrete_white") end
	end end
	c:box(21, 0, 14, 23, 0, 26, "sand")
	for _, z in ipairs({15, 25}) do c:box(21, 1, z, 23, 1, z, "fence_birch"); c:box(21, 0, z + (z < 20 and 1 or -1), 23, 0, z + (z < 20 and 1 or -1), "concrete_white") end
	for i = 0, 2 do c:box(8, 1, 38 + i, 36, 1 + i, 38 + i, "roof_blue") end
	for _, p in ipairs({{3, 3}, {41, 3}, {3, 37}, {41, 37}}) do c:box(p[1], 1, p[2], p[1], 8, p[2], "pole"); c:box(p[1] - 1, 9, p[2], p[1] + 1, 9, p[2], "lamp") end
	local team = {{22, 17}, {22, 23}, {22, 28}, {14, 20}, {30, 20}, {15, 12}, {29, 12}, {13, 28}, {31, 28}, {22, 9}, {25, 16}}
	for i, p in ipairs(team) do ents(c, {who(p[1], 1, p[2], i % 4 == 0 and "woman" or "man")}) end
	return c
end)

add("metro", "Metro Station with Train", 10, function()
	local c = canvas(41, 8, 17)
	c:box(0, 0, 0, 40, 0, 8, "polished_slate"); c:box(0, 0, 9, 40, 0, 16, "gravel")
	c:box(0, 0, 8, 40, 0, 8, "concrete_yellow"); c:box(0, 1, 11, 40, 1, 11, "rail")
	for x = 2, 38, 6 do c:box(x, 1, 2, x, 4, 2, "polished_marble") end
	c:box(0, 5, 0, 40, 5, 7, "concrete_blue")
	for x = 4, 36, 8 do c:set(x, 5, 4, "neon_white"); c:set(x, 1, 4, "bench") end
	c:set(8, 1, 1, "vending_machine"); c:set(32, 1, 1, "vending_machine"); c:box(18, 1, 1, 22, 1, 1, "counter")
	c:sign(20, 3, 0, "Metro")
	ents(c, {who(21, 1, 3, "banker"), who(12, 1, 6, "police"), {20, 1, 11, "afcraft:train"}})
	return c
end)

add("race_track", "Race Track with Cars", 6, function()
	local c = canvas(57, 7, 41)
	c:box(0, 0, 0, 56, 0, 40, "grass_block")
	c:box(3, 0, 3, 53, 0, 37, "road"); c:box(11, 0, 11, 45, 0, 29, "grass_block")
	for x = 14, 42, 4 do c:box(x, 0, 7, x + 1, 0, 7, "road_line", 1); c:box(x, 0, 33, x + 1, 0, 33, "road_line", 1) end
	for z = 14, 26, 4 do c:box(7, 0, z, 7, 0, z + 1, "road_line"); c:box(49, 0, z, 49, 0, z + 1, "road_line") end
	c:box(28, 0, 3, 28, 0, 10, "road_zebra", 1)
	c:walls(2, 1, 2, 54, 1, 38, "concrete_red"); c:box(27, 1, 2, 29, 1, 2, "air")
	for _, x in ipairs({28}) do c:box(x, 1, 2, x, 5, 2, "pole"); c:box(x, 1, 11, x, 5, 11, "pole"); c:box(x, 6, 2, x, 6, 11, "concrete_black") end
	for i = 0, 2 do c:box(16, 1 + i, 16 + i, 40, 1 + i, 16 + i, "roof_grey") end
	ents(c, {{22, 1, 5, "afcraft:sports_car"}, {22, 1, 9, "afcraft:kart"}, {33, 1, 5, "afcraft:kart"}, {33, 1, 9, "afcraft:sports_car"}, who(30, 1, 12, "man")})
	return c
end)

add("harbour", "Harbour with Boats", 6, function()
	local c = canvas(35, 12, 29)
	c:box(0, -4, 0, 34, -1, 28, "cobblestone"); c:box(0, 0, 0, 34, 0, 9, "footpath")
	c:box(1, -3, 10, 33, 0, 27, "water_source")
	for _, x in ipairs({9, 17, 25}) do c:box(x, 0, 10, x + 1, 0, 20, "oak_planks"); c:box(x, 1, 20, x, 1, 20, "fence_oak") end
	local shed = block({w = 9, d = 7, wall = "pine_planks", trim = "pine_log", label = "Harbour Office"})
	shed:set(2, 1, 5, "crate"); shed:set(3, 1, 5, "barrel"); c:stamp(shed, 0, 0)
	for x = 12, 30, 3 do c:set(x, 1, 2, "crate") end
	c:box(32, 1, 7, 32, 8, 7, "concrete_red"); c:set(32, 9, 7, "lamp"); lamp_post(c, 20, 8)
	ents(c, {who(14, 1, 5, "trader"), who(22, 1, 5, "trader"), {13, 1, 14, "afcraft:boat"}, {21, 1, 17, "afcraft:boat"}, {29, 1, 13, "afcraft:boat"}})
	return c
end)

add("zoo", "Pet Zoo", 9, function()
	local c = canvas(37, 8, 31)
	c:box(0, 0, 0, 36, 0, 30, "grass_block"); c:box(17, 0, 0, 19, 0, 30, "footpath"); c:box(0, 0, 14, 36, 0, 16, "footpath")
	c:walls(0, 1, 0, 36, 2, 30, "hedge"); c:box(17, 1, 0, 19, 2, 0, "air")
	for i, p in ipairs({{3, 3, "dog"}, {23, 3, "cat"}, {3, 19, "rabbit"}, {23, 19, "parrot"}}) do
		c:walls(p[1], 1, p[2], p[1] + 10, 1, p[2] + 8, "fence_oak"); tree(c, p[1] + 8, p[2] + 6, 3)
		for k = 0, 2 do ents(c, {{p[1] + 2 + k * 2, 1, p[2] + 3, "afcraft:pet_" .. p[3]}}) end
	end
	c:sign(16, 2, 1, "Pet Zoo"); c:set(21, 1, 13, "bench"); c:set(15, 1, 17, "bench", 2)
	ents(c, {who(18, 1, 5, "petkeeper", "pets"), who(18, 1, 25, "petkeeper", "pets")})
	return c
end)

add("camp", "Camp Site", 4, function()
	local c = canvas(23, 8, 23)
	c:box(0, 0, 0, 22, 0, 22, "grass_block")
	for _, t in ipairs({{3, 4, "red"}, {15, 4, "blue"}, {9, 15, "green"}}) do
		local x, z = t[1], t[2]
		for i = 0, 2 do
			c:box(x + i, 1 + i, z, x + i, 1 + i, z + 4, "fabric_" .. t[3]); c:box(x + 4 - i, 1 + i, z, x + 4 - i, 1 + i, z + 4, "fabric_" .. t[3])
		end
		c:box(x + 1, 1, z + 4, x + 3, 2, z + 4, "fabric_" .. t[3]); c:set(x + 2, 1, z + 3, "carpet_" .. t[3])
	end
	c:walls(10, 1, 9, 12, 1, 11, "cobblestone"); c:set(11, 1, 10, "torch", 1)
	c:set(8, 1, 10, "bench", 3); c:set(14, 1, 10, "bench", 1); c:set(11, 1, 7, "bench", 2)
	tree(c, 3, 19, 4); tree(c, 19, 19, 5)
	return c
end)

add("plaza", "Fountain Plaza", 12, function()
	local c = canvas(29, 10, 29)
	c:box(0, 0, 0, 28, 0, 28, "footpath")
	c:walls(9, 1, 9, 19, 1, 19, "polished_marble"); c:box(10, 0, 10, 18, 0, 18, "water_source")
	c:box(13, 0, 13, 15, 3, 15, "polished_marble"); c:set(14, 4, 14, "crystal_block")
	for _, p in ipairs({{4, 4}, {24, 4}, {4, 24}, {24, 24}}) do tree(c, p[1], p[2], 4) end
	for k = 10, 18, 4 do c:set(k, 1, 6, "bench", 2); c:set(k, 1, 22, "bench"); c:set(6, 1, k, "bench", 1); c:set(22, 1, k, "bench", 3) end
	for _, p in ipairs({{8, 2}, {20, 2}, {8, 26}, {20, 26}}) do lamp_post(c, p[1], p[2]) end
	ents(c, {who(14, 1, 3, "police"), who(3, 1, 14, "trader")})
	return c
end)
