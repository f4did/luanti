-- A shopping mall with real shops: an open atrium with stairs and a fountain, and six
-- shops on each of three floors, each with a counter, goods and someone to serve you.
local P = afcraft.presets
local W = {} -- what each kind of shop looks like

P.make.mall = function()
	local c, mid = P.block({w = 31, d = 23, floors = 3, sh = 5, wall = "concrete_white", trim = "concrete_purple",
		window = "glass_cyan", label = "City Mall", floor = "polished_marble", double = true})
	c.entities = {}
	local function who(x, y, z, role, shop) c.entities[#c.entities + 1] = {x, y, z, "afcraft:villager_" .. role, "stay", shop} end
	c:box(mid - 2, 1, 1, mid + 1, 3, 1, "air")

	-- shops: x 1..7 on the left, 23..29 on the right, three along each side
	local floors = {
		{"cars", "food", "general", "cars", "food", "clothes"},
		{"pets", "books", "clothes", "home", "general", "books"},
		{"home", "games", "food", "pets", "clothes", "games"}}
	local colours = {cars = "red", food = "orange", general = "green", clothes = "pink", pets = "yellow", books = "blue", home = "brown", games = "purple"}
	for f = 0, 2 do
		local y = f * 5 + 1
		for i, kind in ipairs(floors[f + 1]) do
			local left = i <= 3
			local z = 2 + ((i - 1) % 3) * 7
			local back, front, step = left and 1 or 29, left and 7 or 23, left and 1 or -1
			local x = function(n) return back + step * n end -- n blocks out from the outer wall
			-- party walls, a coloured band over the opening, a floor mat and lights
			for _, wz in ipairs({z - 1, z + 6}) do
				if wz >= 2 and wz <= 21 then c:box(math.min(back, front), y, wz, math.max(back, front), y + 3, wz, "concrete_white") end
			end
			local last = math.min(z + 5, 21)
			c:box(front, y + 3, z, front, y + 3, last, "concrete_" .. colours[kind])
			c:box(x(1), y - 1, z, x(5), y - 1, last, "checker_" .. colours[kind])
			c:set(x(2), y + 3, z + 2, "neon_white")
			W[kind](c, x, y, z, left, who)
		end
	end

	-- the atrium: openings upstairs with railings, a fountain below
	for f = 1, 2 do
		local y = f * 5 + 1
		c:box(11, y - 1, 8, 19, y - 1, 15, "air")
		c:walls(10, y, 7, 20, y, 16, "fence_birch")
	end
	c:walls(13, 1, 10, 17, 1, 13, "polished_marble")
	c:box(14, 0, 11, 16, 0, 12, "neon_cyan")
	c:box(14, 1, 11, 16, 1, 12, "water_source")
	for _, p in ipairs({{9, 5}, {21, 5}, {9, 18}, {21, 18}}) do c:set(p[1], 1, p[2], "pot_bush") end
	for z = 10, 13 do c:set(9, 1, z, "sofa_blue", 3); c:set(21, 1, z, "sofa_blue", 1) end
	-- two flights of stairs; the headroom above each step is cleared
	local function stairs(x1, base)
		for n = 1, 5 do
			local z = 10 + n
			for x = x1, x1 + 1 do
				for up = 1, 3 do c:set(x, base + n + up, z, "air") end
				c:set(x, base + n, z, "stair_stone_brick")
			end
		end
		c:box(x1, base + 6, 16, x1 + 1, base + 6, 16, "air")
	end
	stairs(11, 0)
	stairs(8, 5)
	return c
end

local function counter(c, x, y, z) for k = 1, 3 do c:set(x(4), y, z + k, "counter", 0) end end

function W.general(c, x, y, z, left, who)
	counter(c, x, y, z)
	for k = 0, 4 do c:set(x(0), y, z + k, "crate"); c:set(x(0), y + 1, z + k, k % 2 == 0 and "barrel" or "lantern") end
	who(x(3), y, z + 2, "shopkeeper", "general")
end
function W.food(c, x, y, z, left, who)
	counter(c, x, y, z)
	c:set(x(0), y, z, "fridge", left and 3 or 1); c:set(x(0), y, z + 1, "fridge", left and 3 or 1); c:set(x(0), y, z + 2, "sink")
	c:set(x(0), y, z + 3, "fireplace_on", left and 3 or 1); c:set(x(5), y, z, "table"); c:set(x(5), y, z + 4, "table")
	c:set(x(6), y, z, "stool_oak"); c:set(x(6), y, z + 4, "stool_oak")
	who(x(3), y, z + 2, "chef", "food")
end
function W.cars(c, x, y, z, left, who)
	c:set(x(4), y, z, "counter")
	c.entities[#c.entities + 1] = {x(2), y, z + 3, "afcraft:" .. (left and "sports_car" or "sedan")}
	c:box(x(0), y + 2, z, x(0), y + 2, z + 4, "neon_red")
	who(x(4), y, z + 1, "man", "cars")
end
function W.clothes(c, x, y, z, left, who)
	counter(c, x, y, z)
	local cols = {"red", "blue", "green", "yellow", "pink"}
	for k = 0, 4 do
		c:set(x(0), y, z + k, "cabinet", left and 3 or 1)
		c:set(x(0), y + 1, z + k, "fabric_" .. cols[k + 1])
		c:set(x(1), y, z + k, "carpet_" .. cols[k + 1])
	end
	who(x(3), y, z + 2, "woman", "general")
end
function W.pets(c, x, y, z, left, who)
	counter(c, x, y, z)
	for k = 0, 4 do c:set(x(2), y, z + k, "fence_birch") end
	c.entities[#c.entities + 1] = {x(0), y, z + 1, "afcraft:pet_dog"}
	c.entities[#c.entities + 1] = {x(0), y, z + 3, "afcraft:pet_cat"}
	c.entities[#c.entities + 1] = {x(1), y, z + 2, "afcraft:pet_rabbit"}
	who(x(3), y, z + 2, "petkeeper", "pets")
end
function W.books(c, x, y, z, left, who)
	counter(c, x, y, z)
	c:box(x(0), y, z, x(0), y + 1, z + 4, "bookshelf")
	c:set(x(1), y, z, "sofa_green", left and 3 or 1); c:set(x(1), y, z + 4, "chair_oak", left and 3 or 1)
	who(x(3), y, z + 2, "librarian", "books")
end
function W.home(c, x, y, z, left, who)
	counter(c, x, y, z)
	c:set(x(0), y, z, "tv_on", left and 3 or 1); c:set(x(2), y, z, "sofa_red", left and 1 or 3)
	c:set(x(0), y, z + 2, "lamp_post"); c:set(x(0), y, z + 4, "computer_on", left and 3 or 1); c:set(x(2), y, z + 4, "chair_birch", left and 1 or 3)
	who(x(3), y, z + 2, "shopkeeper", "home")
end
function W.games(c, x, y, z, left, who)
	for k = 0, 4, 2 do c:set(x(0), y, z + k, "computer_on", left and 3 or 1); c:set(x(1), y, z + k, "stool_pine") end
	c:set(x(0), y + 1, z + 2, "neon_purple"); c:set(x(4), y, z + 4, "pot_red")
	who(x(4), y, z + 2, "man")
end
