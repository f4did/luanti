-- More ready-made places. Uses the drawing tools from presets.lua.
local P = afcraft.presets
local make, canvas, block = P.make, P.canvas, P.block
local function add(id, label, fn)
	make[id] = fn
	table.insert(P.list, {id, label})
end
local function fence_ring(c, x1, z1, x2, z2, y, wood)
	c:walls(x1, y, z1, x2, y, z2, "fence_" .. (wood or "oak"))
end
local function tree(c, x, y, z, h, wood)
	wood = wood or "oak"
	c:box(x - 2, y + h - 1, z - 2, x + 2, y + h, z + 2, wood .. "_leaves")
	c:box(x - 1, y + h + 1, z - 1, x + 1, y + h + 1, z + 1, wood .. "_leaves")
	c:box(x, y, z, x, y + h - 1, z, wood .. "_log")
end

add("storage", "Storage House", function()
	local c = block({w = 13, d = 11, wall = "pine_planks", trim = "pine_log", label = "Storage"})
	for x = 2, 10 do for _, z in ipairs({9, 6}) do if x ~= 6 then c:set(x, 1, z, "chest"); c:set(x, 3, z, "chest") end end end
	return c
end)

add("crystal_study", "Crystal Study", function()
	local c = block({w = 11, d = 11, sh = 5, wall = "nightstone", trim = "polished_slate", window = "glass_purple", label = "Crystal Study"})
	c:box(4, 1, 5, 6, 1, 7, "polished_marble"); c:set(5, 2, 6, "crystal_block")
	for x = 1, 9 do c:box(x, 1, 9, x, 3, 9, x % 2 == 0 and "polished_basalt" or "glass_purple") end
	for _, p in ipairs({{2, 3}, {8, 3}, {2, 7}, {8, 7}}) do c:box(p[1], 1, p[2], p[1], 2, p[2], "polished_basalt"); c:set(p[1], 3, p[2], "lamp") end
	return c
end)

add("map_room", "Map Room", function()
	local c = block({w = 13, d = 11, wall = "sandstone", trim = "oak_log", label = "Map Room"})
	local colours = {"green", "green", "blue", "yellow", "green", "brown", "blue", "white"}
	for x = 2, 10 do for y = 1, 3 do c:set(x, y, 9, "concrete_" .. colours[(x * 3 + y * 5) % 8 + 1]) end end
	c:box(4, 1, 5, 8, 1, 6, "table")
	return c
end)

add("trophy_room", "Trophy Room", function()
	local c = block({w = 13, d = 11, wall = "polished_granite", trim = "concrete_yellow", label = "Trophy Room", floor = "fabric_red"})
	local prize = {"crystal_block", "iron_block", "concrete_yellow", "lamp", "polished_marble"}
	for i, x in ipairs({2, 4, 6, 8, 10}) do c:set(x, 1, 8, "polished_limestone"); c:set(x, 2, 8, prize[i]); c:set(x, 3, 8, "glass") end
	return c
end)

add("pet_house", "Pet House", function()
	local c = canvas(11, 6, 11)
	c:box(1, 0, 1, 9, 0, 9, "grass_block"); fence_ring(c, 0, 0, 10, 10, 1); c:box(5, 1, 0, 5, 1, 0, "air")
	c:walls(2, 1, 5, 8, 3, 9, "birch_planks"); c:box(4, 1, 5, 6, 2, 5, "air"); c:box(1, 4, 4, 9, 4, 10, "slab_brick")
	c:box(3, 1, 8, 4, 1, 8, "fabric_red"); c:box(6, 1, 8, 7, 1, 8, "fabric_blue"); c:set(5, 1, 2, "water_source"); c:set(5, 0, 2, "stone_brick")
	return c
end)

add("vault", "Treasure Vault", function()
	local c = canvas(13, 8, 13)
	c:walls(1, 1, 1, 11, 6, 11, "iron_block"); c:box(1, 6, 1, 11, 6, 11, "iron_block")
	c:walls(2, 1, 2, 10, 5, 10, "nightstone"); c:box(6, 1, 1, 6, 2, 2, "air"); c:door(6, 1, 1, "pine")
	for x = 3, 9, 2 do c:set(x, 1, 9, "chest") end
	c:box(3, 1, 7, 4, 2, 7, "concrete_yellow"); c:box(8, 1, 7, 9, 1, 7, "crystal_block")
	c:set(3, 4, 3, "lamp"); c:set(9, 4, 3, "lamp"); c:set(6, 5, 7, "lamp")
	return c
end)

