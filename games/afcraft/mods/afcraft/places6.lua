-- Walk-in aircraft, ships and trains, more buildings, and a whole city (0.20).
local P = afcraft.presets
local make, canvas = P.make, P.canvas

local place_at = 0
local function add(id, label, fn)
	make[id] = fn
	place_at = place_at + 1
	table.insert(P.list, place_at, {id, label})
end
local function who(x, y, z, role) return {x, y, z, "afcraft:villager_" .. role, "stay"} end
local function car(x, y, z, kind) return {x, y, z, "afcraft:" .. kind} end
local function grass(c) c:box(0, 0, 0, c.w - 1, 0, c.d - 1, "grass_block") end
local function lamp(c, x, z) c:box(x, 1, z, x, 3, z, "pole"); c:set(x, 4, z, "lamp") end
local function tree(c, x, z)
	c:box(x - 2, 4, z - 2, x + 2, 5, z + 2, "oak_leaves"); c:box(x - 1, 6, z - 1, x + 1, 6, z + 1, "oak_leaves"); c:box(x, 1, z, x, 5, z, "oak_log")
end
local function table_set(c, x, y, z) c:set(x, y, z, "table"); c:set(x - 1, y, z, "chair_oak", 3); c:set(x + 1, y, z, "chair_oak", 1) end
local EAST, WEST = 3, 1 -- which way a chair faces

---------------------------------------------------------------- aircraft you can walk through
-- a fuselage lying along x, nose towards +x, floor at height y
local function fuselage(c, x0, x1, cz, hw, y, skin, stripe)
	local z1, z2 = cz - hw, cz + hw
	for x = x0, x1 do
		c:box(x, y, z1, x, y, z2, skin); c:box(x, y - 1, z1 + 1, x, y - 1, z2 - 1, skin)
		for _, z in ipairs({z1, z2}) do
			c:box(x, y + 1, z, x, y + 3, z, skin); c:set(x, y + 1, z, stripe)
			if x % 2 == 0 and x > x0 + 1 and x < x1 - 1 then c:set(x, y + 2, z, "glass") end
		end
		c:box(x, y + 4, z1 + 1, x, y + 4, z2 - 1, skin)
		if x % 6 == 3 then c:set(x, y + 4, cz, "lamp") end
	end
	c:box(x1 - 4, y, z1 + 1, x1, y, z2 - 1, "concrete_black")
	-- nose: rings that get smaller, with windows to look ahead
	for i = 1, 4 do
		local r = math.max(1, hw - i)
		local x, top = x1 + i, i < 3 and y + 4 or y + 3
		c:box(x, y, cz - r, x, y, cz + r, skin)
		for _, z in ipairs({cz - r, cz + r}) do c:box(x, y + 1, z, x, top, z, skin); c:set(x, y + 2, z, "glass") end
		c:box(x, top, cz - r, x, top, cz + r, skin)
		if i == 4 then c:box(x, y + 1, cz - r, x, top - 1, cz + r, "glass_cyan") end
	end
	-- tail: closed end, tail cone, fin and small wings
	c:box(x0, y + 1, z1 + 1, x0, y + 3, z2 - 1, skin)
	for i = 1, 3 do local r = math.max(0, hw - i - 1); c:box(x0 - i, y + i, cz - r, x0 - i, y + 4, cz + r, skin) end
	for k = 0, 6 do c:box(x0 - 2 + math.floor(k * 0.7), y + 5 + k, cz, x0 + 3 + math.floor(k * 0.4), y + 5 + k, cz, stripe) end
	for k = 1, hw + 2 do c:box(x0 - 1, y + 3, cz - hw - k + 2, x0 + 3 - math.floor(k / 3), y + 3, cz - hw - k + 2, skin)
		c:box(x0 - 1, y + 3, cz + hw + k - 2, x0 + 3 - math.floor(k / 3), y + 3, cz + hw + k - 2, skin) end
end
local function wings(c, wx, cz, hw, y, span, skin)
	for k = 1, span do
		local a, b = wx - math.floor(k * 0.6), wx + 8 - math.floor(k * 0.9)
		for _, z in ipairs({cz - hw - k, cz + hw + k}) do
			c:box(a, y, z, math.max(a + 2, b), y, z, skin)
			if k == 4 or k == 10 then
				c:box(a + 1, y - 2, z, a + 5, y - 1, z, "iron_block"); c:set(a + 6, y - 1, z, "concrete_black")
			end
		end
	end
