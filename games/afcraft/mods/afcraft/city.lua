-- Streets, traffic lights and city things, twelve more places, and people to fill them.
local S, node = afcraft.sounds, afcraft.node
local P = afcraft.presets
local make, canvas, block = P.make, P.canvas, P.block
local I = "afcraft:iron_ingot"
local function add(id, label, fn) make[id] = fn; table.insert(P.list, {id, label}) end
local function say(player, text) core.chat_send_player(player:get_player_name(), text) end

---------------------------------------------------------------- streets
local function road(name, desc, top, recipe_extra)
	node(name, desc, "build", {tiles = {top, "af_road.png", "af_road.png"}, paramtype2 = "facedir", groups = {stone = 2}, sounds = S.stone})
	core.register_craft({output = "afcraft:" .. name .. " 8", recipe = {{"afcraft:gravel", "afcraft:gravel"}, {"afcraft:coal", recipe_extra}}})
end
road("road", "Road", "af_road.png", "afcraft:gravel")
road("road_line", "Road with Centre Line", "af_road_line.png", "afcraft:sand")
road("road_zebra", "Zebra Crossing", "af_road_zebra.png", "afcraft:snow")
node("footpath", "Footpath Tile", "build", {tiles = {"af_footpath.png"}, groups = {stone = 2}, sounds = S.stone})
core.register_craft({output = "afcraft:footpath 4", recipe = {{"afcraft:stone", "afcraft:stone"}}})
node("hedge", "Hedge", "nature", {tiles = {"af_hedge.png"}, groups = {leaves = 3}, sounds = S.leaves})

local function thin(boxes, def) def.drawtype, def.paramtype, def.node_box = "nodebox", "light", {type = "fixed", fixed = boxes} return def end
node("pole", "Iron Pole", "build", thin({{-0.08, -0.5, -0.08, 0.08, 0.5, 0.08}}, {tiles = {"af_pole.png"}, groups = {stone = 2}, sounds = S.metal}))
core.register_craft({output = "afcraft:pole 4", recipe = {{I}, {I}}})
local LIGHTS = {"red", "green", "yellow"}
for i, colour in ipairs(LIGHTS) do
	node("signal_" .. colour, "Traffic Light", "home", thin({{-0.22, -0.5, -0.22, 0.22, 0.5, 0.22}},
		{tiles = {"af_pole.png", "af_pole.png", "af_signal_" .. colour .. ".png"}, light_source = 6,
		groups = {stone = 2, afsignal = 1, not_in_creative_inventory = i > 1 and 1 or nil}, sounds = S.metal, drop = "afcraft:signal_red"}))
end
core.register_craft({output = "afcraft:signal_red", recipe = {{I, "afcraft:dye_red", I}, {I, "afcraft:torch", I}}})
core.register_abm({label = "traffic lights", nodenames = {"group:afsignal"}, interval = 2, chance = 1, action = function(pos, n)
	-- red, green, then a short amber
	local t = core.get_gametime() % 18
	local want = "afcraft:signal_" .. (t < 8 and "red" or (t < 15 and "green" or "yellow"))
	if n.name ~= want then core.swap_node(pos, {name = want}) end
end})

---------------------------------------------------------------- city things
node("bars", "Iron Bars", "build", thin({{-0.5, -0.5, -0.04, 0.5, 0.5, 0.04}}, {tiles = {"af_bars.png"}, use_texture_alpha = "clip",
	paramtype2 = "facedir", groups = {stone = 2}, sounds = S.metal}))
core.register_craft({output = "afcraft:bars 6", recipe = {{I, I, I}, {I, I, I}}})
node("medical_sign", "Medical Sign", "home", {tiles = {"af_medical.png"}, groups = {stone = 2}, sounds = S.stone})
node("cash_register", "Cash Register", "home", thin({{-0.32, -0.5, -0.25, 0.32, -0.15, 0.25}, {-0.2, -0.15, 0, 0.2, 0.12, 0.2}},
	{tiles = {"af_register.png"}, paramtype2 = "facedir", groups = {stone = 2}, sounds = S.metal}))
