-- Houses, towers, ruins, wells and small villages in newly generated land.
-- Everything is derived from the world seed and the chunk position.
local GROUND = {["afcraft:grass_block"] = true, ["afcraft:snowy_grass"] = true, ["afcraft:sand"] = true}
local seed = tonumber(core.get_mapgen_setting("seed")) or 0
seed = seed % 2147483647

local function set(o, x, y, z, name, p2)
	core.set_node({x = o.x + x, y = o.y + y, z = o.z + z}, {name = name == "air" and "air" or "afcraft:" .. name, param2 = p2 or 0})
end

local function box(o, x1, y1, z1, x2, y2, z2, name)
	for x = x1, x2 do for y = y1, y2 do for z = z1, z2 do set(o, x, y, z, name) end end end
end

local function loot(o, x, y, z, rng, p2)
	set(o, x, y, z, "chest", p2)
	local inv = core.get_meta({x = o.x + x, y = o.y + y, z = o.z + z}):get_inventory()
	local table_ = {{"bread", 4}, {"apple", 5}, {"torch", 8}, {"coal", 6}, {"seeds", 6}, {"iron_ingot", 3},
		{"oak_sapling", 2}, {"crystal", 1}}
	for _ = 1, rng:next(2, 4) do
		local item = table_[rng:next(1, #table_)]
		inv:set_stack("main", rng:next(1, 32), "afcraft:" .. item[1] .. " " .. rng:next(1, item[2]))
	end
end

-- o is the ground block in the corner; everything stands on y = 1
local function foundation(o, w, d, floor)
	box(o, 0, -3, 0, w - 1, -1, d - 1, "cobblestone")
	box(o, 0, 0, 0, w - 1, 0, d - 1, floor)
	box(o, 0, 1, 0, w - 1, 7, d - 1, "air")
end

local build = {}
function build.cottage(o, rng)
	local wood = ({"oak", "birch", "pine"})[rng:next(1, 3)]
	foundation(o, 7, 7, "cobblestone")
	box(o, 1, 0, 1, 5, 0, 5, wood .. "_planks")
	box(o, 0, 1, 0, 6, 3, 6, wood .. "_planks")
	box(o, 1, 1, 1, 5, 3, 5, "air")
	for _, c in ipairs({{0, 0}, {0, 6}, {6, 0}, {6, 6}}) do box(o, c[1], 1, c[2], c[1], 3, c[2], wood .. "_log") end
	for _, c in ipairs({{0, 3}, {6, 3}, {3, 6}}) do set(o, c[1], 2, c[2], "glass_pane") end
	box(o, 0, 4, 0, 6, 4, 6, "cobblestone")
	box(o, 1, 5, 1, 5, 5, 5, "slab_cobblestone")
	set(o, 3, 1, 0, "door_" .. wood .. "_bottom_closed", 2)
	set(o, 3, 2, 0, "door_" .. wood .. "_top_closed", 2)
	set(o, 1, 1, 5, "bed_head")
	set(o, 1, 1, 4, "bed")
	set(o, 5, 1, 5, "table")
	set(o, 5, 1, 1, "furnace", 3)
	loot(o, 1, 1, 1, rng, 1)
	set(o, 3, 3, 5, "torch", 4)
end

function build.tower(o, rng)
	foundation(o, 5, 5, "stone_brick")
	box(o, 0, 1, 0, 4, 9, 4, "stone_brick")
	box(o, 1, 1, 1, 3, 9, 3, "air")
	box(o, 2, 1, 0, 2, 2, 0, "air")
	box(o, 0, 9, 0, 4, 9, 4, "stone_brick")
	for _, c in ipairs({{0, 0}, {0, 2}, {0, 4}, {2, 0}, {2, 4}, {4, 0}, {4, 2}, {4, 4}}) do set(o, c[1], 10, c[2], "stone_brick") end
	for y = 1, 9 do set(o, 2, y, 3, "ladder", 4) end
	for _, c in ipairs({{0, 2}, {4, 2}, {2, 4}}) do set(o, c[1], 6, c[2], "glass_pane") end
	loot(o, 1, 10, 1, rng)
end

function build.ruin(o, rng)
	foundation(o, 7, 7, "sandstone")
	for _, c in ipairs({{0, 0}, {0, 6}, {6, 0}, {6, 6}, {0, 3}, {6, 3}}) do
		box(o, c[1], 1, c[2], c[1], rng:next(1, 4), c[2], "sandstone")
	end
	for x = 1, 5 do if rng:next(1, 2) == 1 then set(o, x, 1, 6, "mossy_cobblestone") end end
	set(o, 3, 1, 3, "polished_marble")
	loot(o, 3, 2, 3, rng)
end

function build.well(o)
	foundation(o, 5, 5, "cobblestone")
	box(o, 1, 1, 1, 3, 1, 3, "cobblestone")
	set(o, 2, 0, 2, "water_source")
	set(o, 2, -1, 2, "water_source")
	set(o, 2, 1, 2, "air")
	for _, c in ipairs({{1, 1}, {1, 3}, {3, 1}, {3, 3}}) do box(o, c[1], 2, c[2], c[1], 3, c[2], "fence_oak") end
	box(o, 1, 4, 1, 3, 4, 3, "slab_stone_brick")
end

-- height of natural ground in a column, ignoring plants and trees
local function ground_at(x, z, ymin, ymax)
	for y = ymax, ymin, -1 do
		local name = core.get_node({x = x, y = y, z = z}).name
		if GROUND[name] then return y, name end
		if name ~= "air" and core.get_item_group(name, "log") == 0 and core.get_item_group(name, "leaves") == 0
				and core.get_item_group(name, "attached_node") == 0 and name ~= "afcraft:cactus" then
			return nil
		end
	end
end

local function site(x, z, w, d, minp, maxp)
	if x < minp.x or z < minp.z or x + w - 1 > maxp.x or z + d - 1 > maxp.z then return end
	local y, name = ground_at(x + math.floor(w / 2), z + math.floor(d / 2), math.max(minp.y, 2), maxp.y - 14)
	if not y then return end
	for _, c in ipairs({{0, 0}, {w - 1, 0}, {0, d - 1}, {w - 1, d - 1}}) do
		local cy = ground_at(x + c[1], z + c[2], math.max(minp.y, 2), maxp.y - 14)
		if not cy or math.abs(cy - y) > 2 then return end
	end
	return {x = x, y = y, z = z}, name
end

core.register_on_generated(function(minp, maxp)
	if maxp.y < 8 or minp.y > 64 then return end
	local rng = PcgRandom((seed + minp.x * 341873 + minp.z * 132897 + minp.y * 7919) % 2147483647)
	local roll = rng:next(1, 100)
	if roll > 55 then return end
	-- try a few places in the chunk until one is flat enough
	for _ = 1, 10 do
		if roll <= 8 then -- village: a well with houses around it
			local x, z = minp.x + rng:next(0, 44), minp.z + rng:next(0, 44)
			local o = site(x + 14, z + 14, 5, 5, minp, maxp)
			if o then
				build.well(o)
				for _, off in ipairs({{0, 14}, {28, 14}, {14, 0}, {14, 28}, {0, 0}, {28, 28}}) do
					local h = site(x + off[1], z + off[2], 7, 7, minp, maxp)
					if h then build.cottage(h, rng) end
				end
				core.log("action", "[afcraft] village at " .. core.pos_to_string(o))
				afcraft.add_village({x = o.x + 2, y = o.y + 1, z = o.z + 2})
				return
			end
		else
			local kind = ({"cottage", "tower", "well"})[rng:next(1, 3)]
			local o, ground = site(minp.x + rng:next(2, 70), minp.z + rng:next(2, 70), 7, 7, minp, maxp)
			if o then
				if ground == "afcraft:sand" then
					if o.y < 5 or rng:next(1, 3) ~= 1 then return end
					kind = "ruin"
				end
				build[kind](o, rng)
				core.log("action", "[afcraft] " .. kind .. " at " .. core.pos_to_string(o))
				return
			end
		end
	end
end)

afcraft.structures = build -- used by tests