end
local function landing_gear(c, x, z, y) c:box(x, 1, z, x, y - 2, z, "pole"); c:box(x - 1, 1, z, x + 1, 1, z, "concrete_black") end
-- a door in the near side with steps down to the ground
local function boarding(c, x, cz, hw, y)
	local z = cz - hw
	c:box(x, y + 1, z, x + 1, y + 2, z, "air")
	c:box(x, y, z - 1, x + 1, y, z - 1, "polished_slate")
	for i = 1, y - 1 do c:box(x, y - i, z - 1 - i, x + 1, y - i, z - 1 - i, "polished_slate") end
end
local function cockpit(c, x1, cz, y)
	c:box(x1 + 2, y + 1, cz - 1, x1 + 2, y + 1, cz + 1, "computer_on", 1)
	c:set(x1, y + 1, cz - 1, "chair_birch", EAST); c:set(x1, y + 1, cz + 1, "chair_birch", EAST)
end

add("walkin_jumbo", "Walk-in Jumbo Jet (inside!)", function()
	local c = canvas(61, 20, 49)
	local x0, x1, cz, hw, y = 6, 50, 24, 4, 3
	c:box(0, 0, 0, 60, 0, 48, "concrete_grey"); c:box(0, 0, cz, 60, 0, cz, "concrete_yellow")
	wings(c, 24, cz, hw, y, 19, "iron_block")
	fuselage(c, x0, x1, cz, hw, y, "concrete_white", "concrete_blue")
	boarding(c, 40, cz, hw, y); boarding(c, 13, cz, hw, y)
	-- economy seats, three and three with an aisle
	for x = 18, 36, 2 do
		for _, dz in ipairs({-3, -2, -1, 1, 2, 3}) do if not (x == 36 and dz < 0) then c:set(x, y + 1, cz + dz, "chair_birch", EAST) end end
	end
	c:box(18, y, cz - 3, 37, y, cz + 3, "carpet_blue"); c:box(18, y, cz, 37, y, cz, "carpet_red")
	-- first class
	for x = 40, 45, 3 do for _, dz in ipairs({-2, 2}) do c:set(x, y + 1, cz + dz, "sofa_red", EAST); c:set(x + 1, y + 1, cz + dz, "table") end end
	c:box(47, y + 1, cz - 3, 47, y + 3, cz - 2, "concrete_white"); c:box(47, y + 1, cz + 2, 47, y + 3, cz + 3, "concrete_white")
	cockpit(c, x1, cz, y); c:set(49, y + 1, cz + 2, "flight_desk")
	-- galley and washroom at the back
	c:box(8, y + 1, cz + 3, 11, y + 1, cz + 3, "counter"); c:set(8, y + 1, cz - 3, "fridge"); c:set(9, y + 1, cz - 3, "vending_machine")
	c:set(10, y + 1, cz - 3, "sink")
	for _, z in ipairs({cz - 2, cz + 2}) do landing_gear(c, 22, z, y) end
	landing_gear(c, 48, cz, y)
	c.entities = {who(48, y + 1, cz, "pilot"), who(46, y + 1, cz, "pilot"), who(38, y + 1, cz, "air_hostess"), who(12, y + 1, cz, "air_hostess"),
		who(15, y + 1, cz, "steward"), who(2, 1, 4, "ground_crew"), car(56, 1, 8, "van"), car(56, 1, 40, "bus")}
	return c
end)

