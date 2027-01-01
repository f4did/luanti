-- A great airport, modern buildings and old village houses (0.19).
local P, S = afcraft.presets, afcraft.sounds
local make, canvas = P.make, P.canvas

for _, b in ipairs({{"thatch", "Thatch", S.leaves, {choppy = 3, oddly_breakable_by_hand = 3}}, {"mud_wall", "Mud Wall", S.sand, {crumbly = 2, cracky = 3}},
	{"timber", "Old Timber", S.wood, {choppy = 2}}, {"lime_plaster", "Lime Plaster", S.stone, {cracky = 3}}, {"clay_tile", "Clay Roof Tiles", S.stone, {cracky = 3}}}) do
	core.register_node("afcraft:" .. b[1], {description = b[2], af_cat = "build", tiles = {"af_" .. b[1] .. ".png"}, sounds = b[3], groups = b[4]})
end
core.register_craft({output = "afcraft:thatch 4", recipe = {{"afcraft:wheat", "afcraft:wheat"}, {"afcraft:wheat", "afcraft:wheat"}}})
core.register_craft({output = "afcraft:mud_wall 4", recipe = {{"afcraft:dirt", "afcraft:sand"}, {"afcraft:sand", "afcraft:dirt"}}})
core.register_craft({output = "afcraft:timber 4", recipe = {{"afcraft:oak_log"}, {"afcraft:oak_log"}}})
core.register_craft({type = "shapeless", output = "afcraft:lime_plaster 4", recipe = {"afcraft:stone", "afcraft:sand"}})
core.register_craft({type = "shapeless", output = "afcraft:clay_tile 4", recipe = {"afcraft:brick", "afcraft:clay"}})

local function who(x, y, z, role) return {x, y, z, "afcraft:villager_" .. role, "stay"} end
local place_at = 0
local function add(id, label, fn)
	make[id] = fn
	place_at = place_at + 1
	table.insert(P.list, place_at, {id, label}) -- the newest places come first
end
local function lamp(c, x, z) c:box(x, 1, z, x, 3, z, "pole"); c:set(x, 4, z, "lamp") end
local function grass(c) c:box(0, 0, 0, c.w - 1, 0, c.d - 1, "grass_block") end
local function tree(c, x, z)
	c:box(x, 1, z, x, 4, z, "oak_log"); c:box(x - 2, 4, z - 2, x + 2, 5, z + 2, "oak_leaves"); c:box(x - 1, 6, z - 1, x + 1, 6, z + 1, "oak_leaves")
	c:box(x, 4, z, x, 5, z, "oak_log")
end
local function table_set(c, x, y, z)
	c:set(x, y, z, "table"); c:set(x - 1, y, z, "chair_oak", 3); c:set(x + 1, y, z, "chair_oak", 1)
end
-- a pointed roof over x1..x2, z1..z2 starting at height y
local function gable(c, x1, z1, x2, z2, y, name, wall)
	local i = 0
	while z1 - 1 + i <= z2 + 1 - i do
		local a, b = z1 - 1 + i, z2 + 1 - i
		c:box(x1 - 1, y + i, a, x2 + 1, y + i, a, name); c:box(x1 - 1, y + i, b, x2 + 1, y + i, b, name)
		if b - a > 1 then c:box(x1, y + i, a + 1, x1, y + i, b - 1, wall); c:box(x2, y + i, a + 1, x2, y + i, b - 1, wall) end
		i = i + 1
	end
