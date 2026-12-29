local S = afcraft.sounds

local function node(name, desc, cat, def)
	def.description, def.af_cat = desc, cat
	def.tiles = def.tiles or {"af_" .. name .. ".png"}
	core.register_node("afcraft:" .. name, def)
end
afcraft.node = node

-- stones: natural + polished
afcraft.stones = {}
for _, s in ipairs({{"granite", "Granite"}, {"marble", "Marble"}, {"basalt", "Basalt"},
		{"slate", "Slate"}, {"limestone", "Limestone"}}) do
	node(s[1], s[2], "build", {groups = {stone = 2}, sounds = S.stone})
	node("polished_" .. s[1], "Polished " .. s[2], "build", {groups = {stone = 2}, sounds = S.stone})
	core.register_craft({output = "afcraft:polished_" .. s[1] .. " 4",
		recipe = {{"afcraft:" .. s[1], "afcraft:" .. s[1]}, {"afcraft:" .. s[1], "afcraft:" .. s[1]}}})
	table.insert(afcraft.stones, s)
end
node("sandstone", "Sandstone", "build", {groups = {stone = 2}, sounds = S.stone})
node("mossy_cobblestone", "Mossy Cobblestone", "build", {groups = {stone = 2}, sounds = S.stone})
node("terracotta", "Terracotta", "build", {groups = {stone = 2}, sounds = S.stone})
node("nightstone", "Nightstone", "build", {groups = {stone = 1}, sounds = S.stone})
node("iron_block", "Iron Block", "build", {groups = {stone = 1}, sounds = S.stone})
node("crystal_block", "Crystal Block", "build", {paramtype = "light", light_source = 7, groups = {stone = 1}, sounds = S.glass})
node("ice", "Ice", "nature", {paramtype = "light", groups = {cracky = 3, slippery = 3}, sounds = S.glass})
node("clay", "Clay", "nature", {groups = {soil = 2}, sounds = S.soil})
node("moss", "Moss Block", "nature", {groups = {soil = 3}, sounds = S.leaves})

-- wood families (oak already exists)
afcraft.woods = {{"oak", "Oak"}, {"birch", "Birch"}, {"pine", "Pine"}}
for _, w in ipairs({{"birch", "Birch"}, {"pine", "Pine"}}) do
	local id, name = w[1], w[2]
	node(id .. "_log", name .. " Log", "nature", {tiles = {"af_" .. id .. "_log_top.png", "af_" .. id .. "_log_top.png", "af_" .. id .. "_log_side.png"},
		paramtype2 = "facedir", on_place = core.rotate_node, groups = {wood = 2, log = 1}, sounds = S.wood})
	node(id .. "_planks", name .. " Planks", "build", {groups = {wood = 2, planks = 1}, sounds = S.wood})
	node(id .. "_leaves", name .. " Leaves", "nature", {drawtype = "allfaces_optional", paramtype = "light",
		groups = {leaves = 3}, sounds = S.leaves,
		drop = {max_items = 1, items = {{items = {"afcraft:" .. id .. "_sapling"}, rarity = 18}, {items = {"afcraft:" .. id .. "_leaves"}}}}})
	core.register_craft({output = "afcraft:" .. id .. "_planks 4", recipe = {{"afcraft:" .. id .. "_log"}}})
end
core.override_item("afcraft:oak_log", {groups = {wood = 2, log = 1}})
core.override_item("afcraft:oak_planks", {groups = {wood = 2, planks = 1}})
core.override_item("afcraft:oak_leaves", {drop = {max_items = 1, items = {
	{items = {"afcraft:apple"}, rarity = 14}, {items = {"afcraft:oak_sapling"}, rarity = 18}, {items = {"afcraft:oak_leaves"}}}}})

-- trees shared by saplings and map generation: only "always place" entries
function afcraft.tree(wood, height)
	local size = {x = 5, y = height + 2, z = 5}
	local data, pine = {}, wood == "pine"
	for z = 0, 4 do for y = 0, size.y - 1 do for x = 0, 4 do
		local dx, dz, top = math.abs(x - 2), math.abs(z - 2), y - height
		local n, leaf = {name = "air", prob = 0}, false
		if x == 2 and z == 2 and y < height then
			n = {name = "afcraft:" .. wood .. "_log", prob = 255, force_place = true}
		elseif pine then
			if y >= 2 and top < 0 then leaf = dx + dz <= ((top % 2 == 0) and 3 or 1) end
			if top == 0 then leaf = dx + dz <= 1 end
			if top == 1 then leaf = dx + dz == 0 end
		else
			leaf = ((top == -2 or top == -1) and not (dx == 2 and dz == 2))
				or (top == 0 and dx <= 1 and dz <= 1) or (top == 1 and dx + dz <= 1)
		end
		if leaf then n = {name = "afcraft:" .. wood .. "_leaves", prob = 255} end
		data[z * size.y * 5 + y * 5 + x + 1] = n
	end end end
	return {size = size, data = data}