add("walkin_private_jet", "Walk-in Private Jet (luxury inside)", function()
	local c = canvas(37, 15, 27)
	local x0, x1, cz, hw, y = 6, 28, 13, 3, 3
	c:box(0, 0, 0, 36, 0, 26, "concrete_grey")
	wings(c, 15, cz, hw, y, 9, "iron_block")
	fuselage(c, x0, x1, cz, hw, y, "concrete_white", "concrete_black")
	boarding(c, 22, cz, hw, y)
	c:box(x0 + 1, y, cz - 2, x1 - 5, y, cz + 2, "parquet_oak")
	c:box(9, y + 1, cz + 2, 12, y + 1, cz + 2, "sofa_red", 0); c:box(10, y + 1, cz, 11, y + 1, cz, "table"); c:set(13, y + 1, cz + 2, "tv_on")
	c:bed(8, y + 1, cz - 1, "blue"); c:set(9, y + 1, cz - 2, "cabinet")
	for _, x in ipairs({16, 19}) do c:set(x - 1, y + 1, cz + 2, "chair_oak", EAST); c:set(x, y + 1, cz + 2, "table"); c:set(x + 1, y + 1, cz + 2, "chair_oak", WEST) end
	c:box(15, y + 1, cz - 2, 18, y + 1, cz - 2, "counter"); c:set(14, y + 1, cz - 2, "fridge")
	cockpit(c, x1, cz, y); c:set(26, y + 1, cz + 2, "flight_desk")
	landing_gear(c, 13, cz - 2, y); landing_gear(c, 13, cz + 2, y); landing_gear(c, 27, cz, y)
	c.entities = {who(27, y + 1, cz, "pilot"), who(20, y + 1, cz, "air_hostess"), car(30, 1, 5, "limousine")}
	return c
end)

add("walkin_cargo", "Walk-in Cargo Plane (with vehicles)", function()
	local c = canvas(57, 20, 45)
	local x0, x1, cz, hw, y = 12, 46, 22, 5, 2
	c:box(0, 0, 0, 56, 0, 44, "concrete_grey")
	wings(c, 26, cz, hw, y + 4, 15, "iron_block")
	fuselage(c, x0, x1, cz, hw, y, "iron_block", "concrete_green")
	c:box(x0, y + 1, cz - hw + 1, x0, y + 3, cz + hw - 1, "air") -- the back is open
	for i = 1, 3 do c:box(x0 - i, 1, cz - hw + 1, x0 - i, y + 1, cz + hw - 1, "air") end
	c:box(x0 - 1, y - 1, cz - 3, x0 - 1, y - 1, cz + 3, "polished_slate")
	c:box(x0, y, cz - 4, x1 - 5, y, cz + 4, "concrete_grey")
	cockpit(c, x1, cz, y); c:set(44, y + 1, cz + 2, "flight_desk")
	for x = 36, 40, 2 do for _, z in ipairs({cz - 4, cz + 4}) do c:set(x, y + 1, z, "chest") end end
	landing_gear(c, 44, cz, y + 1)
	c.entities = {car(16, y + 1, cz, "jeep"), car(22, y + 1, cz - 2, "motorbike"), car(22, y + 1, cz + 2, "motorbike"), car(28, y + 1, cz, "sports_car"),
		car(34, y + 1, cz, "tractor"), who(38, y + 1, cz, "ground_crew"), who(45, y + 1, cz, "pilot")}
	return c
end)

