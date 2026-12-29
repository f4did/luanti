local function biome(name, top, filler, heat, humidity, extra)
	local d = {name = name, node_top = top, depth_top = 1, node_filler = filler, depth_filler = 3,
		node_riverbed = "afcraft:sand", depth_riverbed = 2, y_min = 4, y_max = 31000,
		heat_point = heat, humidity_point = humidity}
	for k, v in pairs(extra or {}) do d[k] = v end
	core.register_biome(d)
end
biome("plains", "afcraft:grass_block", "afcraft:dirt", 55, 35)
biome("forest", "afcraft:grass_block", "afcraft:dirt", 50, 70)
biome("birch_forest", "afcraft:grass_block", "afcraft:dirt", 40, 55)
biome("taiga", "afcraft:snowy_grass", "afcraft:dirt", 22, 75)
biome("desert", "afcraft:sand", "afcraft:sand", 90, 15, {depth_filler = 5, node_stone = "afcraft:stone"})
biome("badlands", "afcraft:terracotta", "afcraft:terracotta", 88, 42, {depth_filler = 8})
biome("swamp", "afcraft:moss", "afcraft:clay", 72, 85)
biome("snow", "afcraft:snowy_grass", "afcraft:dirt", 12, 40)
biome("shore", "afcraft:sand", "afcraft:sand", 55, 50, {y_min = -8, y_max = 3})
biome("seabed", "afcraft:gravel", "afcraft:gravel", 55, 50, {y_min = -31000, y_max = -9})

local function ore(name, scarcity, num, size, ymax, ymin)
	core.register_ore({ore_type = "scatter", ore = "afcraft:" .. name, wherein = "afcraft:stone",
		clust_scarcity = scarcity, clust_num_ores = num, clust_size = size, y_min = ymin or -31000, y_max = ymax})
end
ore("coal_ore", 9 * 9 * 9, 8, 3, 64)
ore("iron_ore", 12 * 12 * 12, 5, 3, 16)
ore("crystal_ore", 20 * 20 * 20, 3, 2, -48)
ore("gravel", 16 * 16 * 16, 24, 4, 0)
ore("granite", 18 * 18 * 18, 90, 6, 31000)
ore("limestone", 18 * 18 * 18, 90, 6, 31000)
ore("marble", 22 * 22 * 22, 70, 6, 0)
ore("slate", 20 * 20 * 20, 90, 6, -20)
ore("basalt", 20 * 20 * 20, 90, 6, -60)
ore("nightstone", 26 * 26 * 26, 20, 4, -100)
core.register_ore({ore_type = "scatter", ore = "afcraft:clay", wherein = "afcraft:sand",
	clust_scarcity = 10 * 10 * 10, clust_num_ores = 20, clust_size = 4, y_min = -8, y_max = 2})

local function deco(def)
	def.sidelen = 16
	def.y_min = def.y_min or 4
	def.y_max = 31000
	core.register_decoration(def)
end
local function trees(name, wood, height, on, biomes, ratio)
	deco({name = name, deco_type = "schematic", place_on = on, biomes = biomes, fill_ratio = ratio,
		schematic = afcraft.tree(wood, height), flags = "place_center_x, place_center_z"})
end
local G, SG = "afcraft:grass_block", "afcraft:snowy_grass"
for _, h in ipairs({4, 5, 6}) do
	trees("forest_oak_" .. h, "oak", h, G, {"forest"}, 0.007)
	trees("birch_" .. h, "birch", h + 1, G, {"birch_forest"}, 0.006)
	trees("pine_" .. h, "pine", h + 2, SG, {"taiga"}, 0.008)
end
trees("plains_oak", "oak", 5, G, {"plains"}, 0.0006)
trees("snow_pine", "pine", 7, SG, {"snow"}, 0.0015)
trees("swamp_oak", "oak", 4, "afcraft:moss", {"swamp"}, 0.006)

for flower, ratio in pairs({tall_grass = 0.08, red_flower = 0.006, yellow_flower = 0.006}) do
	deco({name = flower, deco_type = "simple", place_on = G,
		biomes = {"plains", "forest", "birch_forest"}, fill_ratio = ratio, decoration = "afcraft:" .. flower})
end
deco({name = "cactus", deco_type = "simple", place_on = "afcraft:sand", biomes = {"desert"},
	fill_ratio = 0.003, decoration = "afcraft:cactus", height = 2, height_max = 4})