add("lab", "Secret Underground Lab", function()
	local c = canvas(17, 5, 17)
	-- a small hut above, the lab seven blocks below
	c:box(0, -10, 0, 16, -3, 16, "stone")
	c:walls(6, 1, 1, 10, 3, 5, "cobblestone"); c:box(6, 4, 1, 10, 4, 5, "slab_cobblestone"); c:door(8, 1, 1, "pine")
	c:box(2, -8, 2, 14, -4, 14, "air"); c:box(2, -9, 2, 14, -9, 14, "polished_marble")
	c:box(8, -8, 3, 8, 0, 3, "ladder", 4); c:box(8, -8, 4, 8, -1, 4, "iron_block")
	for _, x in ipairs({3, 7, 11}) do c:box(x, -8, 12, x + 2, -8, 13, "iron_block"); c:box(x, -7, 13, x + 2, -6, 13, "glass_green"); c:set(x + 1, -8, 10, "table") end
	for _, p in ipairs({{4, 5}, {12, 5}, {4, 11}, {12, 11}}) do c:set(p[1], -4, p[2], "lamp") end
	return c
end)

add("secret_base", "Secret Base", function()
	local c = canvas(19, 8, 19)
	c:box(0, -10, 0, 18, -3, 18, "stone")
	tree(c, 9, 1, 4, 5)
	-- hollow trunk: the way in is inside the old tree
	c:box(8, 1, 3, 10, 2, 5, "oak_log"); c:box(9, 1, 3, 9, 2, 4, "air"); c:box(9, -8, 4, 9, 0, 4, "ladder", 4); c:box(9, -8, 5, 9, -1, 5, "oak_log")
	c:box(2, -8, 3, 16, -5, 16, "air"); c:box(2, -9, 3, 16, -9, 16, "pine_planks"); c:box(9, -8, 5, 9, -5, 5, "oak_log")
	c:bed(4, -8, 14); c:bed(5, -8, 14); c:box(13, -8, 14, 15, -8, 14, "chest"); c:box(3, -8, 8, 3, -7, 11, "crate")
	c:box(8, -8, 10, 10, -8, 11, "table")
	for _, p in ipairs({{4, 5}, {14, 5}, {4, 13}, {14, 13}, {9, 9}}) do c:set(p[1], -5, p[2], "lamp") end
	return c
end)

add("castle", "Castle", function()
	local c = canvas(33, 18, 31)
	c:box(3, 1, 5, 29, 7, 27, "stone_brick"); c:box(5, 1, 7, 27, 7, 25, "air"); c:box(5, 0, 7, 27, 0, 25, "cobblestone")
	for x = 3, 29, 2 do c:set(x, 8, 5, "stone_brick"); c:set(x, 8, 27, "stone_brick") end
	for z = 5, 27, 2 do c:set(3, 8, z, "stone_brick"); c:set(29, 8, z, "stone_brick") end
	c:box(14, 1, 5, 18, 4, 6, "air"); c:box(14, 5, 4, 18, 5, 4, "fence_pine")
	for _, t in ipairs({{1, 3}, {25, 3}, {1, 23}, {25, 23}}) do
		local x, z = t[1], t[2]
		c:walls(x, 1, z, x + 6, 13, z + 6, "stone_brick"); c:box(x, 13, z, x + 6, 13, z + 6, "stone_brick")
		c:box(x + 1, 1, z + 1, x + 5, 12, z + 5, "air"); c:box(x + 3, 1, z, x + 3, 2, z, "air")
		for y = 1, 14 do c:set(x + 3, y, z + 5, "ladder", 4) end
		fence_ring(c, x, z, x + 6, z + 6, 14, "pine")
		c:set(x + 1, 14, z + 1, "lamp"); c:set(x + 3, 9, z, "glass_yellow")
	end
	-- keep
	c:walls(10, 1, 15, 22, 11, 24, "cobblestone"); c:box(10, 11, 15, 22, 11, 24, "stone_brick"); c:box(15, 1, 15, 17, 3, 15, "air")
	for x = 12, 20, 4 do c:box(x, 5, 15, x, 7, 15, "glass_red") end
	c:box(15, 0, 15, 17, 0, 22, "fabric_red"); c:box(15, 1, 23, 17, 3, 23, "polished_marble"); c:set(16, 2, 22, "fabric_purple")
	c:set(12, 4, 20, "lamp"); c:set(20, 4, 20, "lamp")
	for _, x in ipairs({8, 24}) do c:set(x, 1, 10, "lamp"); tree(c, x, 1, 12, 4, "pine") end
	c:sign(19, 2, 4, "Castle"); return c
end)