---------------------------------------------------------------- at sea and on rails
add("cruise_ship", "Cruise Ship (walk inside)", function()
	local c = canvas(71, 20, 35)
	c:box(0, -1, 0, 70, 0, 34, "water_source")
	local cz = 17
	local function half(x) return x > 52 and math.max(1, 9 - math.floor((x - 52) / 2)) or (x < 12 and 8 or 9) end
	for x = 8, 66 do
		local h = half(x)
		c:box(x, 0, cz - h, x, 1, cz + h, "concrete_red"); c:box(x, 2, cz - h, x, 2, cz + h, "parquet_oak")
		for _, z in ipairs({cz - h, cz + h}) do c:box(x, 2, z, x, 3, z, "concrete_white"); c:set(x, 4, z, "fence_birch") end
	end
	c:box(8, 3, cz - 7, 8, 4, cz + 7, "concrete_white")
	-- two decks of cabins and halls
	for _, y in ipairs({2, 6}) do
		c:walls(18, y + 1, cz - 6, 50, y + 3, cz + 6, "concrete_white")
		for x = 20, 48, 2 do c:set(x, y + 2, cz - 6, "glass_cyan"); c:set(x, y + 2, cz + 6, "glass_cyan") end
		c:box(18, y + 4, cz - 7, 50, y + 4, cz + 7, "parquet_birch")
		c:box(18, y + 1, cz - 1, 18, y + 2, cz, "air"); c:box(50, y + 1, cz - 1, 50, y + 2, cz, "air")
		for x = 22, 46, 8 do c:set(x, y + 4, cz, "lamp") end
	end
	-- cabins below, restaurant above
	for x = 22, 40, 6 do
		c:box(x - 2, 3, cz + 2, x - 2, 5, cz + 5, "oak_planks"); c:bed(x, 3, cz + 5, "blue"); c:set(x + 2, 3, cz + 5, "cabinet")
		c:box(x - 2, 3, cz - 5, x - 2, 5, cz - 2, "oak_planks"); c:bed(x, 3, cz - 3); c:set(x + 2, 3, cz - 5, "tv_on")
		table_set(c, x + 1, 7, cz - 3); table_set(c, x + 1, 7, cz + 3)
	end
	c:box(44, 7, cz - 5, 48, 7, cz - 5, "counter"); c:set(49, 7, cz - 5, "fridge")
	-- stairs up, pool and deck chairs, bridge and funnels
	for i = 0, 3 do c:set(14 + i, 3 + i, cz - 5, "polished_slate"); c:set(14 + i, 3 + i, cz - 4, "polished_slate") end
	for i = 0, 3 do c:set(52 - i + 3, 7 + i, cz + 3, "polished_slate") end
	c:box(22, 10, cz - 3, 32, 10, cz + 3, "concrete_white"); c:box(23, 10, cz - 2, 31, 10, cz + 2, "water_source")
	c:walls(22, 11, cz - 3, 32, 11, cz + 3, "air")
	for x = 23, 31, 4 do c:set(x, 11, cz - 5, "sofa_blue", 0); c:set(x, 11, cz + 5, "sofa_blue", 2) end
	c:walls(43, 11, cz - 4, 49, 13, cz + 4, "glass_cyan"); c:box(43, 14, cz - 4, 49, 14, cz + 4, "concrete_white")
	c:box(43, 11, cz - 1, 43, 12, cz, "air"); c:box(48, 11, cz - 2, 48, 11, cz + 2, "computer_on", 1)
	for _, x in ipairs({36, 40}) do c:box(x, 11, cz - 1, x + 1, 14, cz + 1, "concrete_red"); c:box(x, 15, cz - 1, x + 1, 15, cz + 1, "concrete_black") end
	-- a jetty to get on board
	c:box(13, 1, 0, 16, 1, 9, "oak_planks"); c:box(13, 2, 8, 16, 2, 8, "oak_planks"); c:box(13, 3, cz - 9, 16, 4, cz - 8, "air"); c:box(13, 2, cz - 9, 16, 2, cz - 9, "oak_planks")
	c.entities = {who(47, 11, cz, "pilot"), who(45, 7, cz - 4, "chef"), who(30, 7, cz, "steward"), who(34, 11, cz - 5, "woman"),
		who(28, 11, cz + 5, "grandpa"), who(60, 3, cz, "girl"), who(12, 3, cz, "guard"), car(62, 1, 4, "speedboat"), car(4, 1, 28, "jet_ski")}
	return c
end)

