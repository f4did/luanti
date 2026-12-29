local S, node, F = afcraft.sounds, afcraft.node, core.formspec_escape
local P = "group:planks"

node("torch", "Torch", "build", {drawtype = "torchlike", tiles = {"af_torch.png", "af_torch.png", "af_torch.png"},
	inventory_image = "af_torch.png", wield_image = "af_torch.png", paramtype = "light", paramtype2 = "wallmounted",
	sunlight_propagates = true, walkable = false, light_source = 13, use_texture_alpha = "clip",
	selection_box = {type = "wallmounted", wall_top = {-0.1, -0.1, -0.1, 0.1, 0.5, 0.1},
		wall_bottom = {-0.1, -0.5, -0.1, 0.1, 0.1, 0.1}, wall_side = {-0.5, -0.3, -0.1, -0.2, 0.3, 0.1}},
	groups = {leaves = 3, attached_node = 1}, sounds = S.wood})
core.register_craft({output = "afcraft:torch 4", recipe = {{"afcraft:coal"}, {"afcraft:stick"}}})
core.register_craft({output = "afcraft:torch 4", recipe = {{"afcraft:charcoal"}, {"afcraft:stick"}}})

node("ladder", "Ladder", "build", {drawtype = "signlike", inventory_image = "af_ladder.png", paramtype = "light",
	paramtype2 = "wallmounted", sunlight_propagates = true, walkable = false, climbable = true, use_texture_alpha = "clip",
	selection_box = {type = "wallmounted"}, groups = {wood = 3}, sounds = S.wood})
core.register_craft({output = "afcraft:ladder 3", recipe = {{"afcraft:stick", "", "afcraft:stick"},
	{"afcraft:stick", "afcraft:stick", "afcraft:stick"}, {"afcraft:stick", "", "afcraft:stick"}}})

node("bookshelf", "Bookshelf", "build", {tiles = {"af_oak_planks.png", "af_oak_planks.png", "af_bookshelf.png"},
	groups = {wood = 2}, sounds = S.wood})
core.register_craft({output = "afcraft:bookshelf", recipe = {{P, P, P}, {"afcraft:stick", "afcraft:stick", "afcraft:stick"}, {P, P, P}}})
node("table", "Table", "build", {tiles = {"af_oak_planks.png"}, drawtype = "nodebox", paramtype = "light",
	node_box = {type = "fixed", fixed = {{-0.5, 0.3, -0.5, 0.5, 0.45, 0.5}, {-0.4, -0.5, -0.4, -0.28, 0.3, -0.28},
		{0.28, -0.5, -0.4, 0.4, 0.3, -0.28}, {-0.4, -0.5, 0.28, -0.28, 0.3, 0.4}, {0.28, -0.5, 0.28, 0.4, 0.3, 0.4}}},
	groups = {wood = 2}, sounds = S.wood})
core.register_craft({output = "afcraft:table", recipe = {{P, P, P}, {"afcraft:stick", "", "afcraft:stick"}}})

-- doors: two nodes, right-click to open or close
local panel = {closed = {-0.5, -0.5, 0.3125, 0.5, 0.5, 0.5}, open = {-0.5, -0.5, -0.5, -0.3125, 0.5, 0.5}}
local function other(pos, half) return {x = pos.x, y = pos.y + (half == "bottom" and 1 or -1), z = pos.z} end
for _, w in ipairs(afcraft.woods) do
	local id = w[1]
	local item = "afcraft:door_" .. id
	for _, state in ipairs({"closed", "open"}) do
		for _, half in ipairs({"bottom", "top"}) do
			core.register_node(item .. "_" .. half .. "_" .. state, {tiles = {"af_door_" .. id .. "_" .. half .. ".png"},
				drawtype = "nodebox", paramtype = "light", paramtype2 = "facedir", use_texture_alpha = "clip",
				node_box = {type = "fixed", fixed = panel[state]}, sounds = S.wood, drop = item,
				groups = {wood = 2, not_in_creative_inventory = 1},
				on_rightclick = function(pos, n)
					local next_state = state == "closed" and "open" or "closed"
					local o = core.get_node(other(pos, half))
					core.swap_node(pos, {name = item .. "_" .. half .. "_" .. next_state, param2 = n.param2})
					local oh = half == "bottom" and "top" or "bottom"
					if o.name == item .. "_" .. oh .. "_" .. state then
						core.swap_node(other(pos, half), {name = item .. "_" .. oh .. "_" .. next_state, param2 = o.param2})
					end
					core.sound_play("af_wood", {pos = pos, gain = 0.8}, true)
				end,
				after_dig_node = function(pos)
					local o = other(pos, half)
					local oh = half == "bottom" and "top" or "bottom"
					if core.get_node(o).name:find(item .. "_" .. oh, 1, true) == 1 then core.remove_node(o) end
				end})
		end
	end
	core.register_craftitem(item, {description = w[2] .. " Door", af_cat = "build", inventory_image = "af_door_" .. id .. "_item.png",
		on_place = function(stack, placer, pointed)
			if pointed.type ~= "node" then return stack end
			local pos, top = pointed.above, {x = pointed.above.x, y = pointed.above.y + 1, z = pointed.above.z}
			local name = placer:get_player_name()
			for _, p in ipairs({pos, top}) do
				local d = core.registered_nodes[core.get_node(p).name]
				if not (d and d.buildable_to) then return stack end
				if core.is_protected(p, name) then core.record_protection_violation(p, name); return stack end
			end
			local p2 = core.dir_to_facedir(placer:get_look_dir())
			core.set_node(pos, {name = item .. "_bottom_closed", param2 = p2})
			core.set_node(top, {name = item .. "_top_closed", param2 = p2})
			if not core.is_creative_enabled(name) then stack:take_item() end
			return stack
		end})
	local p = "afcraft:" .. id .. "_planks"
	core.register_craft({output = item, recipe = {{p, p}, {p, p}, {p, p}}})