end

for _, w in ipairs(afcraft.woods) do
	local id = w[1]
	node(id .. "_sapling", w[2] .. " Sapling", "nature", {drawtype = "plantlike", paramtype = "light",
		sunlight_propagates = true, walkable = false, inventory_image = "af_" .. id .. "_sapling.png",
		groups = {leaves = 3, attached_node = 1}, sounds = S.leaves,
		selection_box = {type = "fixed", fixed = {-0.3, -0.5, -0.3, 0.3, 0.3, 0.3}},
		on_construct = function(pos) core.get_node_timer(pos):start(math.random(180, 420)) end,
		on_timer = function(pos)
			local soil = core.get_node({x = pos.x, y = pos.y - 1, z = pos.z}).name
			if core.get_item_group(soil, "soil") == 0 or (core.get_node_light(pos) or 0) < 8 then return true end
			core.remove_node(pos)
			core.place_schematic(pos, afcraft.tree(id, id == "pine" and 7 or 5), "0", nil, false, "place_center_x, place_center_z")
		end})
end

-- 12 colours x fabric, concrete, stained glass
afcraft.colours = {
	{"white", "White", "#ecebe6"}, {"grey", "Grey", "#8b8e93"}, {"black", "Black", "#27282d"}, {"red", "Red", "#b83a35"},
	{"orange", "Orange", "#de7a28"}, {"yellow", "Yellow", "#e8c334"}, {"green", "Green", "#4f9138"}, {"cyan", "Cyan", "#2a9aa3"},
	{"blue", "Blue", "#3457b0"}, {"purple", "Purple", "#7b45a8"}, {"pink", "Pink", "#dc7ca0"}, {"brown", "Brown", "#7d5232"}}
for _, c in ipairs(afcraft.colours) do
	local id, name = c[1], c[2]
	node("fabric_" .. id, name .. " Fabric", "colour", {groups = {leaves = 2, fabric = 1}, sounds = S.leaves})
	node("concrete_" .. id, name .. " Concrete", "colour", {groups = {stone = 2}, sounds = S.stone})
	node("glass_" .. id, name .. " Stained Glass", "colour", {drawtype = "glasslike", paramtype = "light",
		use_texture_alpha = "blend", sunlight_propagates = true, groups = {cracky = 3}, sounds = S.glass})
	core.register_craftitem("afcraft:dye_" .. id, {description = name .. " Dye", af_cat = "item", inventory_image = "af_dye_" .. id .. ".png"})
	core.register_craft({type = "shapeless", output = "afcraft:fabric_" .. id, recipe = {"group:fabric", "afcraft:dye_" .. id}})
	core.register_craft({type = "shapeless", output = "afcraft:concrete_" .. id .. " 8",
		recipe = {"afcraft:sand", "afcraft:sand", "afcraft:sand", "afcraft:sand", "afcraft:gravel", "afcraft:gravel", "afcraft:gravel", "afcraft:gravel", "afcraft:dye_" .. id}})
	core.register_craft({output = "afcraft:glass_" .. id .. " 8", recipe = {
		{"afcraft:glass", "afcraft:glass", "afcraft:glass"}, {"afcraft:glass", "afcraft:dye_" .. id, "afcraft:glass"}, {"afcraft:glass", "afcraft:glass", "afcraft:glass"}}})
end
local function dye(from, col, n) core.register_craft({type = "shapeless", output = "afcraft:dye_" .. col .. " " .. (n or 2), recipe = from}) end
dye({"afcraft:red_flower"}, "red"); dye({"afcraft:yellow_flower"}, "yellow"); dye({"afcraft:coal"}, "black")
dye({"afcraft:clay"}, "brown"); dye({"afcraft:cactus"}, "green"); dye({"afcraft:snow"}, "white"); dye({"afcraft:crystal"}, "cyan", 4)
dye({"afcraft:dye_white", "afcraft:dye_black"}, "grey"); dye({"afcraft:dye_red", "afcraft:dye_yellow"}, "orange")
dye({"afcraft:dye_cyan", "afcraft:dye_black"}, "blue"); dye({"afcraft:dye_blue", "afcraft:dye_red"}, "purple")
dye({"afcraft:dye_red", "afcraft:dye_white"}, "pink")