add("express_train", "Walk-in Express Train and Platform", function()
	local c = canvas(71, 10, 17)
	c:box(0, 0, 0, 70, 0, 16, "concrete_grey")
	c:box(0, 1, 0, 70, 1, 6, "footpath"); c:box(0, 1, 6, 70, 1, 6, "concrete_yellow")
	c:box(0, 0, 8, 70, 0, 8, "concrete_black"); c:box(0, 0, 12, 70, 0, 12, "concrete_black")
	for n, x in ipairs({3, 25, 47}) do
		local y = 1
		c:box(x, y, 7, x + 20, y, 13, "iron_block")
		c:walls(x, y + 1, 7, x + 20, y + 3, 13, n == 1 and "concrete_red" or "concrete_blue")
		for i = x + 2, x + 18, 2 do c:set(i, y + 2, 7, "glass"); c:set(i, y + 2, 13, "glass") end
		c:box(x, y + 4, 8, x + 20, y + 4, 12, "concrete_white"); c:set(x + 5, y + 4, 10, "lamp"); c:set(x + 15, y + 4, 10, "lamp")
		c:box(x + 3, y + 1, 7, x + 4, y + 2, 7, "air"); c:box(x + 16, y + 1, 7, x + 17, y + 2, 7, "air")
		c:box(x, y + 1, 9, x, y + 2, 11, "air"); c:box(x + 20, y + 1, 9, x + 20, y + 2, 11, "air")
		for _, w in ipairs({2, 5, 15, 18}) do c:set(x + w, 0, 8, "iron_block"); c:set(x + w, 0, 12, "iron_block") end
	end
	-- sitting, sleeping and dining carriages
	for i = 6, 18, 2 do for _, z in ipairs({8, 9, 11, 12}) do c:set(3 + i, 2, z, "chair_birch", EAST) end end
	for i = 5, 14, 3 do c:bed(25 + i, 2, 12, "blue"); c:bed(25 + i + 1, 2, 12, "blue"); c:set(25 + i, 2, 8, "sofa_red", 2) end
	for i = 6, 14, 4 do table_set(c, 47 + i, 2, 9) end
	c:box(53, 2, 12, 60, 2, 12, "counter"); c:set(61, 2, 12, "fridge")
	for x = 6, 66, 12 do lamp(c, x, 1) end
	for x = 10, 60, 10 do c:box(x, 2, 2, x + 2, 2, 2, "bench") end
	c:sign(35, 3, 0, "Platform 1 - Express")
	c.entities = {who(4, 2, 10, "engineer"), who(40, 2, 10, "steward"), who(62, 2, 11, "chef"), who(20, 2, 4, "man"), who(30, 2, 4, "grandma"), who(50, 2, 4, "police")}
	return c
end)

---------------------------------------------------------------- more buildings
-- a shop-sized building with a glass front
local function shop(c, x1, z1, x2, z2, h, wall, roof, name)
	c:box(x1, 0, z1, x2, 0, z2, "parquet_birch"); c:walls(x1, 1, z1, x2, h, z2, wall)
	c:box(x1 + 2, 1, z1, x2 - 2, h - 1, z1, "glass")
	local mid = math.floor((x1 + x2) / 2)
	c:box(mid - 1, 1, z1, mid + 1, 3, z1, "air")
	c:box(x1 - 1, h + 1, z1 - 1, x2 + 1, h + 1, z2 + 1, roof)
	for x = x1 + 3, x2 - 2, 5 do c:set(x, h + 1, math.floor((z1 + z2) / 2), "lamp") end
	c:sign(x1 + 1, 3, z1 - 1, name)
	return mid
end

add("bakery", "Bakery", function()
	local c = canvas(19, 10, 17); grass(c)
	local mid = shop(c, 2, 4, 16, 14, 4, "brick", "roof_red", "Fresh Bread")
	c:box(mid, 0, 0, mid, 0, 3, "footpath")
	c:box(4, 1, 11, 13, 1, 11, "counter"); c:set(14, 1, 11, "cash_register")
	for x = 3, 9, 2 do c:set(x, 1, 13, "furnace") end
	c:box(12, 1, 13, 15, 1, 13, "cabinet"); table_set(c, 5, 1, 7); table_set(c, 13, 1, 7)
	c.entities = {who(mid, 1, 12, "chef"), who(6, 1, 9, "grandma")}
	return c
end)

add("pizza_place", "Pizza Restaurant", function()
	local c = canvas(23, 10, 19); c:box(0, 0, 0, 22, 0, 18, "footpath")
	local mid = shop(c, 2, 4, 20, 16, 4, "terracotta", "roof_red", "Pizza!")
	c:box(2, 4, 3, 20, 4, 3, "fabric_red")
	for _, x in ipairs({6, 11, 16}) do table_set(c, x, 1, 7); table_set(c, x, 1, 10) end
	c:box(4, 1, 13, 16, 1, 13, "counter"); c:set(17, 1, 13, "cash_register"); c:box(4, 1, 15, 8, 1, 15, "furnace"); c:box(12, 1, 15, 14, 1, 15, "fridge")
	c.entities = {who(mid, 1, 14, "chef"), who(5, 1, 8, "boy"), who(15, 1, 11, "woman"), car(4, 1, 1, "scooter"), car(18, 1, 1, "scooter")}
	return c
end)