add("parkour", "Parkour Course", function()
	local c = canvas(11, 16, 43)
	c:box(1, 0, 3, 9, 0, 39, "water_source"); c:walls(0, 0, 2, 10, 0, 40, "stone_brick")
	c:box(3, 1, 0, 7, 1, 2, "concrete_green")
	local colours = {"red", "orange", "yellow", "cyan", "blue", "purple", "pink"}
	local path = {{5, 2, 5}, {3, 2, 8}, {5, 3, 11}, {7, 3, 14}, {7, 4, 17}, {4, 4, 19}, {2, 5, 22}, {4, 5, 25}, {6, 6, 27},
		{8, 6, 30}, {6, 7, 33}, {4, 7, 35}}
	for i, p in ipairs(path) do c:box(p[1], p[2], p[3], p[1], p[2], p[3], "concrete_" .. colours[(i - 1) % 7 + 1]) end
	c:box(3, 7, 38, 7, 7, 40, "concrete_yellow"); c:set(5, 8, 40, "chest"); c:set(3, 8, 40, "lamp"); c:set(7, 8, 40, "lamp")
	return c
end)

add("maze", "Maze", function()
	local n = 31
	local c = canvas(n, 5, n + 1)
	c:box(0, 1, 1, n - 1, 3, n, "mossy_cobblestone")
	-- carve a maze with a fixed sequence, so every copy is the same
	local state, seen = 12345, {}
	local function rnd(k) state = (state * 1103 + 12345) % 100003; return state % k + 1 end
	local stack = {{1, 1}}
	seen["1,1"] = true
	local function open(x, z) c:box(x, 1, z + 1, x, 3, z + 1, "air") end
	open(1, 1)
	while #stack > 0 do
		local x, z = stack[#stack][1], stack[#stack][2]
		local next_cells = {}
		for _, d in ipairs({{2, 0}, {-2, 0}, {0, 2}, {0, -2}}) do
			local nx, nz = x + d[1], z + d[2]
			if nx > 0 and nz > 0 and nx < n - 1 and nz < n - 1 and not seen[nx .. "," .. nz] then next_cells[#next_cells + 1] = {nx, nz} end
		end
		if #next_cells == 0 then table.remove(stack) else
			local m = next_cells[rnd(#next_cells)]
			open((x + m[1]) / 2, (z + m[2]) / 2); open(m[1], m[2])
			seen[m[1] .. "," .. m[2]] = true
			stack[#stack + 1] = m
		end
	end
	open(1, 0); c:set(n - 2, 1, n - 1, "chest")
	for x = 4, n - 4, 8 do for z = 4, n - 4, 8 do c:set(x, 3, z + 1, "lamp") end end
	return c
end)

add("dungeon", "Dungeon", function()
	local c = canvas(23, 5, 27)
	c:box(0, -10, 0, 22, -3, 26, "stone_brick")
	c:walls(9, 1, 1, 13, 4, 5, "mossy_cobblestone"); c:box(11, 1, 1, 11, 2, 1, "air")
	c:box(11, -8, 3, 11, 0, 3, "ladder", 4); c:box(11, -8, 4, 11, -1, 4, "stone_brick")
	c:box(10, -8, 2, 12, -6, 3, "air"); c:box(11, -8, 3, 11, -6, 3, "ladder", 4)
	for _, r in ipairs({{2, 5, 9, 12}, {13, 5, 20, 12}, {2, 16, 9, 23}, {13, 16, 20, 23}}) do
		c:box(r[1], -8, r[2], r[3], -5, r[4], "air"); c:set(r[1] + 1, -8, r[4], "chest"); c:set(r[3], -5, r[2], "lamp")
		c:box(r[1], -8, r[4] - 2, r[1] + 1, -7, r[4] - 2, "cobblestone")
	end
	c:box(10, -8, 2, 12, -6, 23, "air"); c:box(11, -8, 3, 11, -6, 3, "ladder", 4)
	for _, z in ipairs({8, 20}) do c:box(9, -8, z, 13, -7, z, "air") end
	for z = 7, 22, 5 do c:set(12, -6, z, "lamp") end
	return c
end)

add("skyscrapers", "Skyscraper City", function()
	local c = canvas(59, 2, 47)
	c.cells = {}
	c:box(0, 1, 0, 58, 3, 46, "air"); c:box(0, 0, 0, 58, 0, 46, "concrete_grey"); c:box(0, -1, 0, 58, -1, 46, "stone")
	local towers = {{3, 6, 9, "cyan"}, {18, 6, 13, "blue"}, {33, 6, 7, "purple"}, {47, 6, 11, "green"},
		{10, 28, 11, "orange"}, {25, 28, 8, "red"}, {40, 28, 14, "cyan"}}
	for _, t in ipairs(towers) do
		local x, z, floors, col = t[1], t[2], t[3], t[4]
		local top = floors * 4
		c:walls(x, 1, z, x + 8, top, z + 8, "concrete_white")
		for y = 2, top - 1, 4 do c:walls(x, y, z, x + 8, y + 1, z + 8, "glass_" .. col) end
		for _, cx in ipairs({x, x + 4, x + 8}) do for _, cz in ipairs({z, z + 8}) do c:box(cx, 1, cz, cx, top, cz, "concrete_white") end end
		for f = 1, floors do c:box(x + 1, f * 4, z + 1, x + 7, f * 4, z + 7, "polished_slate"); c:set(x + 4, f * 4, z + 4, "lamp") end
		for y = 1, top do c:set(x + 7, y, z + 7, "ladder", 4) end
		c:box(x + 4, 1, z, x + 4, 2, z, "air"); c:door(x + 4, 1, z)
		c:box(x + 4, top + 1, z + 4, x + 4, top + 4, z + 4, "iron_block"); c:set(x + 4, top + 5, z + 4, "lamp")
	end
	for x = 2, 56, 6 do c:set(x, 0, 22, "concrete_white") end
	return c
end)

add("village", "Village", function()
	local c = canvas(39, 2, 39)
	c.cells = {}
	c:box(0, 1, 0, 38, 5, 38, "air"); c:box(0, 0, 0, 38, 0, 38, "grass_block"); c:box(0, -1, 0, 38, -1, 38, "dirt")
	c:box(18, 0, 0, 20, 0, 38, "gravel"); c:box(0, 0, 18, 38, 0, 20, "gravel")
	for _, p in ipairs({{3, 4}, {27, 4}, {3, 27}, {27, 27}}) do c:stamp(make.house(), p[1], p[2]) end
	c:walls(17, 1, 17, 21, 1, 21, "cobblestone"); c:box(18, 1, 18, 20, 1, 20, "water_source")
	for _, p in ipairs({{15, 15}, {23, 15}, {15, 23}, {23, 23}}) do c:box(p[1], 1, p[2], p[1], 3, p[2], "fence_oak"); c:set(p[1], 4, p[2], "lamp") end
	c.village = {19, 1, 14}
	return c
end)

add("market", "Village Marketplace", function()
	local c = canvas(29, 7, 21)
	c:box(0, 0, 0, 28, 0, 20, "cobblestone")
	local colours = {"red", "blue", "yellow", "green", "orange", "purple"}
	local i = 0
	for _, z in ipairs({3, 13}) do for _, x in ipairs({2, 11, 20}) do
		i = i + 1
		c:box(x, 1, z, x + 5, 1, z, "table"); c:set(x + 2, 1, z + 3, "chest")
		for _, p in ipairs({{x, z}, {x + 6, z}, {x, z + 4}, {x + 6, z + 4}}) do c:box(p[1], 1, p[2], p[1], 3, p[2], "fence_oak") end
		for k = 0, 6 do c:box(x + k, 4, z, x + k, 4, z + 4, "fabric_" .. (k % 2 == 0 and colours[i] or "white")) end
	end end
	c:box(14, 1, 10, 14, 4, 10, "fence_oak"); c:set(14, 5, 10, "lamp")
	c.village = {14, 1, 9}
	return c
end)

add("amusement_park", "Amusement Park", function()
	local c = canvas(45, 26, 35)
	c:box(0, 0, 0, 44, 0, 34, "grass_block"); c:box(20, 0, 0, 24, 0, 34, "polished_limestone")
	-- giant wheel
	local cx, cy, r = 11, 12, 10
	for a = 0, 359, 4 do
		local x, y = cx + math.floor(r * math.cos(math.rad(a)) + 0.5), cy + math.floor(r * math.sin(math.rad(a)) + 0.5)
		c:set(x, y, 20, "iron_block")
		if a % 45 == 0 then
			c:box(x - 1, y - 1, 18, x + 1, y - 1, 19, "concrete_" .. ({"red", "yellow", "blue", "green"})[(a / 45) % 4 + 1])
			for k = 1, r - 1 do c:set(cx + math.floor(k * math.cos(math.rad(a)) + 0.5), cy + math.floor(k * math.sin(math.rad(a)) + 0.5), 20, "fence_birch") end
		end
	end
	c:box(cx, 1, 21, cx, cy, 21, "iron_block"); c:set(cx, cy, 20, "lamp")
	-- merry-go-round
	c:box(29, 1, 8, 39, 1, 18, "polished_marble")
	for _, p in ipairs({{31, 10}, {37, 10}, {31, 16}, {37, 16}, {34, 9}, {34, 17}}) do
		c:box(p[1], 2, p[2], p[1], 6, p[2], "fence_birch"); c:set(p[1], 3, p[2], "fabric_pink")
	end
	for i = 0, 5 do c:box(29 + i, 7 + math.floor(i / 2), 8 + i, 39 - i, 7 + math.floor(i / 2), 18 - i, i % 2 == 0 and "fabric_red" or "fabric_white") end
	c:box(34, 2, 13, 34, 9, 13, "iron_block")
	for _, x in ipairs({28, 36}) do
		c:box(x, 1, 26, x + 4, 1, 26, "table"); c:box(x, 4, 25, x + 4, 4, 28, "fabric_orange")
		c:box(x, 1, 28, x, 3, 28, "fence_oak"); c:box(x + 4, 1, 28, x + 4, 3, 28, "fence_oak")
	end
	c:box(19, 1, 1, 19, 5, 1, "concrete_red"); c:box(25, 1, 1, 25, 5, 1, "concrete_red"); c:box(19, 6, 1, 25, 6, 1, "concrete_yellow")
	return c
end)

add("aquarium", "Aquarium", function()
	local c = canvas(25, 9, 19)
	c:walls(0, 1, 1, 24, 7, 18, "concrete_blue"); c:box(0, 8, 1, 24, 8, 18, "glass_cyan"); c:box(11, 1, 1, 13, 3, 1, "air")
	for _, t in ipairs({{2, 4}, {17, 4}, {2, 11}, {17, 11}}) do
		local x, z = t[1], t[2]
		c:walls(x, 1, z, x + 5, 4, z + 4, "glass"); c:box(x, 5, z, x + 5, 5, z + 4, "polished_marble")
		c:box(x + 1, 0, z + 1, x + 4, 0, z + 3, "sand"); c:box(x + 1, 1, z + 1, x + 4, 4, z + 3, "water_source")
		c:set(x + 2, 1, z + 2, "crystal_block"); c:set(x + 3, 1, z + 1, "moss")
	end
	for z = 4, 16, 4 do c:set(12, 7, z, "lamp") end
	c:sign(14, 2, 0, "Aquarium"); return c
end)

add("treehouse", "Giant Treehouse", function()
	local c = canvas(25, 30, 25)
	c:box(10, 1, 10, 14, 18, 14, "oak_log"); c:box(12, 1, 9, 12, 14, 9, "ladder", 4)
	c:box(5, 14, 5, 19, 14, 19, "oak_planks"); c:box(10, 14, 10, 14, 14, 14, "oak_log"); c:box(12, 14, 9, 12, 14, 9, "ladder", 4)
	c:walls(7, 15, 7, 17, 18, 17, "birch_planks"); c:box(10, 15, 10, 14, 18, 14, "oak_log"); c:box(12, 15, 7, 12, 16, 7, "air")
	for _, x in ipairs({9, 15}) do c:box(x, 16, 7, x, 17, 7, "glass"); c:box(x, 16, 17, x, 17, 17, "glass") end
	fence_ring(c, 5, 5, 19, 19, 15); c:box(12, 15, 5, 12, 15, 5, "air")
	c:bed(8, 15, 16); c:set(16, 15, 16, "chest"); c:set(8, 15, 8, "lamp"); c:set(16, 15, 8, "lamp")
	for i = 0, 4 do c:box(3 + i, 19 + i * 2, 3 + i, 21 - i, 20 + i * 2, 21 - i, "oak_leaves") end
	c:box(10, 19, 10, 14, 22, 14, "oak_log")
	for _, p in ipairs({{9, 9}, {15, 9}, {9, 15}, {15, 15}}) do c:box(p[1], 1, p[2], p[1] + 0, 2, p[2], "oak_log") end
	return c
end)

add("station", "Railway Station", function()
	local c = canvas(41, 9, 17)
	c:box(0, 0, 9, 40, 0, 15, "gravel")
	for x = 0, 40, 2 do c:box(x, 0, 10, x, 0, 14, "pine_planks") end
	c:box(0, 1, 11, 40, 1, 11, "slab_cobblestone"); c:box(0, 1, 13, 40, 1, 13, "slab_cobblestone")
	c:box(0, 1, 4, 40, 1, 8, "polished_slate"); c:box(0, 1, 8, 40, 1, 8, "concrete_yellow")
	for x = 4, 36, 8 do c:box(x, 2, 5, x, 5, 5, "iron_block"); c:set(x, 5, 6, "lamp") end
	c:box(2, 6, 3, 38, 6, 9, "concrete_red")
	for x = 8, 32, 8 do c:box(x - 1, 2, 4, x + 1, 2, 4, "slab_oak_planks") end
	c:walls(14, 2, 1, 26, 5, 3, "brick"); c:box(19, 2, 1, 21, 4, 1, "air")
	c:box(19, 1, 0, 21, 1, 0, "slab_stone_brick"); c:sign(17, 3, 0, "AFCRAFT Station")
	return c
end)

add("island", "Tropical Island", function()
	local c = canvas(39, 14, 39)
	c:box(0, -4, 0, 38, -3, 38, "sandstone"); c:box(1, -2, 1, 37, 0, 37, "water_source"); c:walls(0, -2, 0, 38, 0, 38, "sandstone")
	for x = 1, 37 do for z = 1, 37 do
		local d = math.sqrt((x - 19) ^ 2 + (z - 19) ^ 2)
		if d < 13 then c:box(x, -2, z, x, 0, z, "sand") end
		if d < 8 then c:set(x, 1, z, "grass_block") end
	end end
	for _, p in ipairs({{16, 16}, {23, 21}, {17, 23}}) do tree(c, p[1], 2, p[3] or p[2], 6, "birch") end
	c:walls(20, 2, 14, 24, 4, 18, "birch_planks"); c:box(22, 2, 14, 22, 3, 14, "air"); c:box(19, 5, 13, 25, 5, 19, "slab_oak_planks")
	c:set(23, 2, 17, "chest"); c:set(19, 1, 8, "lamp")
	return c
end)

add("statue", "Explorer Statue", function()
	local c = canvas(17, 33, 13)
	c:box(3, 1, 3, 13, 2, 9, "polished_granite")
	c:box(5, 3, 5, 7, 11, 7, "concrete_blue"); c:box(9, 3, 5, 11, 11, 7, "concrete_blue")
	c:box(5, 12, 4, 11, 20, 8, "concrete_green"); c:box(5, 12, 4, 11, 12, 8, "concrete_brown")
	c:box(3, 13, 5, 4, 19, 7, "concrete_orange")
	-- raised arm holding a light
	c:box(12, 19, 5, 13, 27, 7, "concrete_orange"); c:box(12, 28, 5, 13, 29, 7, "iron_block"); c:box(12, 30, 5, 13, 31, 7, "lamp")
	c:box(6, 21, 4, 10, 25, 8, "terracotta"); c:set(7, 23, 4, "concrete_black"); c:set(9, 23, 4, "concrete_black")
	c:box(5, 26, 3, 11, 26, 9, "concrete_brown"); c:box(6, 27, 4, 10, 28, 8, "concrete_brown")
	c:sign(8, 2, 2, "The Explorer"); return c
end)

add("space_station", "Space Station", function()
	local c = canvas(33, 45, 33)
	c.cells = {}
	-- floats high up, reached by the lift shaft
	local y = 36
	c:box(12, y, 12, 20, y, 20, "iron_block"); c:walls(12, y + 1, 12, 20, y + 4, 20, "concrete_white"); c:box(12, y + 5, 12, 20, y + 5, 20, "glass_cyan")
	for _, arm in ipairs({{2, 14, 11, 18}, {21, 14, 30, 18}, {14, 21, 18, 30}, {14, 2, 18, 11}}) do
		c:box(arm[1], y, arm[2], arm[3], y + 4, arm[4], "concrete_white"); c:box(arm[1] + 1, y + 1, arm[2] + 1, arm[3] - 1, y + 3, arm[4] - 1, "air")
	end
	for _, p in ipairs({{11, 15}, {21, 15}, {15, 21}, {15, 11}}) do
		local wide = p[1] == 11 or p[1] == 21
		c:box(p[1], y + 1, p[2], p[1] + (wide and 0 or 2), y + 3, p[2] + (wide and 2 or 0), "air")
		c:box(p[1] + (wide and (p[1] == 11 and 1 or -1) or 0), y + 1, p[2] + (wide and 0 or (p[2] == 11 and 1 or -1)),
			p[1] + (wide and (p[1] == 11 and 1 or -1) or 2), y + 3, p[2] + (wide and 2 or (p[2] == 11 and 1 or -1)), "air")
	end
	for _, z in ipairs({6, 26}) do c:box(3, y + 2, z, 13, y + 2, z + 3, "concrete_blue"); c:box(19, y + 2, z, 29, y + 2, z + 3, "concrete_blue") end
	for _, p in ipairs({{16, 16}, {6, 16}, {26, 16}, {16, 26}, {16, 6}}) do c:set(p[1], y + 4, p[2], "lamp") end
	c:box(16, 1, 13, 16, y + 1, 13, "ladder", 4); c:box(16, 1, 14, 16, y - 1, 14, "iron_block")
	return c
end)

add("rift_chamber", "Rift Chamber", function()
	local c = canvas(15, 11, 13)
	c:box(1, 0, 1, 13, 0, 11, "nightstone")
	c:box(3, 1, 8, 11, 9, 8, "nightstone"); c:box(5, 2, 8, 9, 7, 8, "glass_purple")
	for _, x in ipairs({2, 12}) do c:box(x, 1, 3, x, 4, 3, "polished_basalt"); c:set(x, 5, 3, "crystal_block") end
	c:box(6, 1, 7, 8, 1, 7, "polished_slate")
	return c
end)

add("sky_beacon", "Sky Beacon", function()
	local c = canvas(11, 40, 11)
	for i = 0, 3 do c:box(1 + i, 1 + i, 1 + i, 9 - i, 1 + i, 9 - i, "polished_marble") end
	c:box(5, 5, 5, 5, 36, 5, "crystal_block")
	for y = 10, 34, 8 do c:walls(4, y, 4, 6, y, 6, "glass_cyan") end
	c:box(4, 37, 4, 6, 39, 6, "lamp")
	return c
end)

add("tree_farm", "Tree Farm", function()
	local c = canvas(21, 10, 21)
	c:box(0, 0, 0, 20, 0, 20, "grass_block"); fence_ring(c, 0, 0, 20, 20, 1); c:box(10, 1, 0, 10, 1, 0, "air")
	for x = 3, 17, 7 do for z = 3, 17, 7 do c:set(x, 1, z, ({"oak", "birch", "pine"})[(x + z) % 3 + 1] .. "_sapling") end end
	for _, p in ipairs({{7, 7}, {13, 7}, {7, 13}, {13, 13}}) do c:set(p[1], 1, p[2], "torch", 1) end
	return c
end)

add("food_farm", "Food Farm", function()
	local c = canvas(19, 6, 19)
	c:box(0, 0, 0, 18, 0, 18, "dirt"); fence_ring(c, 0, 0, 18, 18, 1); c:box(9, 1, 0, 9, 1, 0, "air")
	for x = 1, 17 do
		if x % 4 == 1 then c:box(x, 0, 2, x, 0, 16, "water_source") else
			c:box(x, 0, 2, x, 0, 16, "farmland"); c:box(x, 1, 2, x, 1, 16, "wheat_1")
		end
	end
	c:set(2, 1, 1, "lamp"); c:set(16, 1, 1, "lamp"); c:set(10, 1, 17, "chest")
	return c
end)
