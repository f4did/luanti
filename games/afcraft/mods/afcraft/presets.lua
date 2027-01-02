-- Ready-made buildings (creative). They are ordinary blocks, so they can be changed freely.
-- Local coordinates: x = width, z = depth, the front faces the player at z = 0, y = 0 is the ground layer.
local F = core.formspec_escape
local storage = core.get_mod_storage()

---------------------------------------------------------------- drawing
local Canvas = {}
Canvas.__index = Canvas
local function canvas(w, h, d)
	local c = setmetatable({w = w, h = h, d = d, cells = {}, signs = {}}, Canvas)
	c:box(0, -2, 0, w - 1, -1, d - 1, "cobblestone")
	c:box(0, 0, 0, w - 1, 0, d - 1, "stone_brick")
	c:box(0, 1, 0, w - 1, h, d - 1, "air")
	return c
end
function Canvas:set(x, y, z, name, p2)
	self.cells[x .. "," .. y .. "," .. z] = {x = x, y = y, z = z,
		name = name == "air" and "air" or "afcraft:" .. name, p2 = p2 or 0}
end
-- head of the bed at x,y,z and its foot one block nearer the front
function Canvas:bed(x, y, z, colour)
	local c = colour and ("_" .. colour) or ""
	self:set(x, y, z, "bed_head" .. c)
	self:set(x, y, z - 1, "bed" .. c)
end
function Canvas:box(x1, y1, z1, x2, y2, z2, name, p2)
	for x = x1, x2 do for y = y1, y2 do for z = z1, z2 do self:set(x, y, z, name, p2) end end end
end
function Canvas:walls(x1, y1, z1, x2, y2, z2, name)
	self:box(x1, y1, z1, x2, y2, z1, name); self:box(x1, y1, z2, x2, y2, z2, name)
	self:box(x1, y1, z1, x1, y2, z2, name); self:box(x2, y1, z1, x2, y2, z2, name)
end
function Canvas:door(x, y, z, wood)
	self:set(x, y, z, "door_" .. (wood or "oak") .. "_bottom_closed", 2)
	self:set(x, y + 1, z, "door_" .. (wood or "oak") .. "_top_closed", 2)