add("arcade", "Gaming Arcade", function()
	local c = canvas(23, 11, 21); c:box(0, 0, 0, 22, 0, 20, "concrete_black")
	shop(c, 2, 4, 20, 18, 5, "concrete_purple", "concrete_black", "AF Arcade")
	c:box(2, 5, 4, 20, 5, 4, "neon_pink"); c:box(2, 1, 4, 2, 4, 4, "neon_cyan"); c:box(20, 1, 4, 20, 4, 4, "neon_cyan")
	c:box(3, 0, 5, 19, 0, 17, "checker_blue")
	for z = 8, 16, 4 do for _, x in ipairs({4, 5, 6, 16, 17, 18}) do c:set(x, 1, z, "computer_on"); c:set(x, 1, z - 1, "chair_birch", 0) end end
	c:box(9, 1, 16, 13, 1, 16, "counter"); c:set(14, 1, 16, "cash_register"); c:box(3, 1, 17, 6, 2, 17, "vending_machine")
	c.entities = {who(11, 1, 17, "shopkeeper"), who(8, 1, 9, "boy"), who(14, 1, 11, "girl"), who(10, 1, 7, "ninja")}
	return c
end)

add("university", "University", function()
	local c = canvas(25, 18, 23); grass(c)
	c:box(11, 0, 0, 13, 0, 6, "footpath")
	c:walls(1, 1, 7, 23, 9, 20, "brick"); c:box(2, 0, 8, 22, 0, 19, "polished_marble"); c:box(2, 5, 8, 22, 5, 19, "oak_planks")
	for x = 3, 21, 3 do for _, y in ipairs({2, 7}) do c:box(x, y, 7, x + 1, y + 1, 7, "glass"); c:box(x, y, 20, x + 1, y + 1, 20, "glass") end end
	c:box(0, 10, 6, 24, 10, 21, "roof_blue")
	for _, x in ipairs({8, 10, 14, 16}) do c:box(x, 1, 5, x, 5, 5, "concrete_white") end
	c:box(7, 6, 4, 17, 6, 7, "concrete_white"); c:box(11, 1, 7, 13, 3, 7, "air")
	c:walls(9, 11, 9, 15, 14, 15, "brick"); c:set(12, 13, 9, "clock"); c:box(8, 15, 8, 16, 15, 16, "roof_blue"); c:box(12, 16, 12, 12, 17, 12, "pole")
	for z = 11, 17, 3 do for x = 4, 9, 2 do c:set(x, 1, z, "table"); c:set(x, 1, z - 1, "chair_oak", 0); c:set(x + 11, 1, z, "computer_on"); c:set(x + 11, 1, z - 1, "chair_oak", 0) end end
	for x = 4, 20, 4 do table_set(c, x, 6, 14) end
	for y = 1, 6 do c:set(22, y, 19, "ladder", 4) end
	c:set(22, 5, 18, "air")
	for _, x in ipairs({3, 21}) do tree(c, x, 3) end
	c:set(5, 4, 13, "lamp"); c:set(19, 4, 13, "lamp"); c:set(12, 9, 14, "lamp")
	c:sign(7, 2, 6, "AFCRAFT University")
	c.entities = {who(7, 1, 18, "teacher"), who(17, 1, 18, "scientist"), who(5, 1, 9, "boy"), who(18, 1, 9, "girl"), who(12, 1, 3, "guard")}
	return c
end)

add("water_park", "Water Park", function()
	local c = canvas(25, 16, 25); c:box(0, 0, 0, 24, 0, 24, "sandstone")
	c:box(2, -1, 10, 16, -1, 22, "concrete_cyan"); c:box(2, 0, 10, 16, 0, 22, "water_source")
	c:walls(19, 1, 18, 23, 9, 22, "fence_birch"); c:box(19, 9, 18, 23, 9, 22, "oak_planks")
	for y = 1, 9 do c:set(21, y, 17, "ladder", 4) end
	c:set(21, 10, 18, "air")
	for i = 0, 8 do -- the slide
		local x, y = 18 - i, 9 - i
		if y >= 1 then c:box(x, y, 19, x, y, 21, "concrete_red"); c:set(x, y + 1, 18, "concrete_yellow"); c:set(x, y + 1, 22, "concrete_yellow") end
	end
	for _, x in ipairs({3, 8, 13}) do c:box(x, 1, 5, x, 3, 5, "pole"); c:box(x - 1, 4, 4, x + 1, 4, 6, x == 8 and "fabric_yellow" or "fabric_red"); c:set(x - 1, 1, 5, "sofa_blue", 0) end
	c:box(19, 1, 4, 23, 1, 4, "counter"); c:sign(19, 2, 3, "Cold Drinks")
	c:sign(2, 1, 1, "AF Water Park")
	c.entities = {who(21, 1, 6, "shopkeeper"), who(5, 1, 8, "girl"), who(12, 1, 8, "boy"), who(17, 1, 12, "guard")}
	return c
end)