end
-- a one room house: walls, corner posts, door in the front, small windows, pointed roof
local function cottage(c, ox, oz, w, d, wall, roof, post)
	local x2, z2 = ox + w - 1, oz + d - 1
	c:box(ox, 0, oz, x2, 0, z2, "oak_planks")
	c:walls(ox, 1, oz, x2, 4, z2, wall)
	if post then for _, p in ipairs({{ox, oz}, {x2, oz}, {ox, z2}, {x2, z2}}) do c:box(p[1], 1, p[2], p[1], 4, p[2], post) end end
	local mid = ox + math.floor(w / 2)
	c:door(mid, 1, oz)
	for _, x in ipairs({ox + 2, x2 - 2}) do c:set(x, 2, oz, "glass"); c:set(x, 2, z2, "glass") end
	c:set(ox, 2, oz + math.floor(d / 2), "glass"); c:set(x2, 2, oz + math.floor(d / 2), "glass")
	gable(c, ox, oz, x2, z2, 5, roof, wall)
	c:set(mid, 4, oz + math.floor(d / 2), "lantern")
	c:bed(ox + 1, 1, z2 - 1); c:set(x2 - 1, 1, z2 - 1, "chest"); table_set(c, x2 - 2, 1, oz + 2); c:set(ox + 1, 1, oz + 2, "furnace", 3)
	return mid
end

