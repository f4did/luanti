-- A map of the land around you. Tap it to make it big. Save places and find them again.
local F = core.formspec_escape
local colors = dofile(core.get_modpath("afcraft") .. "/map_colors.lua")
local SIZE = 96
local state, markers = {}, {}

local cache = {}
local function colour_of(name)
	local c = cache[name]
	if c ~= nil then return c end
	local def = core.registered_nodes[name]
	local tile = def and def.tiles and def.tiles[1]
	if type(tile) == "table" then tile = tile.name end
	c = tile and colors[tile:match("^[^%^]+")] or false
	cache[name] = c
	return c
end

-- one pixel for every `scale` blocks, north at the top
local function draw(center, scale)
	local half = SIZE / 2 * scale
	local y_top, y_low = center.y + 48, center.y - 40
	core.load_area(vector.new(center.x - half, y_low, center.z - half), vector.new(center.x + half, y_top, center.z + half))
	local px, heights = {}, {}
	for row = 0, SIZE - 1 do
		for col = 0, SIZE - 1 do
			local x, z = center.x - half + col * scale, center.z + half - 1 - row * scale
			local r, g, b, h = 18, 22, 32, nil
			for y = y_top, y_low, -1 do
				local name = core.get_node({x = x, y = y, z = z}).name
				if name == "ignore" then
					if y < center.y then break end
				elseif name ~= "air" then
					local c = colour_of(name)
					if c then r, g, b, h = c[1], c[2], c[3], y break end
				end
			end
			-- light slopes from the north so hills are visible
			local above = heights[col]
			if h and above and h ~= above then
				local k = h > above and 1.18 or 0.82
				r, g, b = math.min(255, r * k), math.min(255, g * k), math.min(255, b * k)
			end
			heights[col] = h
			px[row * SIZE + col + 1] = {r = math.floor(r), g = math.floor(g), b = math.floor(b), a = 255}
		end
	end
	-- you: a red dot with a white edge
	for dz = -2, 2 do for dx = -2, 2 do
		local edge = math.max(math.abs(dx), math.abs(dz)) == 2
		px[(SIZE / 2 + dz) * SIZE + SIZE / 2 + dx + 1] = edge and {r = 255, g = 255, b = 255, a = 255} or {r = 220, g = 40, b = 40, a = 255}
	end end
	return "[png:" .. core.encode_base64(core.encode_png(SIZE, SIZE, px, 6))
end

local function places(player)
	return core.deserialize(player:get_meta():get_string("afcraft:places"), true) or {}
end
local function store(player, list) player:get_meta():set_string("afcraft:places", core.serialize(list)) end

local function show(player, redraw)
	local name = player:get_player_name()
	local s = state[name] or {scale = 2, big = false, chosen = 1}
	state[name] = s
	local pos = vector.round(player:get_pos())
	if redraw or not s.image then s.image = draw(pos, s.scale) end
	local img = F(s.image)
	local here = F(("You are at %d, %d, %d.  %d blocks across. North is up."):format(pos.x, pos.y, pos.z, SIZE * s.scale))
	if s.big then
		core.show_formspec(name, "afcraft:map", "formspec_version[4]size[14,15]" ..
			"image_button[1,0.4;12,12;" .. img .. ";shrink;]label[1,12.9;" .. here .. "]" ..
			"button[1,13.4;2.8,1;in_;Zoom in]button[4.1,13.4;2.8,1;out;Zoom out]button[7.2,13.4;2.8,1;shrink2;Small]" ..
			"button_exit[10.2,13.4;2.8,1;close;Close]")
		return
	end
	local list, labels = places(player), {}
	for i, p in ipairs(list) do labels[i] = F(("%s (%d blocks)"):format(p.name, math.floor(vector.distance(pos, p.pos)))) end
	s.chosen = math.max(1, math.min(s.chosen, #list))
	core.show_formspec(name, "afcraft:map", "formspec_version[4]size[13,10.4]" ..
		"image_button[0.4,0.4;7,7;" .. img .. ";expand;]label[0.4,7.8;Tap the map to make it big.]label[0.4,8.3;" .. here .. "]" ..
		"button[0.4,8.9;2.2,0.9;in_;Zoom in]button[2.8,8.9;2.2,0.9;out;Zoom out]button[5.2,8.9;2.2,0.9;refresh;Refresh]" ..
		"label[7.8,0.7;Saved places]textlist[7.8,1;4.8,4.4;list;" .. table.concat(labels, ",") .. ";" .. s.chosen .. "]" ..
		"field[7.8,6;3.2,0.8;title;;]field_close_on_enter[title;false]button[11.1,6;1.5,0.8;save;Save here]" ..
		"button_exit[7.8,7.1;2.3,0.9;point;Point to it]button[10.3,7.1;2.3,0.9;forget;Forget]" ..
		(core.is_creative_enabled(name) and "button_exit[7.8,8.2;4.8,0.9;go;Travel there]" or "") ..
		"button_exit[7.8,9.3;4.8,0.8;unmark;Hide pointer]")
end

local function unmark(player)
	local name = player:get_player_name()
	if markers[name] then player:hud_remove(markers[name]); markers[name] = nil end
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:map" then return end
	local name = player:get_player_name()
	local s = state[name]
	if not s then return true end
	local list = places(player)
	if fields.list then
		local ev = core.explode_textlist_event(fields.list)
		if ev.index and list[ev.index] then s.chosen = ev.index end
	end
	local target = list[s.chosen]
	if fields.expand then s.big = true; show(player)
	elseif fields.shrink or fields.shrink2 then s.big = false; show(player)
	elseif fields.in_ then s.scale = math.max(1, s.scale / 2); show(player, true)
	elseif fields.out then s.scale = math.min(4, s.scale * 2); show(player, true)
	elseif fields.refresh then show(player, true)
	elseif fields.save or fields.key_enter_field == "title" then
		local title = (fields.title or ""):gsub("[^%w %-_]", ""):sub(1, 20)
		if #list < 20 then
			list[#list + 1] = {name = title ~= "" and title or ("Place " .. (#list + 1)), pos = vector.round(player:get_pos())}
			store(player, list); s.chosen = #list
		end
		show(player)
	elseif fields.forget and target then table.remove(list, s.chosen); store(player, list); show(player)
	elseif fields.point and target then
		unmark(player)
		markers[name] = player:hud_add({type = "waypoint", name = target.name, text = " m", number = 0xFFD150, world_pos = target.pos})
	elseif fields.go and target and core.is_creative_enabled(name) then player:set_pos(target.pos)
	elseif fields.unmark then unmark(player)
	end
	return true
end)

local function open(player) if player then show(player, true) end end
core.register_tool("afcraft:map", {description = "Map\nUse to look around from above.", af_cat = "item", inventory_image = "af_map.png",
	on_use = function(stack, user) open(user) return stack end,
	on_place = function(stack, user) open(user) return stack end,
	on_secondary_use = function(stack, user) open(user) return stack end})
core.register_craft({output = "afcraft:map", recipe = {{"afcraft:stick", "afcraft:stick"}, {"afcraft:coal", "afcraft:stick"}}})
core.register_chatcommand("map", {description = "Open the map", func = function(name) open(core.get_player_by_name(name)) return true end})

-- the engine's small round map as well (the minimap key shows it)
core.register_on_joinplayer(function(player)
	player:hud_set_flags({minimap = true})
	player:set_minimap_modes({{type = "off"}, {type = "surface", size = 128}, {type = "surface", size = 256}}, 1)
end)
core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	state[name], markers[name] = nil, nil
end)

afcraft.map = {open = open, draw = draw} -- used by tests