node("treadmill", "Treadmill", "home", thin({{-0.35, -0.5, -0.5, 0.35, -0.3, 0.5}, {-0.35, -0.3, 0.38, -0.28, 0.45, 0.46},
	{0.28, -0.3, 0.38, 0.35, 0.45, 0.46}, {-0.35, 0.3, 0.36, 0.35, 0.45, 0.48}},
	{tiles = {"af_belt.png", "af_pole.png"}, paramtype2 = "facedir", groups = {stone = 2}, sounds = S.metal}))
node("bench", "Park Bench", "home", thin({{-0.5, -0.16, -0.3, 0.5, -0.06, 0.2}, {-0.5, -0.06, 0.2, 0.5, 0.4, 0.3},
	{-0.44, -0.5, -0.26, -0.34, -0.16, 0.2}, {0.34, -0.5, -0.26, 0.44, -0.16, 0.2}},
	{tiles = {"af_oak_planks.png"}, paramtype2 = "facedir", groups = {wood = 2}, sounds = S.wood,
	on_rightclick = function(pos, n, player, stack) afcraft.furniture.sit(pos, n, player, -0.06) return stack end}))
core.register_craft({output = "afcraft:bench", recipe = {{"group:planks", "group:planks", "group:planks"}, {"afcraft:stick", "", "afcraft:stick"}}})
local function buy_from(item, price)
	return function(pos, n, player, stack)
		if not (player and player:is_player()) then return stack end
		local ok, why = afcraft.people.spend(player, price, item)
		say(player, ok and "Enjoy!" or why)
		return stack
	end
end
node("vending_machine", "Vending Machine", "home", {tiles = {"af_fridge_side.png", "af_fridge_side.png", "af_fridge_side.png",
	"af_fridge_side.png", "af_fridge_side.png", "af_vending.png"}, paramtype2 = "facedir", groups = {stone = 2}, sounds = S.metal,
	on_rightclick = buy_from("afcraft:flask_full", 3)})
node("fuel_pump", "Fuel Pump", "home", thin({{-0.3, -0.5, -0.2, 0.3, 0.5, 0.2}}, {tiles = {"af_pole.png", "af_pole.png", "af_pole.png",
	"af_pole.png", "af_fuel.png", "af_fuel.png"}, paramtype2 = "facedir", groups = {stone = 2}, sounds = S.metal,
	on_rightclick = function(pos, n, player, stack) if player and player:is_player() then say(player, "Fuel Pump: your vehicles run free in AFCRAFT!") end return stack end}))
for _, c in ipairs({{"red", "Red"}, {"blue", "Blue"}, {"green", "Green"}, {"grey", "Grey"}, {"orange", "Orange"}, {"purple", "Purple"}}) do
	node("roof_" .. c[1], c[2] .. " Roof Tiles", "colour", {tiles = {"af_roof_" .. c[1] .. ".png"}, groups = {stone = 2}, sounds = S.stone})
	core.register_craft({output = "afcraft:roof_" .. c[1] .. " 8", recipe = {{"afcraft:brick", "afcraft:dye_" .. c[1]}}})
end