---------------------------------------------------------------- the airport
add("great_airport", "Great Airport (huge, working)", function()
	local c = canvas(101, 22, 71)
	grass(c)
	-- runway with lights and markings, and the apron in front of it
	c:box(0, 0, 48, 100, 0, 66, "concrete_black")
	c:box(0, 0, 48, 100, 0, 48, "concrete_white"); c:box(0, 0, 66, 100, 0, 66, "concrete_white")
	for x = 4, 96, 8 do c:box(x, 0, 57, x + 3, 0, 57, "concrete_white") end
	for _, x in ipairs({3, 6, 94, 97}) do for z = 51, 63, 3 do c:box(x - 1, 0, z, x, 0, z, "concrete_white") end end
	for x = 2, 98, 6 do c:set(x, 0, 47, "runway_light"); c:set(x, 0, 67, "runway_light") end
	c:box(2, 0, 28, 98, 0, 47, "concrete_grey")
	for x = 12, 92, 20 do c:box(x, 0, 32, x, 0, 47, "concrete_yellow") end
	-- terminal: a long glass hall
	local x1, x2, z1, z2 = 20, 72, 6, 26
	c:box(x1, 0, z1, x2, 0, z2, "polished_marble")
	c:walls(x1, 1, z1, x2, 7, z2, "concrete_white")
	c:box(x1 + 2, 2, z1, x2 - 2, 5, z1, "glass_cyan"); c:box(x1 + 2, 2, z2, x2 - 2, 5, z2, "glass_cyan")
	for x = x1 + 2, x2, 8 do c:box(x, 1, z1, x, 6, z1, "iron_block"); c:box(x, 1, z2, x, 6, z2, "iron_block") end
	c:box(x1 - 1, 8, z1 - 1, x2 + 1, 8, z2 + 1, "polished_slate")
	for x = x1 + 4, x2 - 4, 6 do for _, z in ipairs({11, 16, 21}) do c:set(x, 8, z, "lamp") end end
	for _, x in ipairs({34, 46, 58}) do
		c:box(x, 1, z1, x + 1, 3, z1, "air"); c:box(x, 1, z2, x + 1, 3, z2, "air")
	end
	c:sign(x1 + 1, 3, z1 - 1, "AFCRAFT International Airport")
	-- check-in desks, flight desks, waiting seats, shops
	for x = 24, 40, 4 do
		c:box(x, 1, 20, x + 1, 1, 20, "counter"); c:set(x + 2, 1, 20, "cash_register")
		c:set(x, 1, 22, "computer_on", 2)
	end
	for _, x in ipairs({44, 48}) do c:set(x, 1, 18, "flight_desk") end
	c:sign(x2 - 1, 3, z2 - 1, "Tap a blue flight desk to fly")
	for x = 24, 40, 5 do for _, z in ipairs({10, 13}) do
		for i = 0, 2 do c:set(x + i, 1, z, "chair_birch", z == 10 and 0 or 2) end
	end end
	c:box(62, 1, 9, 68, 1, 9, "counter"); c:set(62, 1, 8, "vending_machine"); c:set(68, 1, 8, "fridge")
	table_set(c, 55, 1, 11); table_set(c, 55, 1, 15); table_set(c, 61, 1, 15); table_set(c, 67, 1, 15)
	c:box(70, 1, 20, 70, 1, 24, "vending_machine", 1)
	for _, p in ipairs({{22, 8}, {70, 8}, {22, 24}, {51, 8}, {51, 24}}) do c:set(p[1], 1, p[2], "pot_red") end
	-- control tower
	c:walls(82, 1, 10, 88, 15, 16, "concrete_white")
	for y = 4, 12, 4 do c:box(85, y, 10, 85, y + 1, 10, "glass_blue"); c:box(85, y, 16, 85, y + 1, 16, "glass_blue") end
	c:door(83, 1, 10)
	c:box(80, 16, 8, 90, 16, 18, "polished_slate"); c:walls(80, 17, 8, 90, 19, 18, "glass_cyan"); c:box(79, 20, 7, 91, 20, 19, "polished_slate")
	c:box(81, 17, 17, 89, 17, 17, "computer_on", 2); c:set(85, 20, 13, "lamp"); c:box(85, 21, 13, 85, 21, 13, "pole"); c:set(85, 22, 13, "lamp")
	-- hangar, open towards the runway
	c:box(1, 0, 8, 17, 0, 27, "concrete_grey")
	c:walls(1, 1, 8, 17, 9, 27, "iron_block"); c:box(2, 1, 27, 16, 8, 27, "air"); c:box(1, 10, 8, 17, 10, 27, "concrete_grey")
	for _, z in ipairs({13, 21}) do c:set(5, 10, z, "lamp"); c:set(13, 10, z, "lamp") end
	c:set(2, 1, 9, "chest"); c:set(3, 1, 9, "fuel_pump")
	-- road, car park, lamps and trees in front
	c:box(0, 0, 0, 100, 0, 3, "concrete_black"); for x = 2, 96, 6 do c:box(x, 0, 2, x + 2, 0, 2, "concrete_yellow") end
	for x = 18, 74, 14 do lamp(c, x, 4) end
	for _, x in ipairs({4, 10, 94, 98}) do tree(c, x, 6) end
	for x = 16, 96, 20 do lamp(c, x, 45) end
	c.entities = {
		who(45, 1, 22, "pilot"), who(47, 1, 16, "air_hostess"), who(42, 1, 16, "air_hostess"), who(53, 1, 23, "steward"),
		who(24, 1, 21, "air_hostess"), who(32, 1, 21, "steward"), who(65, 1, 8, "chef"), who(36, 1, 7, "police"), who(59, 1, 7, "guard"),
		who(26, 1, 11, "man"), who(31, 1, 12, "grandma"), who(38, 1, 15, "girl"), who(58, 1, 20, "woman"), who(64, 1, 22, "boy"),
		who(85, 17, 13, "pilot"), who(28, 1, 36, "pilot"), who(30, 1, 36, "air_hostess"), who(50, 1, 34, "ground_crew"),
		who(70, 1, 36, "ground_crew"), who(9, 1, 24, "engineer"), who(12, 1, 20, "ground_crew"),
		{20, 1, 40, "afcraft:airliner"}, {42, 1, 38, "afcraft:airliner"}, {62, 1, 38, "afcraft:private_jet"}, {76, 1, 38, "afcraft:prop_plane"},
		{86, 1, 38, "afcraft:helicopter"}, {94, 1, 38, "afcraft:biplane"}, {9, 1, 15, "afcraft:fighter_jet"},
		{6, 1, 57, "afcraft:private_jet"}, {94, 1, 33, "afcraft:balloon"}, {56, 1, 2, "afcraft:taxi"}, {30, 1, 2, "afcraft:bus"}}
	return c
end)

