local S = afcraft.sounds
local function node(name, desc, def)
	def.description = desc
	def.tiles = def.tiles or {"af_" .. name .. ".png"}
	core.register_node("afcraft:" .. name, def)
end

node("grass_block", "Grass Block", {tiles = {"af_grass_top.png", "af_dirt.png", "af_grass_side.png"},
	groups = {soil = 2}, sounds = S.soil, drop = "afcraft:dirt"})
node("snowy_grass", "Snowy Grass Block", {tiles = {"af_snow.png", "af_dirt.png", "af_snow_side.png"},
	groups = {soil = 2}, sounds = S.soil, drop = "afcraft:dirt"})
node("dirt", "Dirt", {groups = {soil = 2}, sounds = S.soil})
node("sand", "Sand", {groups = {soil = 3, falling_node = 1}, sounds = S.sand})
node("gravel", "Gravel", {groups = {soil = 2, falling_node = 1}, sounds = S.sand})
node("snow", "Snow Block", {groups = {soil = 3}, sounds = S.sand})
node("stone", "Stone", {groups = {stone = 2}, sounds = S.stone, drop = "afcraft:cobblestone"})
node("cobblestone", "Cobblestone", {groups = {stone = 2}, sounds = S.stone})
node("stone_brick", "Stone Brick", {groups = {stone = 2}, sounds = S.stone})
node("brick", "Clay Brick", {groups = {stone = 2}, sounds = S.stone})
node("coal_ore", "Coal Ore", {groups = {stone = 2}, sounds = S.stone, drop = "afcraft:coal"})
node("iron_ore", "Iron Ore", {groups = {stone = 1}, sounds = S.stone, drop = "afcraft:raw_iron"})
node("crystal_ore", "Crystal Ore", {groups = {stone = 1}, sounds = S.stone, drop = "afcraft:crystal"})
node("oak_log", "Oak Log", {tiles = {"af_log_top.png", "af_log_top.png", "af_log_side.png"},
	paramtype2 = "facedir", on_place = core.rotate_node, groups = {wood = 2}, sounds = S.wood})
node("oak_planks", "Oak Planks", {groups = {wood = 2}, sounds = S.wood})
node("oak_leaves", "Oak Leaves", {drawtype = "allfaces_optional", paramtype = "light",
	groups = {leaves = 3}, sounds = S.leaves})
node("glass", "Glass", {drawtype = "glasslike_framed_optional", paramtype = "light",
	use_texture_alpha = "clip", sunlight_propagates = true, groups = {cracky = 3}, sounds = S.glass})
node("lamp", "Lamp", {paramtype = "light", light_source = 14, groups = {cracky = 3}, sounds = S.glass})
node("cactus", "Cactus", {tiles = {"af_cactus_top.png", "af_cactus_top.png", "af_cactus_side.png"},
	groups = {wood = 3}, sounds = S.wood, damage_per_second = 1})

for name, desc in pairs({red_flower = "Red Flower", yellow_flower = "Yellow Flower", tall_grass = "Tall Grass"}) do
	node(name, desc, {drawtype = "plantlike", paramtype = "light", sunlight_propagates = true,
		walkable = false, buildable_to = true, inventory_image = "af_" .. name .. ".png",
		groups = {leaves = 3, attached_node = 1}, sounds = S.leaves,
		selection_box = {type = "fixed", fixed = {-0.3, -0.5, -0.3, 0.3, 0.2, 0.3}}})
end

local function water(name, tex, renew, range)
	for _, kind in ipairs({"source", "flowing"}) do
		local tile = {name = tex, backface_culling = false}
		core.register_node("afcraft:" .. name .. "_" .. kind, {
			description = (kind == "source") and "Water" or "Flowing Water",
			drawtype = (kind == "source") and "liquid" or "flowingliquid",
			waving = 3, tiles = {tex}, special_tiles = {tile, tile},
			use_texture_alpha = "blend", paramtype = "light",
			paramtype2 = (kind == "flowing") and "flowingliquid" or nil,
			walkable = false, pointable = false, diggable = false, buildable_to = true,
			drowning = 1, liquidtype = kind, liquid_viscosity = 1,
			liquid_alternative_flowing = "afcraft:" .. name .. "_flowing",
			liquid_alternative_source = "afcraft:" .. name .. "_source",
			liquid_renewable = renew, liquid_range = range,
			post_effect_color = {a = 110, r = 20, g = 70, b = 140},
			groups = {water = 3, liquid = 3, not_in_creative_inventory = (kind == "flowing") and 1 or nil},
		})
	end
end
water("water", "af_water.png", true, 8)
water("river_water", "af_river_water.png", false, 2)

core.register_alias("mapgen_stone", "afcraft:stone")
core.register_alias("mapgen_water_source", "afcraft:water_source")
core.register_alias("mapgen_river_water_source", "afcraft:river_water_source")