add("fountain_square", "Fountain Square", function()
	local c = canvas(25, 14, 25); c:box(0, 0, 0, 24, 0, 24, "polished_marble")
	c:box(7, 1, 7, 17, 1, 17, "polished_slate"); c:box(8, 1, 8, 16, 1, 16, "water_source")
	c:box(11, 1, 11, 13, 3, 13, "concrete_white"); c:box(12, 4, 12, 12, 6, 12, "concrete_white"); c:box(11, 7, 11, 13, 7, 13, "polished_marble")
	c:set(12, 8, 12, "water_source"); c:set(12, 7, 12, "water_source")
	for _, p in ipairs({{3, 3}, {21, 3}, {3, 21}, {21, 21}}) do c:box(p[1] - 2, 0, p[2] - 2, p[1] + 2, 0, p[2] + 2, "grass_block"); tree(c, p[1], p[2]) end
	for _, x in ipairs({8, 16}) do lamp(c, x, 3); lamp(c, x, 21); c:box(x - 1, 1, 5, x + 1, 1, 5, "bench"); c:box(x - 1, 1, 19, x + 1, 1, 19, "bench", 2) end
	c.entities = {who(5, 1, 12, "painter"), who(19, 1, 12, "singer"), who(12, 1, 3, "clown"), who(9, 1, 21, "grandpa"), car(19, 1, 6, "ice_cream_van")}
	return c
end)

add("penthouse_tower", "Apartment Tower with Penthouse (lift)", function()
	local c = canvas(19, 40, 19); grass(c)
	local floors, sh = 6, 5
	for f = 0, floors - 1 do
		local y = f * sh
		c:box(2, y, 3, 16, y, 16, "parquet_oak"); c:walls(2, y + 1, 3, 16, y + 4, 16, f == floors - 1 and "glass" or "concrete_white")
		c:walls(2, y + sh, 3, 16, y + sh, 16, "polished_slate")
		for x = 4, 12, 4 do c:box(x, y + 2, 3, x + 1, y + 3, 3, "glass_blue"); c:box(x, y + 2, 16, x + 1, y + 3, 16, "glass_blue") end
		if f > 0 then c:box(4, y, 1, 14, y, 2, "polished_slate"); c:box(4, y + 1, 1, 14, y + 1, 1, "bars"); c:box(8, y + 1, 3, 9, y + 2, 3, "air") end
		c:bed(3, y + 1, 15, "blue"); c:set(4, y + 1, 15, "cabinet"); table_set(c, 8, y + 1, 10); c:box(3, y + 1, 6, 3, y + 1, 8, "sofa_red", 3)
		c:set(5, y + 1, 7, "tv_on"); c:box(12, y + 1, 15, 14, y + 1, 15, "counter"); c:set(15, y + 1, 14, "fridge"); c:set(9, y + 4, 9, "lamp")
	end
	c:box(2, floors * sh, 3, 16, floors * sh, 16, "grass_block"); c:walls(2, floors * sh + 1, 3, 16, floors * sh + 1, 16, "hedge")
	c:box(5, floors * sh, 6, 11, floors * sh, 10, "water_source")
	c:box(8, 1, 3, 10, 3, 3, "air")
	c.lift = {x = 14, z = 5, floors = floors + 1, sh = sh}; afcraft.lift.fit(c); c.lift = nil
	c.entities = {who(9, 1, 6, "guard"), who(8, 11, 12, "woman"), who(8, 26, 12, "singer")}
	return c
end)