---------------------------------------------------------------- modern buildings
local function tower(c, x1, z1, x2, z2, floors, glass, trim)
	local sh = 5
	for f = 0, floors - 1 do
		local y = f * sh
		c:box(x1, y, z1, x2, y, z2, "polished_marble")
		c:walls(x1, y + 1, z1, x2, y + sh - 1, z2, glass)
		c:walls(x1, y + sh, z1, x2, y + sh, z2, trim)
		for _, p in ipairs({{x1, z1}, {x2, z1}, {x1, z2}, {x2, z2}}) do c:box(p[1], y + 1, p[2], p[1], y + sh, p[2], trim) end
		c:set(x1 + 3, y + sh, z1 + 3, "lamp"); c:set(x2 - 3, y + sh, z2 - 3, "lamp")
		table_set(c, x1 + 4, y + 1, z2 - 3); c:set(x1 + 4, y + 1, z2 - 2, "computer_on"); c:set(x1 + 1, y + 1, z1 + 2, "pot_red")
		c:box(x1 + 1, y + 1, z1 + 4, x1 + 1, y + 1, z1 + 6, "sofa_blue", 3)
	end
	c:box(x1, floors * sh, z1, x2, floors * sh, z2, "polished_slate")
	local mid = math.floor((x1 + x2) / 2)
	c:box(mid - 1, 1, z1, mid + 1, 3, z1, "air")
	return mid
end

add("glass_tower", "Glass Skyscraper (with lift)", function()
	local c = canvas(19, 48, 19)
	local mid = tower(c, 2, 3, 16, 16, 8, "glass_blue", "concrete_white")
	c:box(mid, 41, 9, mid, 46, 9, "pole"); c:set(mid, 47, 9, "lamp")
	c.lift = {x = 14, z = 5, floors = 9, sh = 5}; afcraft.lift.fit(c); c.lift = nil
	c.entities = {who(mid, 1, 7, "guard"), who(6, 1, 10, "woman"), who(8, 6, 10, "engineer"), who(8, 11, 10, "scientist"), who(8, 16, 10, "man")}
	return c
end)

add("twin_towers", "Twin Towers with Sky Bridge", function()
	local c = canvas(35, 38, 17)
	tower(c, 2, 3, 13, 14, 7, "glass_cyan", "polished_slate")
	tower(c, 21, 3, 32, 14, 7, "glass_cyan", "polished_slate")
	c:box(13, 20, 7, 21, 20, 10, "polished_marble"); c:walls(13, 21, 7, 21, 23, 10, "glass")
	c:box(13, 21, 8, 13, 22, 9, "air"); c:box(21, 21, 8, 21, 22, 9, "air"); c:box(13, 24, 7, 21, 24, 10, "polished_slate")
	for _, x in ipairs({11, 30}) do c.lift = {x = x, z = 5, floors = 8, sh = 5}; afcraft.lift.fit(c) end
	c.lift = nil
	c.entities = {who(7, 1, 8, "guard"), who(26, 1, 8, "woman"), who(17, 21, 8, "girl")}
	return c
end)

add("sky_house", "Modern Cliff House", function()
	local c = canvas(27, 14, 23)
	grass(c)
	c:box(4, 0, 6, 22, 0, 19, "parquet_oak")
	c:walls(4, 1, 8, 16, 4, 19, "concrete_white"); c:box(6, 1, 8, 14, 3, 8, "glass_cyan"); c:box(9, 1, 8, 10, 2, 8, "air")
	c:box(3, 5, 7, 17, 5, 20, "concrete_grey")
	c:box(9, 6, 4, 23, 6, 16, "parquet_oak"); c:walls(9, 7, 4, 23, 9, 16, "concrete_white")
	c:box(11, 7, 4, 21, 8, 4, "glass_blue"); c:box(23, 7, 6, 23, 8, 14, "glass_blue"); c:box(8, 10, 3, 24, 10, 17, "concrete_grey")
	c:box(22, 1, 5, 22, 5, 5, "iron_block"); c:box(12, 10, 10, 13, 10, 11, "lamp"); c:box(8, 5, 12, 9, 5, 13, "lamp")
	c:box(5, 1, 18, 8, 1, 18, "sofa_red", 0); c:set(6, 1, 16, "table"); c:set(5, 1, 17, "tv_on")
	c:box(13, 1, 18, 15, 1, 18, "counter"); c:set(15, 1, 17, "fridge"); table_set(c, 13, 1, 12)
	c:bed(20, 7, 15, "blue"); c:bed(21, 7, 15, "blue"); c:set(19, 7, 15, "cabinet"); table_set(c, 12, 7, 6); c:set(22, 7, 5, "pot_red")
	c.lift = {x = 14, z = 14, floors = 2, sh = 6}; afcraft.lift.fit(c); c.lift = nil
	c:box(19, -1, 1, 25, -1, 4, "concrete_cyan"); c:box(19, 0, 1, 25, 0, 4, "water_source")
	for _, x in ipairs({2, 25}) do tree(c, x, 20) end
	c.entities = {who(10, 1, 13, "woman"), who(16, 7, 9, "man"), who(18, 1, 7, "gardener"), {2, 1, 3, "afcraft:sports_car"}}
	return c
end)

