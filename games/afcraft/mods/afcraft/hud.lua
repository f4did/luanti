-- A round corner map drawn by the game, camera views, and nicer light.
local colors = dofile(core.get_modpath("afcraft") .. "/map_colors.lua")
local SIZE, SCALE, R = 32, 4, 15 -- pixels across, blocks per pixel, radius of the map in pixels
local SNAP = 8 -- the map is redrawn only when you cross into another 8 block square
local state = {}

local by_id = {}
local function colour_of(id)
	local c = by_id[id]
	if c ~= nil then return c end
	local def = core.registered_nodes[core.get_name_from_content_id(id)]
	local tile = def and def.drawtype ~= "airlike" and def.tiles and def.tiles[1]
	if type(tile) == "table" then tile = tile.name end
	c = tile and colors[tile:match("^[^%^]+")] or false
	by_id[id] = c
	return c
end

local function pixel(r, g, b, a) return {r = r, g = g, b = b, a = a or 255} end

-- the land around, north at the top, as a picture. It looks at one column per pixel
-- and stops at the first thing it meets, so it costs very little.
local function terrain(center)
	local half = SIZE / 2 * SCALE
	local get = core.get_node_or_nil
	local px, last, p = {}, {}, {x = 0, y = 0, z = 0}
	local top, bottom = center.y + 24, center.y - 48
	local guess = center.y + 4
	for row = 0, SIZE - 1 do
		for col = 0, SIZE - 1 do
			local dx, dy = col - SIZE / 2 + 0.5, row - SIZE / 2 + 0.5
			local d = math.sqrt(dx * dx + dy * dy)
			local out = pixel(0, 0, 0, 0)
			if d <= R + 0.6 then
				p.x, p.z = center.x - half + col * SCALE + 1, center.z + half - 2 - row * SCALE
				local r, g, b, h = 52, 56, 92, nil
				-- start just above the last height found, and higher only if that is inside something
				p.y = math.min(top, guess + 14)
				local n = get(p)
				if n and n.name ~= "air" then p.y = top end
				for y = p.y, bottom, -1 do
					p.y = y
					n = get(p)
					if not n then break end
					if n.name ~= "air" then
						local c = colour_of(core.get_content_id(n.name))
						if c then r, g, b, h = c[1], c[2], c[3], y break end
					end
				end
				if h then guess = h end
				-- brighter, with light falling from the north
				local k = 1.12
				if h and last[col] and h ~= last[col] then k = h > last[col] and 1.3 or 0.94 end
				last[col] = h
				out = pixel(math.min(255, math.floor(r * k)), math.min(255, math.floor(g * k)), math.min(255, math.floor(b * k)))
			end
			px[row * SIZE + col + 1] = out
		end
	end
	return "[png:" .. core.encode_base64(core.encode_png(SIZE, SIZE, px, 6))
end

local function hide(player)
	local s = state[player:get_player_name()]
	if s and s.image then
		for _, id in ipairs({s.image, s.ring, s.arrow, s.text}) do player:hud_remove(id) end
		s.image, s.text, s.key = nil, nil, nil
	end
end

local function update(player)
	local name = player:get_player_name()
	local s = state[name]
	if not s then s = {} state[name] = s end
	if player:get_meta():get_int("afcraft:no_minimap") == 1 then hide(player) return end
	local pos = vector.round(player:get_pos())
	local at = vector.new(math.floor(pos.x / SNAP) * SNAP + SNAP / 2, pos.y, math.floor(pos.z / SNAP) * SNAP + SNAP / 2)
	local now = core.get_us_time()
	-- never more than one redraw in two seconds
	local moved = not s.at or at.x ~= s.at.x or at.z ~= s.at.z or math.abs(at.y - s.at.y) > 8
	if not s.base or ((moved or now - s.made > 10000000) and now - s.made > 2000000) then
		s.base, s.at, s.made = terrain(at), at, now
		if s.image then player:hud_change(s.image, "text", s.base) end
	end
	local turn = math.floor(player:get_look_horizontal() / (math.pi / 8) + 0.5) % 16
	local label = ("%d, %d, %d"):format(pos.x, pos.y, pos.z)
	if not s.image then
		-- well inside the screen, so rounded corners and notches never cut it
		local function image(text, scale, z)
			return player:hud_add({type = "image", position = {x = 1, y = 0}, offset = {x = -104, y = 100},
				scale = {x = scale, y = scale}, text = text, z_index = z})
		end
		s.image = image(s.base, 4.6, 50)
		s.ring = image("af_map_ring.png", 2.3, 51)
		s.arrow = image("af_map_arrow_" .. turn .. ".png", 2.3, 52)
		s.text = player:hud_add({type = "text", position = {x = 1, y = 0}, offset = {x = -104, y = 184},
			text = label, number = 0xFFFFFF, style = 1, z_index = 53})
		s.key, s.label = turn, label
	end
	if s.key ~= turn then s.key = turn; player:hud_change(s.arrow, "text", "af_map_arrow_" .. turn .. ".png") end
	if s.label ~= label then s.label = label; player:hud_change(s.text, "text", label) end
