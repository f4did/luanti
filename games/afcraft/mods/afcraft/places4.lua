-- Great homes and a royal castle, with people in them.
local P = afcraft.presets
local make, canvas = P.make, P.canvas

local function who(x, y, z, role) return {x, y, z, "afcraft:villager_" .. role, "stay"} end
local place_at = 0
local function add(id, label, fn)
	make[id] = fn
	place_at = place_at + 1
	table.insert(P.list, place_at, {id, label}) -- the newest places come first
end
local function lamp(c, x, z) c:box(x, 1, z, x, 3, z, "pole"); c:set(x, 4, z, "lamp") end
local function palm(c, x, z)
	c:box(x, 1, z, x, 5, z, "oak_log")
	c:box(x - 2, 6, z, x + 2, 6, z, "oak_leaves"); c:box(x, 6, z - 2, x, 6, z + 2, "oak_leaves"); c:set(x, 7, z, "oak_leaves")
end
local function pool(c, x1, z1, x2, z2)
	c:box(x1 - 1, 0, z1 - 1, x2 + 1, 0, z2 + 1, "concrete_white")
	c:box(x1, -2, z1, x2, -2, z2, "concrete_cyan"); c:walls(x1 - 1, -1, z1 - 1, x2 + 1, -1, z2 + 1, "concrete_cyan")
	c:box(x1, -1, z1, x2, 0, z2, "water_source")
end
local function table_set(c, x, y, z)
	c:set(x, y, z, "table"); c:set(x - 1, y, z, "chair_oak", 3); c:set(x + 1, y, z, "chair_oak", 1)
end

