-- slabs, stairs, fences and panes
local function place_oriented(itemstack, placer, pointed)
	if pointed.type ~= "node" then return itemstack end
	local under = core.get_node(pointed.under)
	local def = core.registered_nodes[under.name]
	if def and def.on_rightclick and not (placer and placer:get_player_control().sneak) then
		return def.on_rightclick(pointed.under, under, placer, itemstack, pointed) or itemstack
	end
	local dir = placer and placer:get_look_dir() or {x = 0, y = 0, z = 1}
	local p2 = core.dir_to_facedir(dir)
	if pointed.above.y < pointed.under.y then p2 = ({[0] = 20, [1] = 23, [2] = 22, [3] = 21})[p2] end
	return core.item_place_node(itemstack, placer, pointed, p2)
end

local materials = {"cobblestone", "stone", "stone_brick", "brick", "sandstone", "mossy_cobblestone",
	"oak_planks", "birch_planks", "pine_planks"}
for _, s in ipairs(afcraft.stones) do materials[#materials + 1] = "polished_" .. s[1] end

local function box(...) return {type = "fixed", fixed = {...}} end
for _, m in ipairs(materials) do
	local full = core.registered_nodes["afcraft:" .. m]
	local groups = table.copy(full.groups); groups.planks = nil
	local function shape(kind, label, nodebox, count, recipe)
		local name = "afcraft:" .. kind .. "_" .. m
		core.register_node(name, {description = full.description .. " " .. label, af_cat = "shape", tiles = full.tiles,
			drawtype = "nodebox", paramtype = "light", paramtype2 = "facedir", node_box = nodebox,
			groups = groups, sounds = full.sounds, on_place = place_oriented, use_texture_alpha = "opaque"})
		core.register_craft({output = name .. " " .. count, recipe = recipe})
	end
	local f = "afcraft:" .. m
	shape("slab", "Slab", box({-0.5, -0.5, -0.5, 0.5, 0, 0.5}), 6, {{f, f, f}})
	shape("stair", "Stairs", box({-0.5, -0.5, -0.5, 0.5, 0, 0.5}, {-0.5, 0, 0, 0.5, 0.5, 0.5}), 8, {{f, "", ""}, {f, f, ""}, {f, f, f}})
end

local function connected(name, desc, tiles, sounds, groups, post, arm, extra)
	local a, t = arm.w, arm.y
	local def = {description = desc, af_cat = "shape", tiles = tiles, drawtype = "nodebox", paramtype = "light",
		groups = groups, sounds = sounds, connects_to = {"group:" .. extra, "group:stone", "group:wood", "group:cracky"},
		node_box = {type = "connected", fixed = {-post, -0.5, -post, post, 0.5, post}}}
	local nb = def.node_box
	nb.connect_front, nb.connect_back, nb.connect_left, nb.connect_right = {}, {}, {}, {}
	for _, y in ipairs(t) do
		table.insert(nb.connect_front, {-a, y[1], -0.5, a, y[2], -post})
		table.insert(nb.connect_back, {-a, y[1], post, a, y[2], 0.5})
		table.insert(nb.connect_left, {-0.5, y[1], -a, -post, y[2], a})
		table.insert(nb.connect_right, {post, y[1], -a, 0.5, y[2], a})
	end
	def.use_texture_alpha = "clip"
	core.register_node(name, def)
end

for _, w in ipairs(afcraft.woods) do
	local id, planks = w[1], "afcraft:" .. w[1] .. "_planks"
	connected("afcraft:fence_" .. id, w[2] .. " Fence", {"af_" .. (id == "oak" and "oak_planks" or id .. "_planks") .. ".png"},
		afcraft.sounds.wood, {wood = 2, fence = 1}, 0.125, {w = 0.0625, y = {{-0.1, 0.05}, {0.25, 0.4}}}, "fence")
	core.register_craft({output = "afcraft:fence_" .. id .. " 3", recipe = {{planks, "afcraft:stick", planks}, {planks, "afcraft:stick", planks}}})
end
connected("afcraft:glass_pane", "Glass Pane", {"af_glass.png"}, afcraft.sounds.glass, {cracky = 3, pane = 1}, 0.0625,
	{w = 0.0625, y = {{-0.5, 0.5}}}, "pane")
core.register_craft({output = "afcraft:glass_pane 16", recipe = {{"afcraft:glass", "afcraft:glass", "afcraft:glass"}, {"afcraft:glass", "afcraft:glass", "afcraft:glass"}}})