end

local timer = 0
core.register_globalstep(function(dt)
	timer = timer + dt
	if timer < 0.35 then return end
	timer = 0
	for _, player in ipairs(core.get_connected_players()) do update(player) end
end)

local function toggle_minimap(player)
	local meta = player:get_meta()
	meta:set_int("afcraft:no_minimap", 1 - meta:get_int("afcraft:no_minimap"))
	update(player)
end
core.register_chatcommand("minimap", {description = "Show or hide the corner map", func = function(name)
	toggle_minimap(core.get_player_by_name(name)) return true end})

---------------------------------------------------------------- camera views
local ZERO = {x = 0, y = 0, z = 0}
local VIEWS = { -- id, title, camera mode, third person offset
	{"first", "Through your eyes", "first"},
	{"behind", "Behind you", "third"},
	{"front", "Facing you", "third_front"},
	{"far", "Far behind", "third", {x = 0, y = 6, z = -5}},
	{"sky", "From above", "third", {x = 0, y = 15, z = -5}},
	{"free", "Let the camera key decide", "any"}}

local function set_view(player, id)
	for _, v in ipairs(VIEWS) do
		if v[1] == id then
			player:set_camera({mode = v[3]})
			if v[3]:find("third") and afcraft.drive.is_touch(player:get_player_name()) then
				core.chat_send_player(player:get_player_name(), "In this view you aim with the + in the middle. Use \"Through your eyes\" to tap blocks directly.")
			end
			if not player:get_attach() then
				player:set_eye_offset(ZERO, v[4] or ZERO, ZERO)
			end
			return true
		end
	end
	return false
end

local function show_views(name)
	local fs = {"formspec_version[6]size[7,9.6]style_type[label;font=bold;font_size=+6]label[0.6,0.75;Camera views]" ..
		"style_type[label;font=normal;font_size=+0]box[0.6,1.2;1.6,0.07;#ffc348]"}
	for i, v in ipairs(VIEWS) do
		fs[#fs + 1] = ("button_exit[0.6,%f;5.8,0.9;v_%s;%s]"):format(1.6 + (i - 1) * 1.05, v[1], v[2])
	end
	fs[#fs + 1] = "button_exit[0.6,8.3;5.8,0.8;minimap;Show or hide the corner map]"
	core.show_formspec(name, "afcraft:views", table.concat(fs))
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:views" then return end
	for _, v in ipairs(VIEWS) do
		if fields["v_" .. v[1]] then set_view(player, v[1]) return true end
	end
	if fields.minimap then toggle_minimap(player) end
	return true
end)
core.register_chatcommand("view", {params = "[first|behind|front|far|sky|free]", description = "Change the camera view",
	func = function(name, what)
		if set_view(core.get_player_by_name(name), what) then return true end
		show_views(name)
		return true
	end})

---------------------------------------------------------------- light and sky
core.register_on_joinplayer(function(player)
	-- our own corner map replaces the engine's, which showed black holes and sat on the screen edge
	player:hud_set_flags({minimap = false, minimap_radar = false})
	player:set_lighting({saturation = 1.18, shadows = {intensity = 0.3}, bloom = {intensity = 0.03, strength_factor = 0.9, radius = 1},
		volumetric_light = {strength = 0.08}})
end)
core.register_on_leaveplayer(function(player) state[player:get_player_name()] = nil end)

afcraft.hud = {update = update, terrain = terrain, set_view = set_view, show_views = show_views} -- used by tests