add("car_showroom", "Car and Plane Showroom", function()
	local c = canvas(37, 9, 21)
	c:box(0, 0, 0, 36, 0, 20, "polished_marble")
	c:walls(1, 1, 3, 35, 6, 19, "concrete_black"); c:box(3, 1, 3, 33, 4, 3, "glass"); c:box(16, 1, 3, 20, 3, 3, "air")
	c:box(0, 7, 2, 36, 7, 20, "concrete_white")
	for x = 5, 31, 6 do for _, z in ipairs({7, 13}) do c:set(x, 7, z, "lamp") end end
	c:box(29, 1, 16, 32, 1, 16, "counter"); c:set(33, 1, 16, "cash_register"); c:sign(2, 3, 2, "Showroom")
	c.entities = {{6, 1, 8, "afcraft:sports_car"}, {12, 1, 8, "afcraft:jeep"}, {24, 1, 8, "afcraft:sedan"}, {30, 1, 8, "afcraft:truck"},
		{8, 1, 15, "afcraft:paper_plane"}, {18, 1, 15, "afcraft:ufo"}, {26, 1, 13, "afcraft:rocket_plane"},
		who(31, 1, 17, "shopkeeper"), who(15, 1, 10, "man")}
	return c
end)

add("coffee_shop", "Modern Coffee Shop", function()
	local c = canvas(19, 8, 17)
	c:box(0, 0, 0, 18, 0, 16, "footpath"); c:box(2, 0, 6, 16, 0, 15, "parquet_oak")
	c:walls(2, 1, 6, 16, 4, 15, "terracotta"); c:box(3, 1, 6, 15, 3, 6, "glass"); c:box(8, 1, 6, 10, 3, 6, "air")
	c:box(1, 5, 5, 17, 5, 16, "concrete_black"); c:box(2, 4, 4, 16, 4, 5, "fabric_red"); c:sign(3, 2, 5, "Coffee and Cake")
	c:box(4, 1, 13, 12, 1, 13, "counter"); c:set(13, 1, 13, "cash_register"); c:set(15, 1, 14, "fridge"); c:set(14, 1, 14, "vending_machine")
	for _, x in ipairs({5, 13}) do table_set(c, x, 1, 9); table_set(c, x, 1, 2); c:set(x, 5, 10, "lamp") end
	c:set(2, 1, 2, "pot_red"); c:set(16, 1, 2, "pot_red"); lamp(c, 9, 1)
	c.entities = {who(9, 1, 14, "chef"), who(6, 1, 11, "singer"), who(12, 1, 8, "painter"), who(15, 1, 3, "girl")}
	return c
end)

add("eco_house", "Green Roof Eco House", function()
	local c = canvas(19, 10, 17)
	grass(c)
	c:box(3, 0, 5, 15, 0, 13, "parquet_oak"); c:walls(3, 1, 5, 15, 4, 13, "oak_planks")
	c:box(5, 1, 5, 13, 3, 5, "glass_green"); c:box(8, 1, 5, 9, 2, 5, "air"); c:door(8, 1, 5); c:door(9, 1, 5)
	c:box(2, 5, 4, 16, 5, 14, "grass_block"); c:walls(2, 6, 4, 16, 6, 14, "hedge")
	c:set(6, 6, 9, "yellow_flower"); c:set(11, 6, 8, "red_flower"); c:set(9, 6, 11, "red_flower"); c:set(13, 6, 11, "yellow_flower")
	c:set(9, 4, 9, "lantern")
	c:bed(5, 1, 12, "green"); c:set(4, 1, 12, "cabinet"); table_set(c, 11, 1, 8); c:box(12, 1, 12, 14, 1, 12, "counter"); c:set(14, 1, 11, "fridge")
	for _, x in ipairs({1, 17}) do tree(c, x, 14) end
	c.entities = {who(9, 1, 3, "gardener")}
	return c
end)