---------------------------------------------------------------- a whole city
local BLOCK, ROAD = 25, 9
local function stamp_all(c, other, ox, oz)
	c:stamp(other, ox, oz)
	for _, e in ipairs(other.entities or {}) do c.entities[#c.entities + 1] = {e[1] + ox, e[2], e[3] + oz, e[4], e[5], e[6]} end
end

add("mega_city", "Mega City with Traffic (very big)", function()
	local size = 3 * BLOCK + 4 * ROAD
	local c = canvas(size, 42, size)
	c.entities = {}
	c:box(0, 0, 0, size - 1, 0, size - 1, "footpath")
	local roads = {0, ROAD + BLOCK, 2 * (ROAD + BLOCK), 3 * (ROAD + BLOCK)}
	for _, r in ipairs(roads) do
		c:box(r + 1, 0, 0, r + 7, 0, size - 1, "road"); c:box(0, 0, r + 1, size - 1, 0, r + 7, "road")
	end
	for _, r in ipairs(roads) do
		for i = 0, size - 1 do
			if i % 4 < 2 then c:set(r + 4, 0, i, "road_line"); c:set(i, 0, r + 4, "road_line", 1) end
		end
	end
	for _, x in ipairs(roads) do for _, z in ipairs(roads) do
		c:box(x + 1, 0, z + 1, x + 7, 0, z + 7, "road")
		for i = 1, 7 do
			for _, off in ipairs({-1, 9}) do
				if z + off >= 0 and z + off < size then c:set(x + i, 0, z + off, "road_zebra") end
				if x + off >= 0 and x + off < size then c:set(x + off, 0, z + i, "road_zebra", 1) end
			end
		end
		for _, p in ipairs({{x, z}, {x + 8, z}, {x, z + 8}, {x + 8, z + 8}}) do c:box(p[1], 1, p[2], p[1], 3, p[2], "pole"); c:set(p[1], 4, p[2], "signal_red") end
	end end
	for _, r in ipairs(roads) do
		for i = ROAD + 6, size - ROAD - 6, 12 do
			if (i % (ROAD + BLOCK)) > ROAD + 2 then lamp(c, r, i); lamp(c, i, r + 8) end
		end
	end
	local town = {"penthouse_tower", "bakery", "glass_tower", "arcade", "fountain_square", "coffee_shop", "university", "pizza_place", "water_park"}
	for n, id in ipairs(town) do
		local other = make[id]()
		local bx = ROAD + ((n - 1) % 3) * (ROAD + BLOCK)
		local bz = ROAD + math.floor((n - 1) / 3) * (ROAD + BLOCK)
		c:box(bx, 0, bz, bx + BLOCK - 1, 0, bz + BLOCK - 1, "grass_block")
		stamp_all(c, other, bx + math.floor((BLOCK - other.w) / 2), bz + math.floor((BLOCK - other.d) / 2))
	end
	-- traffic keeps to the left
	local a, b = 2, size - 3
	local i1, i2 = ROAD + BLOCK + 2, 2 * (ROAD + BLOCK) + 6
	local outer = {{a, a}, {a, b}, {b, b}, {b, a}}
	local second = {{a + 4, a + 4}, {b - 4, a + 4}, {b - 4, b - 4}, {a + 4, b - 4}}
	local inner = {{i1, i1}, {i1, i2}, {i2, i2}, {i2, i1}}
	c.traffic = {}
	for k = 1, 4 do c.traffic[#c.traffic + 1] = {loop = outer, start = k, along = 0.3} end
	for k = 1, 4 do c.traffic[#c.traffic + 1] = {loop = second, start = k, along = 0.6} end
	for k = 1, 4 do c.traffic[#c.traffic + 1] = {loop = inner, start = k, along = 0.4} end
	for _, p in ipairs({{8, 20, "man"}, {34, 52, "woman"}, {42, 24, "police"}, {68, 55, "girl"}, {76, 30, "boy"}, {55, 34, "grandma"},
		{20, 68, "man"}, {90, 42, "woman"}, {60, 76, "police"}, {102, 90, "gardener"}}) do c.entities[#c.entities + 1] = who(p[1], 1, p[2], p[3]) end
	return c
end)
