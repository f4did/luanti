local S, node = afcraft.sounds, afcraft.node
node("farmland", "Farmland", "nature", {tiles = {"af_farmland.png", "af_dirt.png"}, groups = {soil = 2}, drop = "afcraft:dirt", sounds = S.soil})

for stage = 1, 4 do
	core.register_node("afcraft:wheat_" .. stage, {description = "Wheat (stage " .. stage .. ")",
		drawtype = "plantlike", tiles = {"af_wheat_" .. stage .. ".png"}, paramtype = "light", sunlight_propagates = true,
		walkable = false, buildable_to = true, sounds = S.leaves,
		groups = {leaves = 3, attached_node = 1, not_in_creative_inventory = 1},
		selection_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, -0.5 + stage / 5, 0.5}},
		drop = stage == 4 and {items = {{items = {"afcraft:wheat"}}, {items = {"afcraft:seeds 2"}}}} or "afcraft:seeds",
		on_construct = stage < 4 and function(pos) core.get_node_timer(pos):start(math.random(60, 150)) end or nil,
		on_timer = stage < 4 and function(pos)
			local below = core.get_node({x = pos.x, y = pos.y - 1, z = pos.z}).name
			if below ~= "afcraft:farmland" or (core.get_node_light(pos) or 0) < 8 then return true end
			core.set_node(pos, {name = "afcraft:wheat_" .. (stage + 1)})
		end or nil})
end

core.register_craftitem("afcraft:seeds", {description = "Wheat Seeds", af_cat = "item", inventory_image = "af_seeds.png",
	on_place = function(stack, placer, pointed)
		if pointed.type ~= "node" or pointed.above.y ~= pointed.under.y + 1 then return stack end
		if core.get_node(pointed.under).name ~= "afcraft:farmland" or core.get_node(pointed.above).name ~= "air" then return stack end
		local name = placer:get_player_name()
		if core.is_protected(pointed.above, name) then return stack end
		core.set_node(pointed.above, {name = "afcraft:wheat_1"})
		if not core.is_creative_enabled(name) then stack:take_item() end
		return stack
	end})
core.override_item("afcraft:tall_grass", {drop = {max_items = 1, items = {{items = {"afcraft:seeds"}, rarity = 4}, {items = {"afcraft:carrot"}, rarity = 10}, {items = {"afcraft:tall_grass"}}}}})

local function hoe(name, desc, uses, mat)
	core.register_tool("afcraft:" .. name, {description = desc, af_cat = "item", inventory_image = "af_" .. name .. ".png",
		on_place = function(stack, placer, pointed)
			if pointed.type ~= "node" or core.is_protected(pointed.under, placer:get_player_name()) then return stack end
			local n = core.get_node(pointed.under).name
			if (n == "afcraft:dirt" or n == "afcraft:grass_block") and core.get_node(pointed.above).name ~= "afcraft:water_source" then
				core.set_node(pointed.under, {name = "afcraft:farmland"})
				core.sound_play("af_soil", {pos = pointed.under, gain = 0.8}, true)
				if not core.is_creative_enabled(placer:get_player_name()) then stack:add_wear_by_uses(uses) end
			end
			return stack
		end})
	core.register_craft({output = "afcraft:" .. name, recipe = {{mat, mat}, {"", "afcraft:stick"}, {"", "afcraft:stick"}}})
end
hoe("wood_hoe", "Wooden Hoe", 40, "group:planks"); hoe("iron_hoe", "Iron Hoe", 200, "afcraft:iron_ingot")
core.register_craft({output = "afcraft:bread", recipe = {{"afcraft:wheat", "afcraft:wheat", "afcraft:wheat"}}})
core.register_craftitem("afcraft:wheat", {description = "Wheat", af_cat = "item", inventory_image = "af_wheat.png"})
