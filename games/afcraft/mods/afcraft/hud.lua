-- A round corner map drawn by the game, camera views, and nicer light.
local colors = dofile(core.get_modpath("afcraft") .. "/map_colors.lua")
local SIZE, SCALE, R = 64, 2, 30 -- pixels across, blocks per pixel, radius of the map in pixels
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

-- the land around, north at the top, as a list of pixels
local function terrain(center)
	local half = SIZE / 2 * SCALE
	local lo = vector.new(center.x - half, center.y - 24, center.z - half)
	local hi = vector.new(center.x + half, center.y + 24, center.z + half)
	local vm = core.get_voxel_manip()
	local emin, emax = vm:read_from_map(lo, hi)
	local area, data = VoxelArea(emin, emax), vm:get_data()
	local ignore = core.CONTENT_IGNORE
	local px, last = {}, {}
	for row = 0, SIZE - 1 do
		for col = 0, SIZE - 1 do
			local dx, dy = col - SIZE / 2 + 0.5, row - SIZE / 2 + 0.5
			local d = math.sqrt(dx * dx + dy * dy)
			local p
			if d > R + 1.9 then p = pixel(0, 0, 0, 0)
			elseif d > R + 0.7 then p = pixel(46, 40, 84)
			elseif d > R - 1.3 then p = pixel(255, 255, 255)
			else
				local x, z = center.x - half + col * SCALE, center.z + half - 1 - row * SCALE
				local r, g, b, h = 52, 56, 92, nil
				for y = hi.y, lo.y, -1 do
					local id = data[area:index(x, y, z)]
					local c = id ~= ignore and colour_of(id)
					if c then r, g, b, h = c[1], c[2], c[3], y break end
				end
				-- brighter, with light falling from the north
				local k = 1.12
				if h and last[col] and h ~= last[col] then k = h > last[col] and 1.3 or 0.94 end
				last[col] = h
				p = pixel(math.min(255, math.floor(r * k)), math.min(255, math.floor(g * k)), math.min(255, math.floor(b * k)))
			end
			px[row * SIZE + col + 1] = p
		end
	end
	-- a north mark
	for row = 0, 8 do
		for col = -4, 4 do
			local x, y = SIZE / 2 + col, 1 + row
			local ax = math.abs(col)
			local letter = row >= 2 and row <= 6 and ax <= 2 and (ax == 2 or col == row - 4)
			px[y * SIZE + x + 1] = letter and pixel(255, 255, 255) or
				((col * col + (row - 4) * (row - 4) <= 18) and pixel(46, 40, 84) or px[y * SIZE + x + 1])
		end
	end
	return px
end

-- an arrow in the middle showing which way you look
local function with_arrow(base, yaw)
	local px = {}
	for i = 1, #base do px[i] = base[i] end
	local fx, fz = -math.sin(yaw), math.cos(yaw)
	for row = -6, 6 do
		for col = -6, 6 do
			local x, z = col, -row
			local along, side = x * fx + z * fz, math.abs(x * fz - z * fx)
			local inside = along >= -3.2 and along <= 5 and side <= (5 - along) * 0.55
			local edge = not inside and along >= -4.4 and along <= 6.4 and side <= (6.4 - along) * 0.55 + 0.6
			if inside or edge then
				px[(SIZE / 2 + row) * SIZE + SIZE / 2 + col + 1] = inside and pixel(255, 82, 100) or pixel(255, 255, 255)
			end
		end
	end
	return "[png:" .. core.encode_base64(core.encode_png(SIZE, SIZE, px, 6))
end

local function hide(player)
	local s = state[player:get_player_name()]
	if s and s.image then
		player:hud_remove(s.image); player:hud_remove(s.text)
		s.image, s.text, s.key = nil, nil, nil
	end
end

local function update(player)
	local name = player:get_player_name()
	local s = state[name]
	if not s then s = {} state[name] = s end
	if player:get_meta():get_int("afcraft:no_minimap") == 1 then hide(player) return end
	local pos = vector.round(player:get_pos())
	local now = core.get_us_time()
	if not s.base or vector.distance(pos, s.at) >= 3 or now - s.made > 8000000 then
		s.base, s.at, s.made, s.key = terrain(pos), pos, now, nil
	end
	local turn = math.floor(player:get_look_horizontal() / (math.pi / 8) + 0.5) % 16
	local label = ("%d, %d, %d"):format(pos.x, pos.y, pos.z)
	if not s.image then
		-- well inside the screen, so rounded corners and notches never cut it
		s.image = player:hud_add({type = "image", position = {x = 1, y = 0}, offset = {x = -104, y = 100},
			scale = {x = 2.3, y = 2.3}, text = "blank.png", z_index = 50})
		s.text = player:hud_add({type = "text", position = {x = 1, y = 0}, offset = {x = -104, y = 184},
			text = label, number = 0xFFFFFF, style = 1, z_index = 51})
		s.key = nil
	end
	if s.key ~= turn then
		s.key = turn
		player:hud_change(s.image, "text", with_arrow(s.base, turn * math.pi / 8))
	end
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
	player:set_clouds({density = 0.36, color = "#fff6fbe8", thickness = 18, height = 130})
	player:set_sun({scale = 1.25})
	player:set_moon({scale = 1.25})
end)
core.register_on_leaveplayer(function(player) state[player:get_player_name()] = nil end)

afcraft.hud = {update = update, terrain = terrain, set_view = set_view, show_views = show_views} -- used by tests