---------------------------------------------------------------- twelve more places
local function seats_row(c, x1, x2, y, z, name, p2) for x = x1, x2, 2 do c:set(x, y, z, name, p2) end end
local function street_lamp(c, x, z) c:box(x, 1, z, x, 3, z, "pole"); c:set(x, 4, z, "lamp") end
local function ents(c, list) c.entities = c.entities or {} for _, e in ipairs(list) do c.entities[#c.entities + 1] = e end end
local function who(x, y, z, role, shop) return {x, y, z, "afcraft:villager_" .. role, "stay", shop} end

add("cafe", "Coffee House", function()
	local c = block({w = 13, d = 11, sh = 4, wall = "brick", trim = "oak_log", roof = "roof_green", label = "Coffee House", floor = "parquet_oak", double = true})
	c:box(3, 1, 8, 9, 1, 8, "counter"); c:set(4, 2, 8, "cash_register"); c:set(2, 1, 9, "fridge"); c:set(10, 1, 9, "sink")
	for _, x in ipairs({2, 6, 10}) do for _, z in ipairs({3, 5}) do
		c:set(x, 1, z, "table"); c:set(x - 1, 1, z, "chair_oak", 3); c:set(x + 1, 1, z, "chair_oak", 1)
	end end
	ents(c, {who(5, 1, 9, "chef", "food"), who(7, 1, 9, "woman")})
	return c
end)

add("restaurant", "Family Restaurant", function()
	local c = block({w = 17, d = 15, sh = 5, wall = "concrete_white", trim = "concrete_red", roof = "roof_red", window = "glass_cyan",
		label = "Family Restaurant", floor = "checker_red", double = true})
	c:box(2, 1, 11, 14, 1, 11, "counter"); c:set(8, 2, 11, "cash_register")
	for x = 3, 13, 5 do c:set(x, 1, 13, "fireplace_on"); c:set(x + 1, 1, 13, "sink"); c:set(x - 1, 1, 13, "fridge") end
	for _, x in ipairs({3, 8, 13}) do for _, z in ipairs({4, 8}) do
		c:set(x, 1, z, "table"); c:set(x - 1, 1, z, "chair_birch", 3); c:set(x + 1, 1, z, "chair_birch", 1)
	end end
	ents(c, {who(5, 1, 12, "chef", "food"), who(11, 1, 12, "chef", "food"), who(8, 1, 6, "woman")})
	return c
end)

add("cinema", "Cinema Hall", function()
	local c = block({w = 19, d = 19, sh = 8, wall = "nightstone", trim = "concrete_purple", window = "concrete_black",
		label = "Cinema", floor = "carpet_red", double = true})
	c:box(3, 2, 17, 15, 6, 17, "concrete_white"); c:walls(2, 1, 17, 16, 7, 17, "concrete_black")
	for row = 0, 3 do
		local z = 5 + row * 3
		seats_row(c, 3, 7, 1, z, "chair_pine", 2); seats_row(c, 11, 15, 1, z, "chair_pine", 2)
	end
	c:box(1, 1, 3, 2, 1, 3, "counter"); c:set(17, 1, 3, "vending_machine")
	ents(c, {who(2, 1, 4, "shopkeeper", "food")})
	return c
end)

add("gym", "Fitness Gym", function()
	local c = block({w = 15, d = 13, sh = 5, wall = "concrete_grey", trim = "concrete_orange", window = "glass_cyan", label = "Gym",
		floor = "polished_slate", double = true})
	for x = 2, 12, 2 do c:set(x, 1, 10, "treadmill") end
	for _, x in ipairs({2, 3, 11, 12}) do c:set(x, 1, 5, "iron_block") end
	c:set(13, 1, 3, "vending_machine"); c:box(5, 1, 6, 9, 1, 6, "bench")
	ents(c, {who(7, 1, 4, "man"), who(4, 1, 8, "woman"), who(10, 1, 8, "man")})
	return c
end)

add("petrol_pump", "Petrol Pump with Cars", function()
	local c = canvas(23, 7, 17)
	c:box(0, 0, 0, 22, 0, 16, "road")
	for _, x in ipairs({5, 17}) do c:box(x, 1, 5, x, 4, 5, "pole"); c:box(x, 1, 11, x, 4, 11, "pole") end
	c:box(3, 5, 3, 19, 5, 13, "concrete_white"); c:walls(3, 5, 3, 19, 5, 13, "concrete_red")
	for _, x in ipairs({8, 14}) do c:box(x - 1, 0, 8, x + 1, 0, 8, "footpath"); c:set(x, 1, 8, "fuel_pump"); c:set(x, 4, 8, "lamp") end
	ents(c, {who(11, 1, 8, "shopkeeper", "general"), {8, 1, 5, "afcraft:sedan"}, {14, 1, 11, "afcraft:taxi"}})
	return c
end)

add("bus_stop", "Bus Stand", function()
	local c = canvas(25, 6, 15)
	c:box(0, 0, 0, 24, 0, 5, "footpath"); c:box(0, 0, 6, 24, 0, 14, "road")
	for x = 1, 23, 3 do c:set(x, 0, 10, "road_line", 1) end
	for _, x in ipairs({4, 12, 20}) do c:box(x, 1, 1, x, 3, 1, "pole") end
	c:box(3, 4, 0, 21, 4, 3, "roof_blue")
	for x = 6, 18, 2 do c:set(x, 1, 1, "bench") end
	c:sign(12, 2, 4, "Bus Stand"); street_lamp(c, 1, 4); street_lamp(c, 23, 4)
	ents(c, {who(9, 1, 3, "man"), who(14, 1, 3, "woman"), {12, 1, 8, "afcraft:bus"}})
	return c
end)

add("crossroads", "Crossroads with Traffic Lights", function()
	local c = canvas(31, 6, 31)
	c:box(0, 0, 0, 30, 0, 30, "footpath")
	c:box(11, 0, 0, 19, 0, 30, "road"); c:box(0, 0, 11, 30, 0, 19, "road")
	for i = 1, 29, 3 do
		if i < 9 or i > 21 then c:set(15, 0, i, "road_line"); c:set(i, 0, 15, "road_line", 1) end
	end
	for x = 11, 19 do c:set(x, 0, 9, "road_zebra"); c:set(x, 0, 21, "road_zebra") end
	for z = 11, 19 do c:set(9, 0, z, "road_zebra", 1); c:set(21, 0, z, "road_zebra", 1) end
	for _, p in ipairs({{10, 10}, {20, 10}, {10, 20}, {20, 20}}) do c:box(p[1], 1, p[2], p[1], 2, p[2], "pole"); c:set(p[1], 3, p[2], "signal_red") end
	for _, p in ipairs({{5, 5}, {25, 5}, {5, 25}, {25, 25}}) do c:box(p[1] - 2, 1, p[2] - 2, p[1] + 2, 1, p[2] - 2, "hedge"); street_lamp(c, p[1], p[2]) end
	ents(c, {who(10, 1, 7, "police"), {13, 1, 5, "afcraft:sedan"}, {17, 1, 25, "afcraft:police_car"}})
	return c
end)

add("garden", "Public Garden", function()
	local c = canvas(27, 8, 23)
	c:box(0, 0, 0, 26, 0, 22, "grass_block"); c:box(12, 0, 0, 14, 0, 22, "footpath"); c:box(0, 0, 10, 26, 0, 12, "footpath")
	c:walls(0, 1, 0, 26, 1, 22, "hedge"); c:box(12, 1, 0, 14, 1, 0, "air")
	c:walls(10, 1, 8, 16, 1, 14, "polished_marble"); c:box(11, 0, 9, 15, 0, 13, "water_source"); c:box(13, 1, 11, 13, 3, 11, "polished_marble")
	for _, p in ipairs({{5, 5}, {21, 5}, {5, 17}, {21, 17}}) do
		c:box(p[1] - 2, 4, p[2] - 2, p[1] + 2, 5, p[2] + 2, "oak_leaves"); c:box(p[1], 1, p[2], p[1], 4, p[2], "oak_log")
		c:set(p[1] + 3, 1, p[2], "pot_red")
	end
	for _, z in ipairs({4, 16, 19}) do c:set(11, 1, z, "bench", 3); c:set(15, 1, z, "bench", 1) end
	street_lamp(c, 8, 9); street_lamp(c, 18, 13)
	ents(c, {who(13, 1, 4, "woman"), who(8, 1, 11, "man"), {18, 1, 11, "afcraft:pet_dog"}})
	return c
end)

add("pool", "Swimming Pool", function()
	local c = canvas(21, 6, 19)
	c:box(0, -3, 0, 20, -1, 18, "polished_marble"); c:box(0, 0, 0, 20, 0, 18, "footpath")
	c:box(4, -2, 4, 16, 0, 14, "water_source"); c:box(4, -3, 4, 16, -3, 14, "checker_cyan")
	c:walls(0, 1, 0, 20, 1, 18, "fence_birch"); c:box(9, 1, 0, 11, 1, 0, "air")
	for x = 4, 16, 3 do c:set(x, 1, 16, "bench") end
	street_lamp(c, 2, 2); street_lamp(c, 18, 16)
	ents(c, {who(2, 1, 9, "man"), who(18, 1, 9, "woman")})
	return c
end)

add("office", "Office Tower", function()
	local c = block({w = 17, d = 13, floors = 3, sh = 5, wall = "concrete_white", trim = "concrete_blue", window = "glass_blue",
		label = "Office", floor = "polished_slate", double = true})
	for f = 0, 2 do
		local y = f * 5 + 1
		for _, x in ipairs({3, 7, 11}) do for _, z in ipairs({5, 9}) do
			c:set(x, y, z, "table"); c:set(x + 1, y, z, "computer_on"); c:set(x, y, z - 1, "chair_oak", 2)
		end end
		ents(c, {who(5, y, 4, f == 0 and "banker" or "man"), who(9, y, 7, "woman"), who(13, y, 4, f == 2 and "officer" or "man")})
	end
	return c
end)

add("post_office", "Post Office", function()
	local c = block({w = 13, d = 11, wall = "concrete_red", trim = "concrete_white", roof = "roof_red", label = "Post Office", floor = "parquet_oak", double = true})
	c:box(2, 1, 7, 10, 1, 7, "counter"); c:set(6, 2, 7, "cash_register")
	for x = 2, 10 do c:set(x, 1, 9, "crate") end
	c:set(2, 1, 3, "bench", 1); c:set(10, 1, 3, "bench", 3)
	ents(c, {who(4, 1, 8, "shopkeeper", "general"), who(8, 1, 8, "woman")})
	return c
end)

add("airport", "Airport with Helicopters", function()
	local c = canvas(45, 12, 35)
	c:box(0, 0, 0, 44, 0, 34, "concrete_grey"); c:box(0, 0, 20, 44, 0, 30, "road")
	for x = 2, 42, 5 do c:box(x, 0, 25, x + 2, 0, 25, "road_line", 1) end
	local hall = block({w = 23, d = 11, sh = 6, wall = "concrete_white", trim = "concrete_blue", window = "glass_cyan",
		label = "Departures", floor = "polished_marble", double = true})
	for x = 3, 19, 2 do hall:set(x, 1, 5, "sofa_blue", 2); hall:set(x, 1, 7, "sofa_blue") end
	hall:box(2, 1, 9, 8, 1, 9, "counter")
	c:stamp(hall, 1, 0)
	c:box(31, 1, 4, 35, 9, 8, "concrete_white"); c:walls(30, 10, 3, 36, 11, 9, "glass_cyan"); c:box(30, 12, 3, 36, 12, 9, "concrete_blue")
	for x = 5, 40, 5 do c:set(x, 1, 19, "pole"); c:set(x, 2, 19, "neon_yellow") end
	ents(c, {who(5, 1, 8, "policewoman"), who(12, 1, 3, "police"), who(16, 1, 8, "man"), {10, 1, 15, "afcraft:helicopter"},
		{32, 1, 15, "afcraft:helicopter"}, {40, 1, 12, "afcraft:taxi"}})
	return c
end)

---------------------------------------------------------------- nobody likes an empty town
local function extra(id, staff, visitors, kind)
	local old = make[id]
	if not old then return end
	make[id] = function()
		local c = old()
		c.entities = c.entities or {}
		for _, s in ipairs(staff or {}) do c.entities[#c.entities + 1] = who(s[1], s[2], s[3], s[4], s[5]) end
		if visitors then afcraft.life.fill(c, visitors, kind) end
		return c
	end
end
extra("house", nil, 2) extra("villa", nil, 3) extra("apartments", nil, 6) extra("palace", nil, 8)
extra("police", {{3, 1, 3, "police"}, {13, 1, 5, "police"}, {4, 1, 7, "policewoman"}}, 3)
extra("fire_station", {{4, 1, 3, "firefighter"}, {14, 1, 3, "firefighter"}}, 2)
extra("hospital", {{4, 1, 4, "nurse"}, {12, 1, 4, "doctor"}, {16, 1, 6, "nurse"}}, 6, "patient")
extra("school", {{5, 1, 3, "teacher"}}, 9, "student")
extra("art_studio", nil, 5, "student") extra("bank", {{4, 1, 4, "banker"}}, 4) extra("shop", nil, 3) extra("mall", nil, 20)
extra("hotel", nil, 6) extra("park", nil, 5) extra("stadium", nil, 18) extra("farm", {{2, 1, 2, "farmer"}}, 2)
extra("town", nil, 10) extra("market", nil, 8) extra("amusement_park", nil, 12) extra("aquarium", nil, 6)
extra("station", nil, 9) extra("skyscrapers", nil, 10)
extra("cafe", nil, 4) extra("restaurant", nil, 7) extra("cinema", nil, 10) extra("gym", nil, 3) extra("petrol_pump", nil, 2)
extra("bus_stop", nil, 5) extra("crossroads", nil, 6) extra("garden", nil, 8) extra("pool", nil, 5) extra("office", nil, 6)
extra("post_office", nil, 3) extra("airport", nil, 12)