---------------------------------------------------------------- the castle
add("royal_castle", "Royal Castle (huge)", function()
	local c = canvas(63, 40, 61)
	c:box(0, 0, 0, 62, 0, 60, "grass_block")
	-- moat and bridge
	for _, r in ipairs({{1, 1, 61, 3}, {1, 57, 61, 59}, {1, 4, 3, 56}, {59, 4, 61, 56}}) do c:box(r[1], 0, r[2], r[3], 0, r[4], "water_source") end
	c:box(28, 0, 0, 34, 0, 4, "oak_planks")
	-- outer wall with a walkway and battlements
	for _, t in ipairs({0, 1}) do c:walls(5 + t, 1, 5 + t, 57 - t, 7, 55 - t, "stone_brick") end
	for x = 5, 57, 2 do c:set(x, 8, 5, "stone_brick"); c:set(x, 8, 55, "stone_brick") end
	for z = 7, 53, 2 do c:set(5, 8, z, "stone_brick"); c:set(57, 8, z, "stone_brick") end
	local function tower(x, z, r, h, roof)
		c:box(x - r + 1, 1, z - r + 1, x + r - 1, h, z + r - 1, "air")
		c:walls(x - r, 1, z - r, x + r, h, z + r, "stone_brick")
		c:box(x - r, h + 1, z - r, x + r, h + 1, z + r, "polished_limestone")
		for _, y in ipairs({h - 4, h - 1}) do
			c:set(x, y, z - r, "glass_purple"); c:set(x, y, z + r, "glass_purple"); c:set(x - r, y, z, "glass_purple"); c:set(x + r, y, z, "glass_purple")
		end
		for i = 0, r do
			local k = r - i
			c:box(x - k, h + 2 + i * 2, z - k, x + k, h + 3 + i * 2, z + k, roof or "roof_purple")
		end
		c:set(x, h + 4 + r * 2, z, "lamp")
		c:set(x, h, z, "lantern")
	end
	for _, p in ipairs({{7, 7}, {55, 7}, {7, 53}, {55, 53}}) do tower(p[1], p[2], 3, 15) end
	-- gatehouse
	tower(24, 6, 3, 13, "roof_red"); tower(38, 6, 3, 13, "roof_red")
	c:box(27, 6, 5, 35, 9, 7, "stone_brick"); c:box(28, 1, 5, 34, 5, 7, "air"); c:box(28, 0, 5, 34, 0, 24, "footpath")
	for x = 28, 34, 2 do c:set(x, 10, 5, "stone_brick") end
	c:sign(27, 2, 4, "Royal Castle")
	for _, x in ipairs({27, 35}) do c:set(x, 3, 4, "lantern") end
	-- courtyard: fountain, gardens, lamps
	c:walls(28, 1, 13, 34, 1, 19, "polished_marble"); c:box(29, 1, 14, 33, 1, 18, "water_source")
	c:box(31, 1, 16, 31, 3, 16, "polished_marble"); c:set(31, 4, 16, "lantern")
	for _, p in ipairs({{24, 12}, {38, 12}, {24, 21}, {38, 21}}) do lamp(c, p[1], p[2]) end
	for x = 21, 26 do for z = 14, 19 do if (x + z) % 2 == 0 then c:set(x, 1, z, z % 4 < 2 and "red_flower" or "yellow_flower") end end end
	for x = 36, 41 do for z = 14, 19 do if (x + z) % 2 == 0 then c:set(x, 1, z, z % 4 < 2 and "yellow_flower" or "red_flower") end end end
	-- barracks on the left
	c:walls(8, 1, 12, 19, 5, 22, "brick"); c:box(8, 6, 12, 19, 6, 22, "roof_red"); c:box(9, 0, 13, 18, 0, 21, "oak_planks")
	c:box(19, 1, 16, 19, 3, 17, "air")
	for _, z in ipairs({14, 17, 20}) do c:bed(10, 1, z + 1); c:set(11, 1, z + 1, "chest") end
	table_set(c, 15, 1, 19); c:set(17, 1, 13, "furnace", 1); c:set(13, 5, 17, "lamp")
	-- kitchen garden and stable yard on the right
	c:walls(43, 1, 12, 54, 1, 22, "fence_birch"); c:box(43, 1, 16, 43, 1, 17, "air")
	c:box(44, 0, 13, 53, 0, 21, "farmland")
	for x = 44, 53 do for z = 13, 21 do
		if x % 3 == 1 then c:set(x, 0, z, "water_source") else c:set(x, 1, z, z < 17 and "carrot_4" or "wheat_4") end
	end end
	-- the keep: three floors
	local x1, x2, z1, z2, sh = 14, 48, 25, 51, 7
	c:box(x1 + 1, 0, z1 + 1, x2 - 1, 0, z2 - 1, "checker_red")
	c:walls(x1, 1, z1, x2, sh * 3, z2, "polished_limestone")
	for f = 1, 3 do
		c:box(x1 + 1, f * sh, z1 + 1, x2 - 1, f * sh, z2 - 1, f == 3 and "stone_brick" or "parquet_oak")
		c:walls(x1, f * sh, z1, x2, f * sh, z2, "stone_brick")
	end
	for f = 0, 2 do
		local y = f * sh
		for x = x1 + 3, x2 - 3, 4 do
			c:box(x, y + 3, z1, x + 1, y + 5, z1, "glass_purple"); c:box(x, y + 3, z2, x + 1, y + 5, z2, "glass_blue")
		end
		for z = z1 + 3, z2 - 4, 4 do
			c:box(x1, y + 3, z, x1, y + 5, z + 1, "glass_blue"); c:box(x2, y + 3, z, x2, y + 5, z + 1, "glass_blue")
		end
		-- two inner walls make a left wing, a middle hall and a right wing
		for _, x in ipairs({24, 38}) do
			c:box(x, y + 1, z1 + 1, x, y + sh - 1, z2 - 1, "polished_marble")
			for _, z in ipairs({31, 44}) do c:box(x, y + 1, z, x, y + 3, z + 1, "air") end
		end
		-- and each wing has two rooms
		for _, r in ipairs({{15, 23}, {39, 47}}) do
			c:box(r[1], y + 1, 38, r[2], y + sh - 1, 38, "polished_marble")
			c:box(r[1] + 3, y + 1, 38, r[1] + 4, y + 3, 38, "air")
		end
		for _, x in ipairs({19, 31, 43}) do for _, z in ipairs({31, 44}) do
			c:set(x, y + sh - 1, z, "lantern"); c:set(x, y + sh, z, "lamp")
		end end
	end
	c:box(29, 1, z1, 33, 4, z1, "air"); c:box(29, 0, z1 - 1, 33, 0, z1, "footpath")
	-- roof: battlements and four turrets
	for x = x1, x2, 2 do c:set(x, sh * 3 + 1, z1, "stone_brick"); c:set(x, sh * 3 + 1, z2, "stone_brick") end
	for z = z1 + 2, z2 - 2, 2 do c:set(x1, sh * 3 + 1, z, "stone_brick"); c:set(x2, sh * 3 + 1, z, "stone_brick") end
	for _, p in ipairs({{x1, z1}, {x2, z1}, {x1, z2}, {x2, z2}}) do tower(p[1], p[2], 2, sh * 3 + 5) end
	-- ground floor middle: the throne room
	c:box(30, 1, 27, 32, 1, 45, "carpet_red")
	c:box(27, 1, 46, 35, 1, 50, "polished_marble"); c:box(30, 2, 49, 32, 2, 50, "concrete_yellow")
	c:box(30, 3, 50, 32, 5, 50, "concrete_yellow"); c:set(31, 6, 50, "lamp")
	c:set(29, 2, 49, "sofa_red", 0); c:set(33, 2, 49, "sofa_red", 0)
	for _, x in ipairs({27, 35}) do for z = 29, 43, 7 do c:box(x, 1, z, x, sh - 1, z, "polished_granite"); c:set(x, 3, z - 1, "lantern") end end
	-- left wing: dining hall, then kitchen
	for z = 29, 34 do c:set(19, 1, z, "table"); c:set(18, 1, z, "chair_oak", 3); c:set(20, 1, z, "chair_oak", 1) end
	c:box(15, 1, 50, 23, 1, 50, "counter"); c:set(15, 1, 49, "furnace", 3); c:set(15, 1, 48, "furnace", 3); c:set(23, 1, 49, "fridge")
	c:set(15, 1, 46, "sink"); table_set(c, 19, 1, 44); c:set(22, 1, 40, "chest"); c:set(23, 1, 40, "chest")
	-- right wing: ballroom, then guest lounge
	c:box(39, 0, 26, 47, 0, 37, "checker_blue")
	for _, x in ipairs({40, 46}) do c:set(x, 1, 27, "pot_red"); c:set(x, 1, 36, "pot_red") end
	for x = 41, 45 do c:set(x, 1, 26, "bench", 2) end
	c:set(43, 1, 50, "fireplace_on"); c:box(40, 1, 46, 40, 1, 48, "sofa_blue", 3); c:box(46, 1, 46, 46, 1, 48, "sofa_blue", 1)
	c:box(42, 1, 46, 44, 1, 47, "carpet_red"); c:set(43, 1, 47, "table")
	-- first floor: the royal rooms
	local y = sh + 1
	c:box(29, y, 46, 33, y, 49, "carpet_red")
	c:bed(30, y, 49); c:bed(31, y, 49); c:set(29, y, 49, "cabinet"); c:set(33, y, 49, "chest"); c:set(36, y, 49, "tv_on")
	table_set(c, 27, y, 45); c:set(26, y, 50, "fireplace_on")
	c:box(30, y, 27, 32, y, 40, "carpet_purple"); c:box(25, y, 30, 25, y, 34, "sofa_red", 3)
	-- queen's room, princess room, royal bath and treasury
	c:bed(19, y, 36, "purple"); c:set(17, y, 36, "cabinet"); c:set(21, y, 36, "chest"); table_set(c, 19, y, 29)
	c:bed(19, y, 49, "purple"); c:set(16, y, 49, "cabinet"); c:set(22, y, 49, "pot_red"); c:box(17, y, 42, 21, y, 45, "carpet_pink")
	c:walls(40, y, 27, 46, y, 33, "polished_marble"); c:box(41, y, 28, 45, y, 32, "water_source"); c:set(47, y, 36, "sink")
	c:box(40, y, 48, 46, y + 1, 50, "concrete_yellow"); c:box(41, y, 46, 45, y, 46, "chest"); c:set(43, y + 2, 49, "lamp")
	-- second floor: map room, trophy hall, guard room and guest rooms
	y = sh * 2 + 1
	c:box(29, y, 36, 33, y, 40, "table"); for _, z in ipairs({36, 38, 40}) do c:set(28, y, z, "chair_oak", 3); c:set(34, y, z, "chair_oak", 1) end
	for x = 26, 36, 2 do c:set(x, y, 50, "polished_granite"); c:set(x, y + 1, 50, x % 4 == 2 and "concrete_yellow" or "iron_block") end
	for _, z in ipairs({28, 31, 34}) do c:bed(16, y, z + 1, "blue"); c:bed(46, y, z + 1, "green") end
	table_set(c, 19, y, 44); c:box(17, y, 50, 21, y, 50, "cabinet")
	c:bed(41, y, 49, "blue"); c:bed(45, y, 49, "blue"); table_set(c, 43, y, 42)
	-- a lift reaches all three floors and the roof
	c:set(47, sh * 3, 26, "air")
	c.lift = {x = 36, z = 27, floors = 4, sh = sh}
	c.entities = {
		who(31, 2, 48, "king"), who(29, 1, 47, "queen"), who(28, 1, 44, "guard"), who(34, 1, 44, "guard"),
		who(28, 1, 3, "guard"), who(34, 1, 3, "guard"), who(27, 1, 23, "guard"), who(35, 1, 23, "guard"),
		who(9, 8, 6, "guard"), who(52, 8, 54, "guard"), who(14, 1, 18, "guard"), who(12, 1, 15, "guard"),
		who(19, 1, 47, "chef"), who(21, 1, 37, "butler"), who(17, 1, 32, "man"), who(21, 1, 30, "woman"),
		who(43, 1, 31, "woman"), who(44, 1, 33, "man"), who(43, 1, 43, "butler"), who(19, sh + 1, 32, "queen"),
		who(31, sh + 1, 32, "guard"), who(31, sh * 2 + 1, 44, "butler"), who(52, 1, 24, "farmer"), who(26, 1, 17, "woman")}
	return c
end)

