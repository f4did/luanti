local P, C, K = "afcraft:oak_planks", "afcraft:cobblestone", "afcraft:stick"
local function craft(out, recipe) core.register_craft({output = out, recipe = recipe}) end
craft(P .. " 4", {{"afcraft:oak_log"}})
craft(K .. " 4", {{P}, {P}})
craft("afcraft:wood_pickaxe", {{P, P, P}, {"", K, ""}, {"", K, ""}})
craft("afcraft:stone_pickaxe", {{C, C, C}, {"", K, ""}, {"", K, ""}})
craft("afcraft:wood_axe", {{P, P}, {P, K}, {"", K}})
craft("afcraft:wood_shovel", {{P}, {K}, {K}})
craft("afcraft:stone_brick 4", {{"afcraft:stone", "afcraft:stone"}, {"afcraft:stone", "afcraft:stone"}})
craft("afcraft:lamp", {{"afcraft:glass"}, {"afcraft:coal"}})
craft("afcraft:brick", {{"afcraft:dirt", "afcraft:sand"}, {"afcraft:sand", "afcraft:dirt"}})