end
-- a text shown when pointing at a sign on the wall behind it (towards +z)
function Canvas:sign(x, y, z, text)
	self:set(x, y, z, "sign", 4)
	self.signs[#self.signs + 1] = {x = x, y = y, z = z, text = text}
end
function Canvas:stamp(other, ox, oz)
	for _, e in pairs(other.cells) do
		self.cells[(e.x + ox) .. "," .. e.y .. "," .. (e.z + oz)] = {x = e.x + ox, y = e.y, z = e.z + oz, name = e.name, p2 = e.p2}
	end
	for _, s in ipairs(other.signs) do self.signs[#self.signs + 1] = {x = s.x + ox, y = s.y, z = s.z + oz, text = s.text} end
end

-- walls, windows, floors, ladder, ceiling lamps, flat roof, front door and sign.
-- One row in front of the building (z = 0) is left for the porch and sign.
local function block(o)
	local w, d, floors, sh = o.w, o.d, o.floors or 1, o.sh or 4
	local top = floors * sh
	local c = canvas(w, top + 3, d)
	local x2, z1, z2 = w - 1, 1, d - 1
	c:box(1, 0, 2, x2 - 1, 0, z2 - 1, o.floor or "oak_planks")
	c:walls(0, 1, z1, x2, top, z2, o.wall)
	for f = 0, floors - 1 do
		local y = f * sh
		if f > 0 then c:box(1, y, 2, x2 - 1, y, z2 - 1, o.floor or "oak_planks") end
		c:walls(0, y + sh, z1, x2, y + sh, z2, o.trim or o.wall)
		for x = 2, x2 - 2, 3 do
			c:box(x, y + 2, z1, math.min(x + 1, x2 - 2), y + 3, z1, o.window or "glass")
			c:box(x, y + 2, z2, math.min(x + 1, x2 - 2), y + 3, z2, o.window or "glass")
		end
		for z = 3, z2 - 2, 3 do
			c:box(0, y + 2, z, 0, y + 3, math.min(z + 1, z2 - 2), o.window or "glass")
			c:box(x2, y + 2, z, x2, y + 3, math.min(z + 1, z2 - 2), o.window or "glass")
		end
	end
	c:box(1, top, 2, x2 - 1, top, z2 - 1, o.roof or "stone_brick")
	for f = 1, floors do
		for x = 3, x2 - 2, 5 do for z = 4, z2 - 2, 5 do c:set(x, f * sh, z, "lamp") end end
	end
	if floors > 1 then
		c.lift = {x = x2 - 2, z = z2 - 1, floors = floors, sh = sh}
		for y = 1, (floors - 1) * sh + 1 do c:set(x2 - 1, y, z2 - 1, "ladder", 4) end
		for f = 1, floors - 1 do c:set(x2 - 2, f * sh + 1, z2 - 1, "air") end
	end
	c:walls(0, top + 1, z1, x2, top + 1, z2, o.trim or o.wall)
	local mid = math.floor(w / 2)
	c:box(mid - 1, 1, z1, mid + (o.double and 0 or -1), 2, z1, "air")
	c:door(mid - 1, 1, z1, o.wood)
	if o.double then c:door(mid, 1, z1, o.wood) end
	if o.label then c:sign(mid + 1, 2, 0, o.label) end
	return c, mid, top
end

local function desk(c, x, y, z) c:set(x, y, z, "table") end
local function shelves(c, x1, x2, y, z) for x = x1, x2 do c:set(x, y, z, "cabinet") end end
local function chest(c, x, y, z) c:set(x, y, z, "chest") end

---------------------------------------------------------------- designs
local make = {}

function make.house()
	local c = block({w = 9, d = 9, wall = "oak_planks", trim = "oak_log", roof = "brick", label = "Home", floor = "birch_planks"})
	for _, x in ipairs({0, 8}) do c:box(x, 1, 1, x, 4, 1, "oak_log"); c:box(x, 1, 8, x, 4, 8, "oak_log") end
	c:bed(1, 1, 7); c:bed(2, 1, 7)
	c:set(5, 1, 6, "chair_oak", 3); c:set(2, 1, 1, "sofa_red", 2); c:set(3, 1, 1, "sofa_red", 2)
	desk(c, 6, 1, 6); c:set(7, 1, 3, "furnace", 1); chest(c, 1, 1, 3); shelves(c, 4, 5, 1, 7)
	return c
end

function make.villa()
	local c = block({w = 13, d = 11, floors = 2, wall = "concrete_white", trim = "polished_slate", window = "glass_cyan",
		label = "Villa", floor = "birch_planks", double = true})
	c:box(1, 1, 8, 3, 1, 8, "fabric_blue"); desk(c, 2, 1, 6)
	c:set(11, 1, 4, "furnace", 1); c:box(9, 1, 3, 9, 1, 5, "table"); chest(c, 11, 1, 6)
	for _, x in ipairs({1, 2, 4, 5}) do c:bed(x, 5, 9) end
	shelves(c, 1, 2, 5, 2); desk(c, 8, 5, 4)
	return c
end

function make.apartments()
	local c = block({w = 15, d = 11, floors = 4, wall = "brick", trim = "concrete_white", label = "Apartments", double = true})
	for f = 0, 3 do
		local y = f * 4 + 1
		c:walls(7, y, 6, 7, y + 2, 9, "concrete_white")
		for _, x in ipairs({1, 9}) do c:bed(x, y, 9); desk(c, x + 2, y, 8); chest(c, x + 1, y, 9) end
	end
	return c
end

function make.hotel()
	local c, mid = block({w = 13, d = 13, floors = 6, wall = "concrete_yellow", trim = "polished_marble",
		window = "glass_blue", label = "Grand Hotel", floor = "polished_marble", double = true})
	c:box(mid - 2, 1, 5, mid + 1, 1, 5, "table")
	for f = 1, 5 do
		for _, x in ipairs({1, 4, 7}) do c:bed(x, f * 4 + 1, 11); c:set(x + 1, f * 4 + 1, 11, "table") end
		c:box(1, f * 4 + 1, 2, 2, f * 4 + 1, 2, "fabric_red")
	end
	return c
end

function make.police()
	local c, _, top = block({w = 17, d = 13, floors = 2, wall = "concrete_white", trim = "concrete_blue", window = "glass_blue",
		label = "Police Station", floor = "polished_slate", double = true})
	c:box(5, 1, 5, 9, 1, 5, "table")
	-- two cells with iron bars
	c:box(1, 1, 9, 9, 3, 9, "bars")
	c:box(5, 1, 10, 5, 3, 11, "iron_block")
	for _, x in ipairs({2, 7}) do c:box(x, 1, 9, x, 2, 9, "air"); c:bed(x + 1, 1, 11) end
	desk(c, 3, 5, 4); desk(c, 7, 5, 4); desk(c, 11, 5, 4); chest(c, 1, 5, 2); shelves(c, 4, 8, 5, 11)
	c:set(2, top + 1, 2, "concrete_red"); c:set(3, top + 1, 2, "concrete_blue")
	c:set(2, top + 2, 2, "glass_red"); c:set(3, top + 2, 2, "glass_blue")
	return c
end

function make.fire_station()
	local c = block({w = 19, d = 13, floors = 2, sh = 5, wall = "concrete_red", trim = "concrete_white",
		label = "Fire Station", floor = "polished_basalt"})
	-- two open engine bays with a simple engine in each
	for _, x in ipairs({2, 12}) do
		c:box(x, 1, 1, x + 4, 4, 1, "air")
		c:box(x + 1, 1, 4, x + 3, 2, 9, "concrete_red")
		c:box(x + 1, 3, 4, x + 3, 3, 5, "glass")
		c:box(x + 1, 3, 6, x + 3, 3, 9, "ladder", 1)
		for _, z in ipairs({4, 9}) do c:set(x + 1, 1, z, "concrete_black"); c:set(x + 3, 1, z, "concrete_black") end
	end
	for _, x in ipairs({2, 4, 14, 16}) do c:bed(x, 6, 10) end
	chest(c, 9, 1, 11); shelves(c, 7, 9, 6, 11); desk(c, 9, 6, 5)
	return c
end

function make.hospital()
	local c, mid = block({w = 21, d = 15, floors = 3, wall = "concrete_white", trim = "concrete_cyan", window = "glass_cyan",
		label = "Hospital", floor = "polished_marble", double = true})
	-- red cross above the entrance
	c:box(mid - 1, 6, 1, mid - 1, 10, 1, "concrete_red"); c:box(mid - 3, 8, 1, mid + 1, 8, 1, "concrete_red")
	c:box(mid - 3, 1, 5, mid + 1, 1, 5, "table")
	for f = 1, 2 do
		local y = f * 4 + 1
		for x = 2, 17, 3 do c:bed(x, y, 13, "white"); c:set(x + 1, y, 13, "table") end
	end
	chest(c, 1, 1, 13); shelves(c, 2, 5, 1, 13)
	return c
end

function make.school()
	local c = block({w = 23, d = 13, floors = 2, wall = "brick", trim = "sandstone", label = "School", double = true})
	for f = 0, 1 do
		local y = f * 4 + 1
		for x = 3, 17, 3 do for z = 4, 8, 2 do desk(c, x, y, z) end end
		c:box(6, y + 1, 11, 16, y + 2, 11, "concrete_black"); shelves(c, 1, 3, y, 11)
	end
	return c
end

function make.art_studio()
	local c = block({w = 15, d = 13, floors = 2, wall = "stone_brick", trim = "oak_log", label = "Art Studio", double = true})
	local cols = {"red", "blue", "green", "yellow", "pink", "purple"}
	for f = 0, 1 do
		local y = f * 4 + 1
		for i = 1, 5 do c:box(i * 2, y + 1, 11, i * 2, y + 2, 11, "concrete_" .. cols[(i + f) % 6 + 1]) end
		for _, x in ipairs({3, 7, 10}) do desk(c, x, y, 6); c:set(x, y, 5, "stool_pine") end
		c:set(1, y, 10, "pot_bush")
	end
	return c
end

function make.bank()
	local c, mid = block({w = 15, d = 13, wall = "polished_marble", trim = "polished_granite", sh = 6,
		label = "Bank", floor = "polished_granite", double = true})
	for _, x in ipairs({1, 4, 10, 13}) do c:box(x, 1, 0, x, 6, 0, "polished_limestone") end
	c:box(2, 1, 6, 12, 1, 6, "table")
	c:walls(mid - 3, 1, 8, mid + 3, 4, 11, "iron_block")
	c:box(mid, 1, 8, mid, 2, 8, "air"); c:door(mid, 1, 8, "pine")
	for x = mid - 2, mid + 2 do chest(c, x, 1, 10) end
	c:set(mid - 2, 1, 9, "crystal_block")
	return c
end

function make.shop()
	local c = block({w = 9, d = 7, wall = "concrete_orange", trim = "concrete_white", label = "Corner Shop", floor = "polished_limestone"})
	c:box(1, 1, 1, 2, 3, 1, "glass"); c:box(5, 1, 1, 7, 3, 1, "glass")
	for x = 0, 8 do c:set(x, 4, 0, "slab_brick") end
	c:box(2, 1, 3, 4, 1, 3, "table"); shelves(c, 1, 7, 1, 5); chest(c, 7, 1, 3)
	return c
end

function make.mall()
	local c, mid, top = block({w = 31, d = 23, floors = 3, sh = 5, wall = "concrete_white", trim = "concrete_purple",
		window = "glass_cyan", label = "City Mall", floor = "polished_marble", double = true})
	c:box(mid - 2, 1, 1, mid + 1, 3, 1, "air")
	for f = 0, 2 do
		local y = f * 5 + 1
		-- central open hall with railings
		if f > 0 then
			c:box(11, y - 1, 8, 19, y - 1, 15, "air")
			c:walls(10, y, 7, 20, y, 16, "fence_birch")
		end
		-- shop fronts along both sides
		for i, z in ipairs({3, 9, 15}) do
			local colour = ({"red", "green", "blue", "orange", "pink", "yellow"})[(i + f) % 6 + 1]
			for _, x in ipairs({1, 23}) do
				c:box(x, y + 3, z, x + 6, y + 3, z + 4, "concrete_" .. colour)
				c:box(x + 1, y, z + 1, x + 5, y, z + 1, "table")
				shelves(c, x + 1, x + 5, y, z + 4)
				c:set(x + 3, y + 3, z + 2, "lamp")
			end
		end
	end
	c:box(11, top, 8, 19, top, 15, "glass")
	c:box(13, 1, 10, 17, 1, 13, "polished_granite"); c:box(14, 1, 11, 16, 1, 12, "water_source")
	return c
end

function make.palace()
	local c = canvas(37, 24, 33)
	c:box(1, 0, 1, 35, 0, 31, "polished_limestone")
	-- outer wall with gate
	c:walls(1, 1, 3, 35, 4, 31, "sandstone")
	for x = 1, 35, 2 do c:set(x, 5, 3, "sandstone"); c:set(x, 5, 31, "sandstone") end
	for z = 3, 31, 2 do c:set(1, 5, z, "sandstone"); c:set(35, 5, z, "sandstone") end
	c:box(16, 1, 3, 20, 3, 3, "air")
	-- corner towers with domes
	for _, t in ipairs({{0, 2}, {32, 2}, {0, 28}, {32, 28}}) do
		local x, z = t[1], t[2]
		c:walls(x, 1, z, x + 4, 11, z + 4, "polished_marble")
		c:box(x + 1, 0, z + 1, x + 3, 0, z + 3, "polished_granite")
		c:box(x + 2, 1, z, x + 2, 2, z, "air")
		c:set(x + 2, 8, z, "glass_yellow"); c:set(x + 2, 8, z + 4, "glass_yellow")
		c:box(x, 12, z, x + 4, 12, z + 4, "concrete_orange")
		c:box(x + 1, 13, z + 1, x + 3, 14, z + 3, "concrete_yellow")
		c:box(x + 2, 15, z + 2, x + 2, 16, z + 2, "crystal_block")
		c:set(x + 2, 1, z + 2, "lamp")
	end
	-- main hall
	c:walls(8, 1, 14, 28, 10, 28, "polished_marble")
	c:box(9, 0, 15, 27, 0, 27, "polished_granite")
	c:box(8, 11, 14, 28, 11, 28, "polished_marble")
	c:walls(8, 12, 14, 28, 12, 28, "concrete_yellow")
	for x = 10, 26, 4 do c:box(x, 3, 14, x + 1, 7, 14, "glass_blue"); c:box(x, 3, 28, x + 1, 7, 28, "glass_blue") end
	for z = 17, 25, 4 do c:box(8, 3, z, 8, 7, z + 1, "glass_red"); c:box(28, 3, z, 28, 7, z + 1, "glass_red") end
	c:box(17, 1, 14, 19, 4, 14, "air")
	for _, x in ipairs({14, 16, 20, 22}) do c:box(x, 1, 12, x, 10, 12, "polished_marble") end
	c:box(13, 11, 12, 23, 11, 13, "concrete_yellow")
	-- central dome
	for i = 0, 6 do c:walls(12 + i, 12 + i, 15 + i, 24 - i, 12 + i, 27 - i, i % 2 == 0 and "concrete_orange" or "concrete_yellow") end
	c:box(18, 19, 21, 18, 22, 21, "crystal_block")
	-- throne room: carpet, throne, columns, lamps
	c:box(17, 0, 15, 19, 0, 25, "fabric_red")
	c:box(16, 1, 25, 20, 1, 27, "polished_marble"); c:box(17, 2, 27, 19, 4, 27, "fabric_purple"); c:set(18, 2, 26, "fabric_red")
	for z = 17, 23, 3 do
		for _, x in ipairs({12, 24}) do c:box(x, 1, z, x, 9, z, "polished_limestone"); c:set(x, 10, z, "lamp") end
	end
	chest(c, 10, 1, 27); chest(c, 26, 1, 27)
	-- garden
	c:box(16, 0, 4, 20, 0, 11, "polished_slate")
	for _, x in ipairs({5, 25}) do
		c:box(x, 0, 6, x + 6, 0, 10, "grass_block")
		for i = 0, 6, 2 do c:set(x + i, 1, 7, "red_flower"); c:set(x + i, 1, 9, "yellow_flower") end
	end
	c:sign(15, 2, 2, "Royal Palace")
	return c
end

function make.park()
	local c = canvas(21, 9, 21)
	c:box(0, 0, 0, 20, 0, 20, "grass_block")
	c:box(9, 0, 0, 11, 0, 20, "polished_limestone"); c:box(0, 0, 9, 20, 0, 11, "polished_limestone")
	for x = 0, 20 do if x < 9 or x > 11 then c:set(x, 1, 0, "fence_oak"); c:set(x, 1, 20, "fence_oak") end end
	for z = 0, 20 do if z < 9 or z > 11 then c:set(0, 1, z, "fence_oak"); c:set(20, 1, z, "fence_oak") end end
	c:box(7, 1, 7, 13, 1, 13, "stone_brick"); c:box(8, 1, 8, 12, 1, 12, "water_source")
	c:box(10, 1, 10, 10, 3, 10, "polished_marble"); c:set(10, 4, 10, "lamp")
	for _, p in ipairs({{4, 4}, {16, 4}, {4, 16}, {16, 16}}) do
		local x, z = p[1], p[2]
		c:box(x - 2, 4, z - 2, x + 2, 5, z + 2, "oak_leaves"); c:box(x - 1, 6, z - 1, x + 1, 6, z + 1, "oak_leaves")
		c:box(x, 1, z, x, 4, z, "oak_log")
	end
	for _, z in ipairs({3, 17}) do c:box(6, 1, z, 7, 1, z, "slab_oak_planks"); c:box(13, 1, z, 14, 1, z, "slab_oak_planks") end
	return c
end

function make.stadium()
	local c = canvas(35, 14, 27)
	c:box(5, 0, 5, 29, 0, 21, "grass_block")
	c:walls(6, 0, 6, 28, 0, 20, "concrete_white"); c:box(17, 0, 6, 17, 0, 20, "concrete_white")
	-- stands rising away from the pitch
	for i = 1, 4 do
		local colour = i % 2 == 0 and "concrete_blue" or "concrete_red"
		c:walls(5 - i, 1, 5 - i, 29 + i, i, 21 + i, colour)
	end
	c:box(15, 1, 0, 19, 3, 4, "air")
	for _, x in ipairs({6, 28}) do
		c:box(x, 1, 12, x, 2, 12, "fence_birch"); c:box(x, 1, 14, x, 2, 14, "fence_birch"); c:box(x, 3, 12, x, 3, 14, "fence_birch")
	end
	for _, p in ipairs({{0, 0}, {34, 0}, {0, 26}, {34, 26}}) do
		c:box(p[1], 1, p[2], p[1], 12, p[2], "iron_block"); c:box(p[1], 13, p[2], p[1], 13, p[2], "lamp")
	end
	return c
end

function make.farm()
	local c = canvas(19, 9, 15)
	c:box(0, 0, 0, 18, 0, 14, "dirt")
	for x = 0, 18 do c:set(x, 1, 0, "fence_oak"); c:set(x, 1, 14, "fence_oak") end
	for z = 0, 14 do c:set(0, 1, z, "fence_oak"); c:set(18, 1, z, "fence_oak") end
	c:box(4, 1, 0, 5, 1, 0, "air")
	c:box(2, 0, 2, 7, 0, 12, "grass_block")
	for _, z in ipairs({3, 7, 11}) do c:box(2, 0, z, 7, 0, z, "water_source") end
	c:walls(10, 1, 4, 17, 4, 12, "brick"); c:box(10, 5, 4, 17, 5, 12, "pine_planks")
	c:box(13, 1, 4, 14, 3, 4, "air")
	chest(c, 16, 1, 11); c:box(11, 1, 11, 12, 2, 11, "fabric_yellow"); c:set(13, 4, 8, "lamp")
	return c
end

function make.lighthouse()
	local c = canvas(9, 24, 9)
	for y = 1, 18 do c:walls(2, y, 2, 6, y, 6, (math.floor((y - 1) / 3) % 2 == 0) and "concrete_red" or "concrete_white") end
	c:box(4, 1, 2, 4, 2, 2, "air"); c:door(4, 1, 2)
	for y = 1, 19 do c:set(4, y, 5, "ladder", 4) end
	c:box(1, 19, 1, 7, 19, 7, "polished_slate"); c:set(4, 19, 5, "ladder", 4)
	c:walls(1, 20, 1, 7, 20, 7, "fence_pine")
	c:walls(2, 20, 2, 6, 21, 6, "glass"); c:box(4, 20, 2, 4, 21, 2, "air")
	c:box(3, 20, 3, 5, 21, 3, "lamp")
	c:box(2, 22, 2, 6, 22, 6, "concrete_red"); c:box(3, 23, 3, 5, 23, 5, "concrete_red")
	return c
end

function make.clock_tower()
	local c = canvas(7, 22, 7)
	c:walls(1, 1, 1, 5, 16, 5, "brick")
	c:box(3, 1, 1, 3, 2, 1, "air"); c:door(3, 1, 1)
	for y = 1, 12 do c:set(3, y, 4, "ladder", 4) end
	for _, z in ipairs({1, 5}) do
		c:box(2, 12, z, 4, 14, z, "concrete_white"); c:box(3, 13, z, 3, 14, z, "concrete_black"); c:set(4, 13, z, "concrete_black")
	end
	for i = 0, 3 do c:box(i, 17 + i, i, 6 - i, 17 + i, 6 - i, "concrete_green") end
	c:set(3, 15, 3, "lamp")
	return c
end

function make.bridge()
	local c = canvas(7, 6, 25)
	-- only the deck: no foundation, so it can cross water and valleys
	c.cells = {}
	c:box(0, 1, 0, 6, 5, 24, "air")
	c:box(0, 0, 0, 6, 0, 24, "stone_brick"); c:box(2, 0, 0, 4, 0, 24, "polished_slate")
	for z = 0, 24 do c:set(0, 1, z, "fence_oak"); c:set(6, 1, z, "fence_oak") end
	for z = 0, 24, 6 do c:box(0, 1, z, 0, 3, z, "stone_brick"); c:box(6, 1, z, 6, 3, z, "stone_brick")
		c:set(0, 4, z, "lamp"); c:set(6, 4, z, "lamp") end
	return c
end

function make.town()
	local c = canvas(75, 2, 71)
	c.cells = {}
	c:box(0, 1, 0, 74, 4, 70, "air")
	c:box(0, 0, 0, 74, 0, 70, "grass_block"); c:box(0, -1, 0, 74, -1, 70, "dirt")
	c:box(0, 0, 24, 74, 0, 28, "concrete_grey"); c:box(0, 0, 49, 74, 0, 53, "concrete_grey")
	c:box(35, 0, 0, 39, 0, 70, "concrete_grey")
	for i = 0, 74, 4 do c:set(i, 0, 26, "concrete_white"); c:set(i, 0, 51, "concrete_white") end
	for x = 3, 73, 14 do c:box(x, 1, 29, x, 3, 29, "fence_pine"); c:set(x, 4, 29, "lamp") end
	for _, b in ipairs({{"house", 3, 6}, {"shop", 18, 8}, {"police", 42, 4}, {"house", 62, 6},
			{"fire_station", 3, 32}, {"park", 41, 28}, {"hospital", 3, 55}, {"school", 42, 55}, {"art_studio", 58, 32}}) do
		c:stamp(make[b[1]](), b[2], b[3])
	end
	c.village = {37, 1, 40}
	return c
end

local LIST = {
	{"house", "Small House"}, {"villa", "Villa"}, {"apartments", "Apartment Block"}, {"palace", "Royal Palace"},
	{"police", "Police Station"}, {"fire_station", "Fire Station"}, {"hospital", "Hospital"}, {"school", "School"},
	{"art_studio", "Art Studio"}, {"bank", "Bank"}, {"shop", "Corner Shop"}, {"mall", "Shopping Mall"}, {"hotel", "Grand Hotel"},
	{"park", "Park"}, {"stadium", "Stadium"}, {"farm", "Farm"}, {"lighthouse", "Lighthouse"},
	{"clock_tower", "Clock Tower"}, {"bridge", "Bridge"}, {"town", "Small Town"},
}

---------------------------------------------------------------- turning and placing
-- f: 0 = player faces +z, 1 = +x, 2 = -z, 3 = -x
local function turn(x, z, f)
	if f == 1 then return z, -x elseif f == 2 then return -x, -z elseif f == 3 then return -z, x end
	return x, z
end
local UPSIDE = {[0] = 20, [1] = 23, [2] = 22, [3] = 21}
local WALL = {[4] = 2, [2] = 5, [5] = 3, [3] = 4} -- wallmounted, quarter turn
local function turn_param2(name, p2, f)
	local def = core.registered_nodes[name]
	local kind = def and def.paramtype2
	if f == 0 then return p2 end
	if kind == "wallmounted" then
		for _ = 1, f do p2 = WALL[p2] or p2 end
	elseif kind == "facedir" then
		if core.get_item_group(name, "log") > 0 or name == "afcraft:oak_log" then
			if f % 2 == 1 then p2 = ({[4] = 12, [12] = 4, [8] = 16, [16] = 8})[p2] or p2 end
		elseif p2 < 4 then
			p2 = (p2 + f) % 4
		else
			for k, v in pairs(UPSIDE) do if v == p2 then return UPSIDE[(k + f) % 4] end end
		end
	end
	return p2
end

local function facing(player)
	return core.dir_to_facedir(player:get_look_dir()) % 4
end

local function custom()
	local t = {}
	for key in pairs(storage:to_table().fields) do
		local n = key:match("^design:(.+)$")
		if n then t[#t + 1] = n end
	end
	table.sort(t)
	return t
end

local cache = {}
local function design(id)
	if make[id] then
		cache[id] = cache[id] or make[id]()
		return cache[id]
	end
	local d = core.deserialize(storage:get_string("design:" .. id), true)
	if not d then return end
	local c = setmetatable({w = d.w, h = d.h, d = d.d, cells = {}, signs = {}}, Canvas)
	for i, e in ipairs(d.cells) do c.cells[i] = {x = e[1], y = e[2], z = e[3], name = d.palette[e[4]], p2 = e[5]} end
	return c
end

-- world changes for a design placed in front of the player
local function plan(player, c)
	local f = facing(player)
	local p = vector.round(player:get_pos())
	-- stand on the block below the feet
	local ground = math.floor(player:get_pos().y - 0.5 + 0.5)
	local half = math.floor(c.w / 2)
	local function world(x, y, z)
		local dx, dz = turn(x - half, z + 3, f)
		return vector.new(p.x + dx, ground + y, p.z + dz)
	end
	local changes = {}
	for _, e in pairs(c.cells) do
		changes[#changes + 1] = {pos = world(e.x, e.y, e.z), rank = e.y,
			node = {name = e.name, param2 = turn_param2(e.name, e.p2, f)}}
	end
	-- bottom up, so that torches, plants and doors have something to stand on
	table.sort(changes, function(a, b) return a.rank < b.rank end)
	return changes, world
end

local function bounds_of(changes)
	local lo, hi = vector.new(changes[1].pos), vector.new(changes[1].pos)
	for _, ch in ipairs(changes) do
		for _, a in ipairs({"x", "y", "z"}) do lo[a] = math.min(lo[a], ch.pos[a]); hi[a] = math.max(hi[a], ch.pos[a]) end
	end
	return lo, hi
end

local function say(name, text) core.chat_send_player(name, "[Buildings] " .. text) end
local busy = {}

local function place(name, id, done, workers)
	local player = core.get_player_by_name(name)
	if not player then return end
	if not core.is_creative_enabled(name) then return say(name, "Ready-made buildings work in Creative worlds only.") end
	if busy[name] then return say(name, "Still building the last one. Open Buildings to finish or stop it.") end
	local c = design(id)
	if not c then return say(name, "That design no longer exists.") end
	local changes, world = plan(player, c)
	local lo, hi = bounds_of(changes)
	busy[name] = true
	say(name, workers and "The building crew is on the way..." or "Building...")
	-- generate the land first, so nothing is lost at unexplored edges
	core.emerge_area(lo, hi, function(_, _, left)
		if left ~= 0 then return end
		core.after(0, function()
			if not core.get_player_by_name(name) then busy[name] = nil return end
			local facing = player:get_look_horizontal()
			local needed = {}
			core.load_area(lo, hi)
			for _, ch in ipairs(changes) do
				local old = core.get_node(ch.pos)
				if old.name ~= ch.node.name or old.param2 ~= ch.node.param2 then needed[#needed + 1] = ch end
			end
			local function finished()
			busy[name] = nil
			for _, s in ipairs(c.signs) do
				local pos = world(s.x, s.y, s.z)
				if core.get_node(pos).name == "afcraft:sign" then
					local meta = core.get_meta(pos)
					meta:set_string("text", s.text); meta:set_string("infotext", s.text)
				end
			end
			for _, t in ipairs(c.traffic or {}) do afcraft.traffic.add(t, world) end
			if c.village then afcraft.add_village(world(unpack(c.village))) end
			for _, e in ipairs(c.entities or {}) do
				local at = world(e[1], e[2], e[3])
				local taken = false
				for _, o in ipairs(core.get_objects_inside_radius(at, e[5] and 0.6 or 1.5)) do
					local le = o:get_luaentity()
					if le and le.name == e[4] then taken = true end
				end
				local data = e[5] == "stay" and ("stay:" .. core.pos_to_string(at) .. "|" .. (e[6] or "")) or nil
				local obj = not taken and core.add_entity(vector.offset(at, 0, e[4] == "afcraft:train" and 0 or -0.45, 0), e[4], data)
				-- parked facing you; the train along the track
				if obj then obj:set_yaw(facing + (e[4] == "afcraft:train" and -math.pi / 2 or math.pi)) end
			end
			if done then done() end
			end
			if not workers then return afcraft.builder.apply(name, needed, true, finished) end
			local label = id
			for _, e in ipairs(LIST) do if e[1] == id then label = e[2]:gsub("^.-: ", ""):gsub(" %(.-%)$", "") end end
			afcraft.crew.start(name, label, needed, finished, function() busy[name] = nil end)
		end)
	end)
end

local function outline(name, id)
	local player = core.get_player_by_name(name)
	local c = design(id)
	if not (player and c) then return end
	local lo, hi = bounds_of(plan(player, c))
	lo.y = math.floor(player:get_pos().y + 0.5)
	local function dot(x, y, z)
		core.add_particle({pos = {x = x, y = y, z = z}, expirationtime = 10, size = 3, glow = 14,
			texture = "af_wand.png^[colorize:#ffd150:255", playername = name})
	end
	for x = lo.x, hi.x, 2 do dot(x, lo.y, lo.z); dot(x, lo.y, hi.z); dot(x, hi.y, lo.z); dot(x, hi.y, hi.z) end
	for z = lo.z, hi.z, 2 do dot(lo.x, lo.y, z); dot(hi.x, lo.y, z); dot(lo.x, hi.y, z); dot(hi.x, hi.y, z) end
	for y = lo.y, hi.y, 2 do dot(lo.x, y, lo.z); dot(hi.x, y, lo.z); dot(lo.x, y, hi.z); dot(hi.x, y, hi.z) end
end

-- save the Builder Wand selection as your own design (kept in this world)
local function save(name, title)
	title = (title or ""):gsub("[^%w %-_]", ""):sub(1, 24):gsub("^%s+", ""):gsub("%s+$", "")
	if title == "" then return say(name, "Type a name first.") end
	if make[title] then return say(name, "That name is taken.") end
	local player = core.get_player_by_name(name)
	local lo, hi = afcraft.builder.selection(name)
	if not (player and lo) then return end
	local f = facing(player)
	local back = (4 - f) % 4
	local cells, palette, index = {}, {}, {}
	local minx, minz = math.huge, math.huge
	for x = lo.x, hi.x do for y = lo.y, hi.y do for z = lo.z, hi.z do
		local p = vector.new(x, y, z)
		core.load_area(p)
		local n = core.get_node(p)
		if n.name ~= "ignore" then
			if not index[n.name] then palette[#palette + 1] = n.name; index[n.name] = #palette end
			local lx, lz = turn(x - lo.x, z - lo.z, back)
			minx, minz = math.min(minx, lx), math.min(minz, lz)
			cells[#cells + 1] = {lx, y - lo.y, lz, index[n.name], turn_param2(n.name, n.param2, back)}
		end
	end end end
	local w, d = 0, 0
	for _, e in ipairs(cells) do
		e[1], e[3] = e[1] - minx, e[3] - minz
		w, d = math.max(w, e[1] + 1), math.max(d, e[3] + 1)
	end
	storage:set_string("design:" .. title, core.serialize({w = w, h = hi.y - lo.y, d = d, cells = cells, palette = palette}))
	say(name, "Saved \"" .. title .. "\". It is in the Buildings list.")
	return true
end

---------------------------------------------------------------- screen
-- one tab per kind of building; the first matching word in the design's id decides
local CATS = {{"all", "All"}, {"tall", "Towers"}, {"homes", "Homes"}, {"city", "City"}, {"travel", "Travel"},
	{"village", "Village"}, {"fun", "Fun"}, {"mine", "Mine"}}
local WORDS = {
	{"tall", {"tower", "needle", "lighthouse"}},
	{"travel", {"car_park", "airport", "jumbo", "jet", "cargo", "ship", "train", "railway", "metro", "harbour", "race_track", "bridge", "station_space"}},
	{"city", {"police", "fire_station", "hospital", "school", "bank", "shop", "mall", "market", "hotel", "court", "museum", "dhaba", "studio", "bakery", "pizza", "cafe", "restaurant", "cinema", "gym", "petrol", "bus_stop", "crossroads", "office", "university", "showroom", "city", "plaza", "fountain", "park_city", "clock"}},
	{"village", {"village", "cottage", "mud_hut", "timber", "windmill", "farm", "town", "_farm", "trading"}},
	{"homes", {"home", "house", "villa", "cabin", "haveli", "apartments", "flats", "camp", "bedroom", "storage", "base"}},
}
local function category(id)
	if id == "water_park" or id == "park" or id == "playground" then return "fun" end
	for _, w in ipairs(WORDS) do
		for _, word in ipairs(w[2]) do if id:find(word, 1, true) then return w[1] end end
	end
	return "fun"
end

local view = {} -- player name -> {cat, find, id}
local function entries(name)
	local v = view[name]
	local t = {}
	local function add(id, label, own)
		local cat = own and "mine" or category(id)
		if (v.cat == "all" or v.cat == cat) and (v.find == "" or label:lower():find(v.find, 1, true)) then
			t[#t + 1] = {id = id, label = label, own = own}
		end
	end
	for _, e in ipairs(LIST) do add(e[1], e[2]) end
	for _, n in ipairs(custom()) do add(n, "My design: " .. n, true) end
	return t
end
local function selected(name, list)
	for i, e in ipairs(list) do if e.id == view[name].id then return i, e end end
	if list[1] then view[name].id = list[1].id end
	return 1, list[1]
end

local function show(name)
	if not core.is_creative_enabled(name) then return say(name, "Ready-made buildings work in Creative worlds only.") end
	view[name] = view[name] or {cat = "all", find = ""}
	local v = view[name]
	local list, labels = entries(name), {}
	local index, sel = selected(name, list)
	for i, e in ipairs(list) do labels[i] = F(e.label) end
	local fs = {"formspec_version[4]size[" .. afcraft.MENU .. "]style_type[label;font=bold;font_size=+4]label[0.5,0.6;Ready-made buildings]",
		"style_type[label;font=normal;font_size=+0]",
		"field[9,0.3;4.2,0.65;find;;" .. F(v.find) .. "]field_close_on_enter[find;false]button[13.4,0.3;1.5,0.65;search;Find]"}
	for i, c in ipairs(CATS) do
		if c[1] == v.cat then fs[#fs + 1] = "style[cat_" .. c[1] .. ";bgcolor=#ffb02e;textcolor=#ffffff;font=bold]" end
		fs[#fs + 1] = ("button[%f,1.25;1.75,0.75;cat_%s;%s]"):format(0.5 + (i - 1) * 1.807, c[1], c[2])
	end
	fs[#fs + 1] = ("textlist[0.5,2.3;9,8.5;list;%s;%d]"):format(table.concat(labels, ","), index)
	fs[#fs + 1] = ("label[9.9,2.5;%d designs]"):format(#list)
	local job = afcraft.crew.jobs[name]
	if sel then
		local c = design(sel.id)
		fs[#fs + 1] = "textarea[9.9,2.85;5,1.1;;;" .. F(sel.label) .. "]" ..
			("label[9.9,4.15;%d wide, %d deep]"):format(c.w, c.d)
		if not job then
			fs[#fs + 1] = "style[place;bgcolor=#ffb02e;font=bold]button_exit[9.9,4.6;5,1.1;place;Build with workers]" ..
				"button_exit[9.9,5.9;5,0.9;instant;Build instantly]button_exit[9.9,7;5,0.9;outline;Show outline]"
		end
		if sel.own then fs[#fs + 1] = "button[9.9,9.9;5,0.9;delete;Delete this design]" end
	else
		fs[#fs + 1] = "label[9.9,3.3;Nothing here yet.]"
	end
	if job then
		fs[#fs + 1] = "button_exit[9.9,4.6;5,1.1;crew_finish;Finish it now]button_exit[9.9,5.9;5,0.9;crew_stop;Stop building]"
	end
	fs[#fs + 1] = "button_exit[9.9,8.1;5,0.9;undo;Undo last build]" ..
		"label[0.5,11.3;Save your own: mark two corners with the Builder Wand, then type a name.]" ..
		"field[0.5,11.65;9,0.75;title;;]field_close_on_enter[title;false]button[9.9,11.65;5,0.75;save;Save my design]" ..
		"label[0.5,12.9;Land in the way is replaced. Chests holding items are kept.]"
	core.show_formspec(name, "afcraft:presets", table.concat(fs))
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:presets" then return end
	local name = player:get_player_name()
	if not core.is_creative_enabled(name) then return true end
	view[name] = view[name] or {cat = "all", find = ""}
	local v = view[name]
	local list = entries(name)
	local redraw = false
	if fields.list then
		local ev = core.explode_textlist_event(fields.list)
		if ev.index and list[ev.index] then redraw = v.id ~= list[ev.index].id; v.id = list[ev.index].id end
	end
	local _, sel = selected(name, list)
	for _, c in ipairs(CATS) do
		if fields["cat_" .. c[1]] then v.cat, redraw = c[1], true end
	end
	if fields.search or fields.key_enter_field == "find" then
		v.find, redraw = (fields.find or ""):lower():sub(1, 30), true
		v.cat = "all"
	elseif fields.crew_finish then afcraft.crew.finish(name)
	elseif fields.crew_stop then afcraft.crew.stop(name)
	elseif fields.place and sel then place(name, sel.id, nil, true)
	elseif fields.instant and sel then place(name, sel.id)
	elseif fields.outline and sel then outline(name, sel.id)
	elseif fields.undo then afcraft.builder.run(name, "undo")
	elseif fields.delete and sel and sel.own then
		storage:set_string("design:" .. sel.id, "")
		v.id, redraw = nil, true
	elseif fields.save or fields.key_enter_field == "title" then
		redraw = save(name, fields.title) or false
	end
	if redraw then show(name) end
	return true
end)

core.register_tool("afcraft:planner", {description = "Building Planner\nUse to choose a ready-made building.",
	af_cat = "item", inventory_image = "af_wand.png^[colorize:#3b82f6:150",
	on_use = function(stack, user) if user then show(user:get_player_name()) end return stack end,
	on_place = function(stack, user) if user then show(user:get_player_name()) end return stack end,
	on_secondary_use = function(stack, user) if user then show(user:get_player_name()) end return stack end})

core.register_chatcommand("buildings", {description = "Ready-made buildings (Creative)",
	func = function(name) show(name) return true end})
core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	view[name], busy[name] = nil, nil
end)

afcraft.presets = {list = LIST, place = place, show = show, category = category, save = save, design = design, plan = plan, make = make, canvas = canvas, block = block} -- also used by tests
