local function item(name, desc) core.register_craftitem("afcraft:" .. name, {description = desc, inventory_image = "af_" .. name .. ".png"}) end
item("stick", "Stick"); item("coal", "Coal"); item("raw_iron", "Raw Iron"); item("crystal", "Crystal")

-- bare hand: everything except hard stone and ores
core.register_item(":", {type = "none", wield_image = "af_hand.png", wield_scale = {x = 1, y = 1, z = 2},
	tool_capabilities = {full_punch_interval = 1, max_drop_level = 0, damage_groups = {fleshy = 1}, groupcaps = {
		soil = {times = {[1] = 1.5, [2] = 0.8, [3] = 0.6}, uses = 0},
		wood = {times = {[1] = 3.5, [2] = 2.5, [3] = 1.2}, uses = 0},
		leaves = {times = {[1] = 0.6, [2] = 0.4, [3] = 0.2}, uses = 0},
		cracky = {times = {[3] = 0.6}, uses = 0},
		stone = {times = {[2] = 6.0}, uses = 0},
	}}})

local function tool(name, desc, group, t, uses, dmg)
	core.register_tool("afcraft:" .. name, {description = desc, inventory_image = "af_" .. name .. ".png",
		tool_capabilities = {full_punch_interval = 1, max_drop_level = 1, damage_groups = {fleshy = dmg},
			groupcaps = {[group] = {times = t, uses = uses}}}})
end
tool("wood_pickaxe", "Wooden Pickaxe", "stone", {[2] = 1.8}, 20, 2)
tool("stone_pickaxe", "Stone Pickaxe", "stone", {[1] = 2.2, [2] = 1.1}, 40, 3)
tool("wood_axe", "Wooden Axe", "wood", {[1] = 2.2, [2] = 1.4, [3] = 0.8}, 20, 2)
tool("wood_shovel", "Wooden Shovel", "soil", {[1] = 0.9, [2] = 0.45, [3] = 0.3}, 20, 2)

local fast = {times = {[1] = 0.15, [2] = 0.15, [3] = 0.15}, uses = 0, maxlevel = 3}
core.register_item("afcraft:creative_hand", {type = "none", wield_image = "af_hand.png",
	wield_scale = {x = 1, y = 1, z = 2}, groups = {not_in_creative_inventory = 1},
	tool_capabilities = {full_punch_interval = 0.5, damage_groups = {fleshy = 2},
		groupcaps = {soil = fast, wood = fast, leaves = fast, cracky = fast, stone = fast}}})

for _, n in ipairs({"iron_ingot", "charcoal"}) do
	core.register_craftitem("afcraft:" .. n, {description = n == "charcoal" and "Charcoal" or "Iron Ingot",
		af_cat = "item", inventory_image = "af_" .. n .. ".png"})
end
for _, m in ipairs({
	{id = "iron", name = "Iron", item = "afcraft:iron_ingot", uses = 90, speed = 1.0, dmg = 5},
	{id = "crystal", name = "Crystal", item = "afcraft:crystal", uses = 200, speed = 0.6, dmg = 7}}) do
	local s = m.speed
	tool(m.id .. "_pickaxe", m.name .. " Pickaxe", "stone", {[1] = 1.4 * s, [2] = 0.7 * s}, m.uses, 4)
	tool(m.id .. "_axe", m.name .. " Axe", "wood", {[1] = 1.3 * s, [2] = 0.9 * s, [3] = 0.5 * s}, m.uses, 4)
	tool(m.id .. "_shovel", m.name .. " Shovel", "soil", {[1] = 0.6 * s, [2] = 0.3 * s, [3] = 0.2 * s}, m.uses, 3)
	local i, k = m.item, "afcraft:stick"
	core.register_craft({output = "afcraft:" .. m.id .. "_pickaxe", recipe = {{i, i, i}, {"", k, ""}, {"", k, ""}}})
	core.register_craft({output = "afcraft:" .. m.id .. "_axe", recipe = {{i, i}, {i, k}, {"", k}}})
	core.register_craft({output = "afcraft:" .. m.id .. "_shovel", recipe = {{i}, {k}, {k}}})
end
for _, m in ipairs({{"wood", "Wooden", "group:planks", 4, 30}, {"stone", "Stone", "afcraft:cobblestone", 5, 60},
		{"iron", "Iron", "afcraft:iron_ingot", 7, 150}, {"crystal", "Crystal", "afcraft:crystal", 10, 300}}) do
	core.register_tool("afcraft:" .. m[1] .. "_sword", {description = m[2] .. " Sword", af_cat = "item",
		inventory_image = "af_" .. m[1] .. "_sword.png", tool_capabilities = {full_punch_interval = 0.8,
			damage_groups = {fleshy = m[4]}, punch_attack_uses = m[5]}})
	core.register_craft({output = "afcraft:" .. m[1] .. "_sword", recipe = {{m[3]}, {m[3]}, {"afcraft:stick"}}})
end
local I = "afcraft:iron_ingot"
core.register_craft({output = "afcraft:iron_block", recipe = {{I, I, I}, {I, I, I}, {I, I, I}}})
core.register_craft({output = "afcraft:iron_ingot 9", recipe = {{"afcraft:iron_block"}}})
local Y = "afcraft:crystal"
core.register_craft({output = "afcraft:crystal_block", recipe = {{Y, Y}, {Y, Y}}})
core.register_craft({output = "afcraft:crystal 4", recipe = {{"afcraft:crystal_block"}}})
core.register_craft({output = "afcraft:sandstone", recipe = {{"afcraft:sand", "afcraft:sand"}, {"afcraft:sand", "afcraft:sand"}}})
core.register_craft({type = "shapeless", output = "afcraft:mossy_cobblestone", recipe = {"afcraft:cobblestone", "afcraft:moss"}})