---------------------------------------------------------------- old village houses
add("thatch_cottage", "Old Village: Thatched Cottage", function()
	local c = canvas(15, 12, 13); grass(c)
	local mid = cottage(c, 3, 3, 9, 7, "lime_plaster", "thatch", "timber")
	c:box(mid, 0, 0, mid, 0, 2, "footpath")
	for x = 2, 5 do c:set(x, 1, 1, x % 2 == 0 and "red_flower" or "yellow_flower") end
	c.entities = {who(mid + 1, 1, 2, "grandma")}
	return c
end)

add("mud_hut", "Old Village: Mud House", function()
	local c = canvas(15, 12, 14); c:box(0, 0, 0, 14, 0, 13, "dirt")
	cottage(c, 3, 4, 9, 7, "mud_wall", "thatch")
	c:box(2, 1, 2, 12, 1, 2, "fence_birch"); c:box(6, 1, 2, 8, 1, 2, "air")
	c:set(2, 1, 5, "clay"); c:set(12, 1, 5, "furnace", 1); table_set(c, 11, 1, 3)
	c.entities = {who(5, 1, 3, "grandpa"), who(9, 1, 3, "woman")}
	return c
end)

add("stone_cottage", "Old Village: Stone House with Chimney", function()
	local c = canvas(17, 14, 13); grass(c)
	cottage(c, 3, 3, 11, 7, "cobblestone", "clay_tile", "timber")
	c:box(12, 1, 8, 12, 12, 8, "brick"); c:set(11, 1, 8, "fireplace_on")
	c.entities = {who(8, 1, 1, "man")}
	return c
end)

add("timber_house", "Old Village: Two Floor Timber House", function()
	local c = canvas(17, 16, 14); grass(c)
	c:box(3, 0, 3, 13, 0, 10, "oak_planks")
	c:walls(3, 1, 3, 13, 4, 10, "cobblestone"); c:door(8, 1, 3)
	c:box(3, 5, 3, 13, 5, 10, "oak_planks"); c:walls(3, 5, 3, 13, 9, 10, "lime_plaster")
	for _, x in ipairs({3, 6, 10, 13}) do c:box(x, 5, 3, x, 9, 3, "timber"); c:box(x, 5, 10, x, 9, 10, "timber") end
	for _, x in ipairs({5, 11}) do c:set(x, 2, 3, "glass"); c:box(x - 1, 7, 3, x - 1, 7, 3, "glass"); c:set(x + 1, 7, 3, "glass") end
	c:box(3, 9, 3, 13, 9, 3, "timber"); c:box(3, 9, 10, 13, 9, 10, "timber")
	gable(c, 3, 3, 13, 10, 10, "clay_tile", "lime_plaster")
	for y = 1, 5 do c:set(12, y, 9, "ladder", 4) end
	c:set(8, 4, 6, "lantern"); c:set(8, 9, 6, "lantern")
	table_set(c, 6, 1, 7); c:set(4, 1, 9, "furnace", 3); c:set(5, 1, 9, "chest")
	c:bed(5, 6, 9); c:bed(7, 6, 9); c:set(4, 6, 9, "cabinet"); table_set(c, 10, 6, 5)
	c.entities = {who(6, 1, 5, "grandma"), who(9, 6, 7, "boy")}
	return c
end)