---------------------------------------------------------------- villas
-- a two floor villa whose front left corner is at ox, oz
local function villa(c, ox, oz, w, d, wall, trim)
	local x2, z2 = ox + w - 1, oz + d - 1
	c:box(ox + 1, 0, oz + 1, x2 - 1, 0, z2 - 1, "parquet_oak")
	c:walls(ox, 1, oz, x2, 9, z2, wall)
	c:box(ox + 1, 5, oz + 1, x2 - 1, 5, z2 - 1, "parquet_oak"); c:walls(ox, 5, oz, x2, 5, z2, trim)
	c:box(ox, 10, oz, x2, 10, z2, trim); c:walls(ox, 11, oz, x2, 11, z2, "fence_birch")
	for _, y in ipairs({2, 7}) do
		for x = ox + 2, x2 - 3, 4 do c:box(x, y, oz, x + 1, y + 1, oz, "glass_cyan"); c:box(x, y, z2, x + 1, y + 1, z2, "glass_cyan") end
		for z = oz + 2, z2 - 3, 4 do c:box(ox, y, z, ox, y + 1, z + 1, "glass_cyan"); c:box(x2, y, z, x2, y + 1, z + 1, "glass_cyan") end
	end
	local mid = ox + math.floor(w / 2)
	c:box(mid - 1, 1, oz, mid, 2, oz, "air"); c:door(mid - 1, 1, oz); c:door(mid, 1, oz)
	for _, y in ipairs({5, 10}) do c:set(ox + 3, y, oz + 3, "lamp"); c:set(x2 - 3, y, oz + 3, "lamp"); c:set(ox + 3, y, z2 - 3, "lamp") end
	-- lounge and kitchen below
	c:box(ox + 1, 1, z2 - 1, ox + 3, 1, z2 - 1, "sofa_blue", 0); c:set(ox + 2, 1, z2 - 3, "table"); c:set(ox + 1, 1, z2 - 2, "tv_on")
	c:box(x2 - 3, 1, z2 - 1, x2 - 1, 1, z2 - 1, "counter"); c:set(x2 - 1, 1, z2 - 2, "fridge"); c:set(x2 - 1, 1, z2 - 3, "furnace", 1)
	table_set(c, x2 - 3, 1, oz + 3)
	-- bedrooms above
	c:bed(ox + 2, 6, z2 - 1, "blue"); c:bed(ox + 3, 6, z2 - 1, "blue"); c:set(ox + 1, 6, z2 - 1, "cabinet")
	c:bed(ox + 2, 6, oz + 3, "purple"); c:set(ox + 1, 6, oz + 1, "chest"); c:set(x2 - 2, 6, oz + 2, "computer_on"); c:set(x2 - 2, 6, oz + 1, "chair_birch")
	c.lifts = c.lifts or {}
	c.lifts[#c.lifts + 1] = {x = x2 - 1, z = oz + 1, floors = 3, sh = 5}
	return mid
end

local function lifts(c)
	for _, l in ipairs(c.lifts or {}) do c.lift = l; afcraft.lift.fit(c) end
	c.lift = nil
	return c
end

add("villa_estate", "Grand Villa with Pool", function()
	local c = canvas(45, 16, 43)
	c:box(0, 0, 0, 44, 0, 42, "grass_block")
	c:walls(0, 1, 0, 44, 1, 42, "fence_birch"); c:box(19, 1, 0, 25, 1, 0, "air"); c:box(20, 0, 0, 24, 0, 22, "footpath")
	villa(c, 11, 22, 23, 17, "concrete_white", "polished_slate")
	pool(c, 26, 6, 39, 16)
	for _, z in ipairs({8, 11, 14}) do c:set(42, 1, z, "bench", 1) end
	-- garden, barbecue and garage
	c:box(5, 0, 6, 15, 0, 16, "polished_marble"); table_set(c, 8, 1, 9); table_set(c, 12, 1, 13)
	c:set(6, 1, 15, "furnace"); c:set(7, 1, 15, "counter")
	c:box(2, 0, 22, 9, 0, 32, "concrete_grey"); c:box(2, 4, 22, 9, 4, 32, "polished_slate")
	for _, p in ipairs({{2, 22}, {9, 22}, {2, 32}, {9, 32}}) do c:box(p[1], 1, p[2], p[1], 3, p[2], "pole") end
	for _, p in ipairs({{3, 3}, {41, 3}, {17, 4}, {3, 39}, {41, 39}, {41, 24}}) do palm(c, p[1], p[2]) end
	for _, p in ipairs({{18, 2}, {26, 2}, {18, 20}, {26, 20}}) do lamp(c, p[1], p[2]) end
	c:set(19, 1, 21, "home_mansion")
	c:sign(26, 1, 1, "Grand Villa")
	c.entities = {{5, 1, 26, "afcraft:sports_car"}, {36, 1, 27, "afcraft:jeep"},
		who(24, 1, 27, "butler"), who(18, 1, 30, "chef"), who(10, 1, 11, "man"), who(40, 1, 13, "woman")}
	return lifts(c)
end)

add("villa_colony", "Villa Colony (4 homes with pools)", function()
	local c = canvas(53, 16, 55)
	c:box(0, 0, 0, 52, 0, 54, "grass_block")
	c:box(23, 0, 0, 29, 0, 54, "concrete_grey"); for z = 2, 52, 5 do c:box(26, 0, z, 26, 0, z + 1, "concrete_white") end
	c.entities = {}
	for i, at in ipairs({{3, 14}, {34, 14}, {3, 41}, {34, 41}}) do
		local ox, oz = at[1], at[2]
		villa(c, ox, oz, 15, 11, ({"concrete_white", "brick", "sandstone", "concrete_yellow"})[i], "polished_slate")
		pool(c, ox + 2, oz - 9, ox + 9, oz - 4)
		c:set(ox + 12, 1, oz - 6, "bench", 1); palm(c, ox + 14, oz - 10)
		c:set(ox + 11, 1, oz - 2, "home_villa")
		c.entities[#c.entities + 1] = who(ox + 12, 1, oz - 4, i % 2 == 0 and "woman" or "man")
	end
	for _, z in ipairs({5, 22, 39, 52}) do lamp(c, 22, z); lamp(c, 30, z) end
	c.entities[#c.entities + 1] = {25, 1, 8, "afcraft:sedan"}; c.entities[#c.entities + 1] = {27, 1, 34, "afcraft:taxi"}
	return lifts(c)
end)

---------------------------------------------------------------- flats
add("flats", "Apartment Towers (16 flats to rent)", function()
	local c = canvas(41, 24, 21)
	c:box(0, 0, 0, 40, 0, 20, "grass_block"); c:box(17, 0, 0, 23, 0, 20, "footpath")
	c.lifts = {}
	for i, ox in ipairs({1, 24}) do
		local x2 = ox + 15
		local wall = i == 1 and "brick" or "concrete_white"
		c:walls(ox, 1, 5, x2, 19, 18, wall)
		c:box(ox + 1, 0, 6, x2 - 1, 0, 17, "polished_marble")
		for f = 0, 3 do
			local y = f * 5
			c:box(ox + 1, y + 5, 6, x2 - 1, y + 5, 17, "parquet_oak"); c:walls(ox, y + 5, 5, x2, y + 5, 18, "polished_slate")
			-- a flat on each side of a middle passage
			for s, side in ipairs({{ox + 1, ox + 5, ox + 6}, {ox + 10, x2 - 1, ox + 9}}) do
				local a, b, wx = side[1], side[2], side[3]
				c:box(wx, y + 1, 6, wx, y + 4, 17, "polished_limestone")
				c:box(wx, y + 1, 8, wx, y + 3, 9, "air")
				c:box(a + 1, y + 2, 5, a + 3, y + 3, 5, "glass_cyan"); c:box(a + 1, y + 2, 18, a + 3, y + 3, 18, "glass_cyan")
				local edge = s == 1 and a or b
				c:bed(edge, y + 1, 17, f % 2 == 0 and "blue" or "purple")
				c:set(a + 2, y + 1, 14, "table"); c:set(a + 2, y + 1, 13, "chair_birch")
				c:set(s == 1 and b or a, y + 1, 17, "fridge"); c:set(s == 1 and b - 1 or a + 1, y + 1, 17, "counter")
				c:set(edge, y + 1, 12, "sofa_red", s == 1 and 3 or 1); c:set(edge, y + 1, 10, "cabinet")
				c:set(a + 2, y + 5, 11, "lamp")
				c:set(s == 1 and b or a, y + 1, 10, "home_flat")
			end
		end
		c:walls(ox, 21, 5, x2, 21, 18, "fence_birch")
		c:box(ox + 7, 1, 5, ox + 8, 3, 5, "air"); c:door(ox + 7, 1, 5); c:door(ox + 8, 1, 5)
		c.lifts[#c.lifts + 1] = {x = ox + 7, z = 16, floors = 5, sh = 5}
	end
	for _, z in ipairs({2, 10, 18}) do lamp(c, 18, z); lamp(c, 22, z) end
	palm(c, 3, 2); palm(c, 37, 2)
	c.entities = {who(20, 1, 3, "man"), who(19, 1, 12, "woman"), {20, 1, 8, "afcraft:sedan"}}
	return lifts(c)
end)
