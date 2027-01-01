-- More to eat and drink, and carrots to grow.
local S = afcraft.sounds

for stage = 1, 4 do
	core.register_node("afcraft:carrot_" .. stage, {description = "Carrots (stage " .. stage .. ")",
		drawtype = "plantlike", tiles = {"af_carrot_" .. stage .. ".png"}, paramtype = "light", sunlight_propagates = true,
		walkable = false, buildable_to = true, sounds = S.leaves,
		groups = {leaves = 3, attached_node = 1, not_in_creative_inventory = 1},
		selection_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, -0.5 + stage / 5, 0.5}},
		drop = stage == 4 and "afcraft:carrot 3" or "afcraft:carrot",
		on_construct = stage < 4 and function(pos) core.get_node_timer(pos):start(math.random(60, 150)) end or nil,
		on_timer = stage < 4 and function(pos)
			local below = core.get_node({x = pos.x, y = pos.y - 1, z = pos.z}).name
			if below ~= "afcraft:farmland" or (core.get_node_light(pos) or 0) < 8 then return true end
			core.set_node(pos, {name = "afcraft:carrot_" .. (stage + 1)})
		end or nil})
end

-- eat or drink; returns the stack to keep. Nothing is used up when you are full.
local function consume(stack, user, food, water)
	local name = user and user:get_player_name()
	if not name then return stack end
	local f, w = afcraft.hunger.get(name), afcraft.thirst.get(name)
	local hungry = food > 0 and f and f < afcraft.hunger.full
	local thirsty = water > 0 and w and w < afcraft.thirst.full
	core.sound_play("af_eat", {to_player = name, gain = 0.8, pitch = water > food and 0.7 or 1}, true)
	if core.is_creative_enabled(name) or not (hungry or thirsty) then return stack end
	if food > 0 then afcraft.hunger.add(user, food) end
	if water > 0 then afcraft.thirst.add(user, water) end
	stack:take_item()
	return stack
end

local function item(id, label, food, water, more)
	local def = {description = label, af_cat = "item", inventory_image = "af_" .. id .. ".png",
		on_use = function(stack, user) return consume(stack, user, food, water) end}
	for k, v in pairs(more or {}) do def[k] = v end
	core.register_craftitem("afcraft:" .. id, def)
end

item("carrot", "Carrot\nPlace it on farmland to grow more.", 3, 1, {on_place = function(stack, placer, pointed)
	if pointed.type == "node" and pointed.above.y == pointed.under.y + 1 and core.get_node(pointed.under).name == "afcraft:farmland"
			and core.get_node(pointed.above).name == "air" and not core.is_protected(pointed.above, placer:get_player_name()) then
		core.set_node(pointed.above, {name = "afcraft:carrot_1"})
		if not core.is_creative_enabled(placer:get_player_name()) then stack:take_item() end
	end
	return stack
end})
item("burger", "Burger", 12, 0)
item("pizza", "Pizza", 14, 0)
item("sandwich", "Sandwich", 9, 0)
item("cake", "Cake", 8, 0)
item("carrot_soup", "Carrot Soup", 9, 5)
item("fruit_juice", "Fruit Juice", 3, 9)
item("carrot_juice", "Carrot Juice", 3, 8)
item("milkshake", "Milkshake", 5, 7)
item("soda", "Soda", 1, 8)
item("tea", "Tea", 1, 7)
item("cocoa", "Hot Cocoa", 3, 7)

local B, C, M, A, W, E = "afcraft:bread", "afcraft:carrot", "afcraft:cooked_meat", "afcraft:apple", "afcraft:wheat", "afcraft:egg"
local F = "afcraft:flask_empty"
local function craft(out, ...) core.register_craft({type = "shapeless", output = "afcraft:" .. out, recipe = {...}}) end
craft("burger", B, M); craft("pizza", B, M, C); craft("sandwich", B, C); craft("cake", W, E, A)
craft("carrot_soup", C, C, F); craft("fruit_juice", A, A, F); craft("carrot_juice", C, C, C, F)