local function windmill_into(c, ox, oz)
	c:walls(ox, 1, oz, ox + 6, 10, oz + 6, "cobblestone"); c:door(ox + 3, 1, oz)
	c:walls(ox, 11, oz, ox + 6, 13, oz + 6, "oak_planks")
	gable(c, ox, oz, ox + 6, oz + 6, 14, "clay_tile", "oak_planks")
	-- four sails in front
	local hx, hy = ox + 3, 11
	for i = 1, 6 do
		for _, s in ipairs({{1, 1}, {1, -1}, {-1, 1}, {-1, -1}}) do
			c:set(hx + s[1] * i, hy + s[2] * i, oz - 1, "timber")
			if i > 2 then c:set(hx + s[1] * i - s[1], hy + s[2] * i, oz - 1, "fabric_white") end
		end
	end
	c:set(hx, hy, oz - 1, "iron_block")
	c:set(ox + 1, 1, oz + 5, "chest"); c:set(ox + 5, 1, oz + 5, "furnace", 1); c:set(ox + 3, 9, oz + 3, "lantern")
end
add("windmill", "Old Village: Windmill", function()
	local c = canvas(17, 20, 13); grass(c)
	windmill_into(c, 5, 4)
	c.entities = {who(7, 1, 2, "farmer")}
	return c
end)

local function well(c, x, z)
	c:box(x - 2, 0, z - 2, x + 2, 0, z + 2, "cobblestone")
	c:walls(x - 1, 1, z - 1, x + 1, 1, z + 1, "mossy_cobblestone")
	c:set(x, -1, z, "water_source"); c:set(x, 0, z, "water_source")
	for _, dx in ipairs({-1, 1}) do c:box(x + dx, 2, z, x + dx, 3, z, "fence_birch") end
	c:box(x - 2, 4, z - 1, x + 2, 4, z + 1, "clay_tile")
end

add("old_village", "Old Village (whole)", function()
	local c = canvas(61, 20, 53)
	grass(c)
	c:box(28, 0, 0, 32, 0, 52, "footpath"); c:box(0, 0, 23, 60, 0, 27, "footpath")
	well(c, 30, 25)
	cottage(c, 6, 5, 9, 7, "lime_plaster", "thatch", "timber")
	cottage(c, 17, 7, 9, 7, "mud_wall", "thatch")
	cottage(c, 36, 6, 11, 7, "cobblestone", "clay_tile", "timber")
	cottage(c, 6, 33, 9, 7, "mud_wall", "thatch")
	cottage(c, 18, 36, 9, 7, "lime_plaster", "clay_tile", "timber")
	cottage(c, 35, 32, 9, 7, "oak_planks", "thatch", "oak_log")
	windmill_into(c, 49, 8)
	-- tea stall, fields, cattle pen
	c:box(35, 1, 20, 39, 1, 20, "counter"); for _, x in ipairs({34, 40}) do c:box(x, 1, 19, x, 3, 19, "fence_birch") end
	c:box(34, 4, 18, 40, 4, 22, "thatch"); c:sign(34, 2, 18, "Tea Stall"); table_set(c, 44, 1, 21)
	c:box(47, 0, 31, 58, 0, 49, "farmland")
	for x = 47, 58 do for z = 31, 49 do
		if x % 3 == 2 then c:set(x, 0, z, "water_source") else c:set(x, 1, z, z < 41 and "wheat_4" or "carrot_4") end
	end end
	c:walls(31, 1, 43, 43, 1, 50, "fence_birch"); c:box(36, 1, 43, 38, 1, 43, "air")
	for _, p in ipairs({{3, 18}, {13, 19}, {3, 46}, {14, 48}, {57, 20}, {23, 19}}) do tree(c, p[1], p[2]) end
	for _, p in ipairs({{26, 12}, {34, 14}, {26, 40}, {34, 29}, {12, 28}, {48, 22}}) do lamp(c, p[1], p[2]) end
	c.entities = {who(37, 1, 21, "shopkeeper"), who(30, 1, 22, "woman"), who(32, 1, 28, "boy"), who(27, 1, 28, "girl"),
		who(10, 1, 16, "grandma"), who(43, 1, 22, "grandpa"), who(52, 1, 29, "farmer"), who(45, 1, 40, "farmer"),
		who(22, 1, 30, "mason"), who(11, 1, 30, "gardener")}
	for _, a in ipairs({{34, 46, "clucker"}, {40, 47, "woolly"}, {37, 48, "woolly"}}) do
		c.entities[#c.entities + 1] = {a[1], 1, a[2], "afcraft:" .. a[3]}
	end
	return c
end)
