-- Performance car showrooms and the really tall towers (0.21).
local P = afcraft.presets
local make, canvas = P.make, P.canvas

local place_at = 0
local function add(id, label, fn)
	make[id] = fn
	place_at = place_at + 1
	table.insert(P.list, place_at, {id, label})
end
local function who(x, y, z, role, shop) return {x, y, z, "afcraft:villager_" .. role, "stay", shop} end
local function car(x, y, z, kind) return {x, y, z, "afcraft:" .. kind} end

---------------------------------------------------------------- showrooms
-- two glass floors of cars, joined by a lift, with someone to sell them
local function showroom(o)
	local c = canvas(41, 16, 25)
	c.entities = {}
	c:box(0, 0, 0, 40, 0, 24, "concrete_black"); c:box(1, 0, 4, 39, 0, 23, o.floor)
	for f = 0, 1 do
		local y = f * 6
		if f == 1 then c:box(1, y, 4, 39, y, 23, o.floor) end
		c:walls(1, y + 1, 4, 39, y + 5, 23, "concrete_black")
		c:box(3, y + 1, 4, 37, y + 4, 4, "glass")
		for x = 11, 31, 10 do c:box(x, y + 1, 4, x, y + 5, 4, o.accent) end
		c:box(1, y + 6, 3, 39, y + 6, 23, o.accent)
		c:box(2, y + 6, 4, 38, y + 6, 22, "concrete_white")
		-- a lit stand under every car
		for i, x in ipairs({6, 16, 26}) do
			c:box(x - 2, y, 8, x + 2, y, 14, "polished_marble"); c:box(x - 2, y, 8, x + 2, y, 8, "neon_white")
			c.entities[#c.entities + 1] = car(x, y + 1, 11, o.cars[f * 3 + i])
		end
	end
	-- ceiling lights last, so the upper floor does not cover the lower ones
	for _, y in ipairs({6, 12}) do
		for x = 4, 36, 4 do for z = 7, 19, 4 do c:set(x, y, z, "lamp") end end
	end
	c:box(18, 1, 4, 22, 3, 4, "air")
	c:box(29, 1, 20, 34, 1, 20, "counter"); c:set(35, 1, 20, "cash_register")
	for x = 4, 10, 3 do c:set(x, 1, 20, "sofa_red", 0); c:set(x + 1, 1, 20, "table") end
	c:set(3, 1, 6, "pot_bush"); c:set(37, 1, 6, "pot_bush")
	c:sign(2, 3, 3, o.title)
	c.lift = {x = 37, z = 21, floors = 2, sh = 6}
	for _, e in ipairs({who(31, 1, 21, "shopkeeper", o.shop), who(21, 1, 17, "man", o.shop), who(31, 7, 19, "woman", o.shop),
		who(16, 1, 2, "guard")}) do c.entities[#c.entities + 1] = e end
	return c
end

add("showroom_sultan", "Car Showroom: Sultan Performance", function()
	return showroom({title = "Sultan Showroom", shop = "sultan", floor = "polished_marble", accent = "concrete_blue",
		cars = {"sultan", "sultan_coupe", "nawab", "sultan", "sedan", "limousine"}})
end)
add("showroom_rosso", "Car Showroom: Rosso Supercars", function()
	return showroom({title = "Rosso Supercar Gallery", shop = "rosso", floor = "polished_marble", accent = "concrete_red",
		cars = {"rosso", "rosso_spider", "toofan", "racing_car", "supercar", "rosso"}})
end)

---------------------------------------------------------------- towers
-- a blank plot: only the bottom few layers are cleared, the sky above is already empty
local function plot(size, height)
	local c = canvas(size, 12, size)
	c.h = height
	c:box(0, 0, 0, size - 1, 0, size - 1, "footpath")
	c.entities = {}
	return c
end

-- draws one storey of any shape: inside(x, z) says which blocks belong to it
local function storey(c, y, sh, inside, glass, frame, floor, mullion)
	for x = 0, c.w - 1 do for z = 0, c.d - 1 do
		if inside(x, z) then
			local edge = not (inside(x - 1, z) and inside(x + 1, z) and inside(x, z - 1) and inside(x, z + 1))
			c:set(x, y, z, edge and frame or floor)
			if edge then
				local post = (x + z) % mullion == 0
				for up = 1, sh - 1 do c:set(x, y + up, z, post and frame or glass) end
			end
			c:set(x, y + sh, z, edge and frame or floor)
		end
	end end
end
local function lights(c, y, cx, cz, r)
	for _, d in ipairs({{-r, -r}, {r, -r}, {-r, r}, {r, r}}) do c:set(cx + d[1], y, cz + d[2], "lamp") end
end
local function entrance(c, cx, z)
	c:box(cx - 2, 1, z, cx + 2, 3, z, "air"); c:box(cx - 3, 4, z - 2, cx + 3, 4, z, "concrete_black")
end
local function lounge(c, y, cx, cz)
	c:set(cx - 3, y, cz, "table"); c:set(cx - 4, y, cz, "chair_oak", 3); c:set(cx - 2, y, cz, "chair_oak", 1)
	c:set(cx + 3, y, cz, "sofa_blue", 1); c:set(cx, y, cz + 3, "pot_bush")
end

add("sky_needle", "Giant Tower: AF Sky Needle (200 tall)", function()
	local c = plot(33, 202)
	local m, sh = 16, 5
	-- eight sided, getting slimmer as it climbs
	local widths = {{8, 14}, {15, 12}, {22, 10}, {29, 8}, {35, 6}}
	for f = 0, 34 do
		local r
		for _, w in ipairs(widths) do if f < w[1] then r = w[2] break end end
		local cut = math.floor(r * 0.55)
		local function inside(x, z)
			local dx, dz = math.abs(x - m), math.abs(z - m)
			return dx <= r and dz <= r and dx + dz <= 2 * r - cut
		end
		local gold = f % 7 == 6
		storey(c, f * sh, sh, inside, "glass_cyan", gold and "concrete_yellow" or "concrete_white", "polished_marble", 4)
		lights(c, f * sh + sh, m, m, math.max(2, r - 4))
		if f % 7 == 1 then lounge(c, f * sh + 1, m, m) end
	end
	local top = 35 * sh
	for i = 0, 3 do
		local r = 5 - i
		c:walls(m - r, top + 1 + i * 3, m - r, m + r, top + 3 + i * 3, m + r, i % 2 == 0 and "concrete_yellow" or "glass_cyan")
	end
	c:box(m, top + 13, m, m, 200, m, "iron_block"); c:set(m, 201, m, "neon_white")
	entrance(c, m, m - 14)
	c.lift = {x = m, z = m, floors = 35, sh = sh}
	c.entities = {who(m - 4, 1, m - 6, "guard"), who(m + 5, 1, m - 5, "woman"), who(m - 5, 1, m + 5, "man")}
	return c
end)

add("twist_tower", "Giant Tower: AF Twist (120 tall)", function()
	local c = plot(29, 126)
	local m, sh = 14, 5
	for f = 0, 23 do
		local a = math.rad(f * 3.9)
		local cos, sin = math.cos(a), math.sin(a)
		local function inside(x, z)
			local dx, dz = x - m, z - m
			return math.abs(dx * cos + dz * sin) <= 8.4 and math.abs(dz * cos - dx * sin) <= 8.4
		end
		storey(c, f * sh, sh, inside, f % 2 == 0 and "glass_cyan" or "glass", "concrete_white", "parquet_birch", 6)
		lights(c, f * sh + sh, m, m, 4)
		if f % 5 == 1 then lounge(c, f * sh + 1, m, m) end
	end
	c:box(m, 121, m, m, 125, m, "pole"); c:set(m, 126, m, "neon_cyan")
	entrance(c, m, m - 8)
	c.lift = {x = m, z = m, floors = 24, sh = sh}
	c.entities = {who(m - 3, 1, m - 4, "guard"), who(m + 4, 1, m + 3, "woman")}
	return c
end)

add("arch_towers", "Giant Tower: AF Sky Gate (100 tall)", function()
	local c = plot(35, 108)
	local sh = 5
	for f = 0, 19 do
		local bridge = f >= 16
		local function inside(x, z)
			if z < 12 or z > 22 then return false end
			if bridge then return x >= 2 and x <= 32 end
			return (x >= 2 and x <= 12) or (x >= 22 and x <= 32)
		end
		storey(c, f * sh, sh, inside, "glass_cyan", bridge and "concrete_yellow" or "concrete_grey", "polished_marble", 5)
		for _, x in ipairs({5, 29}) do c:set(x, f * sh + sh, 19, "lamp") end
		if bridge then c:set(17, f * sh + sh, 17, "lamp") end
	end
	lounge(c, 81, 17, 17)
	c:box(7, 101, 17, 7, 107, 17, "pole"); c:box(27, 101, 17, 27, 107, 17, "pole")
	entrance(c, 7, 12); entrance(c, 27, 12)
	c.lift = {x = 7, z = 17, floors = 20, sh = sh}
	c.entities = {who(9, 1, 15, "guard"), who(27, 1, 18, "man")}
	return c
end)