end

-- chest
node("chest", "Chest", "build", {tiles = {"af_chest_top.png", "af_chest_top.png", "af_chest_side.png",
		"af_chest_side.png", "af_chest_side.png", "af_chest_front.png"},
	paramtype2 = "facedir", groups = {wood = 2}, sounds = S.wood,
	on_construct = function(pos)
		local meta = core.get_meta(pos)
		meta:get_inventory():set_size("main", 32)
		meta:set_string("infotext", "Chest")
		meta:set_string("formspec", "formspec_version[4]size[10.75,11]label[0.5,0.5;Chest]" ..
			"list[context;main;0.5,0.9;8,4;]list[current_player;main;0.5,6;8,4;]listring[context;main]listring[current_player;main]")
	end,
	can_dig = function(pos) return core.get_meta(pos):get_inventory():is_empty("main") end})
core.register_craft({output = "afcraft:chest", recipe = {{P, P, P}, {P, "", P}, {P, P, P}}})

-- sign
node("sign", "Sign", "build", {drawtype = "signlike", inventory_image = "af_sign.png", paramtype = "light",
	paramtype2 = "wallmounted", sunlight_propagates = true, walkable = false, use_texture_alpha = "clip",
	selection_box = {type = "wallmounted"}, groups = {wood = 3, attached_node = 1}, sounds = S.wood,
	on_construct = function(pos)
		core.get_meta(pos):set_string("formspec", "formspec_version[4]size[8,3]field[0.5,0.7;7,0.8;text;Sign text;${text}]button_exit[2.5,1.8;3,0.8;ok;Save]")
	end,
	on_receive_fields = function(pos, _, fields, sender)
		local name = sender:get_player_name()
		if not fields.text or core.is_protected(pos, name) then return end
		local text = fields.text:sub(1, 200)
		local meta = core.get_meta(pos)
		meta:set_string("text", text); meta:set_string("infotext", text)
	end})
core.register_craft({output = "afcraft:sign 3", recipe = {{P, P, P}, {P, P, P}, {"", "afcraft:stick", ""}}})

-- bed: sets your respawn point and skips the night
node("bed", "Bed", "build", {tiles = {"af_bed_top.png", "af_oak_planks.png", "af_bed_side.png"},
	drawtype = "nodebox", paramtype = "light", paramtype2 = "facedir", node_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, 0.06, 0.5}},
	groups = {wood = 3}, sounds = S.wood,
	on_rightclick = function(pos, _, player)
		local name = player:get_player_name()
		player:get_meta():set_string("afcraft:spawn", core.pos_to_string(pos))
		local t = core.get_timeofday()
		if (t > 0.78 or t < 0.22) and #core.get_connected_players() == 1 then
			core.set_timeofday(0.23)
			core.chat_send_player(name, "Good morning. Respawn point saved.")
		else
			core.chat_send_player(name, "Respawn point saved.")
		end
	end})
core.register_craft({output = "afcraft:bed", recipe = {{"group:fabric", "group:fabric", "group:fabric"}, {P, P, P}}})
core.register_on_respawnplayer(function(player)
	local p = core.string_to_pos(player:get_meta():get_string("afcraft:spawn"))
	if p and core.get_node_or_nil(p) == nil then core.load_area(p) end
	if p and core.get_node(p).name == "afcraft:bed" then
		player:set_pos({x = p.x, y = p.y + 0.6, z = p.z})
		return true
	end
end)
