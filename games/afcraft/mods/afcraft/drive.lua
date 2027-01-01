-- Behind the wheel: a dashboard with steering wheel, pedals and speed, and your own
-- touch button layout while you drive.
local D = {}
afcraft.drive = D
local storage = core.get_mod_storage()

local function host(name) return core.is_singleplayer() or name == core.settings:get("name") end
local function info(name) return core.get_player_window_information and core.get_player_window_information(name) end
function D.is_touch(name) local i = info(name); return i and i.touch_controls or false end

-- where a button can go: anchor on the screen, then offset in button widths
D.SPOTS = {
	{"br", "Bottom right", 1, 1, -1.0, -1.1}, {"br2", "Bottom, second from right", 1, 1, -2.6, -1.1},
	{"br3", "Bottom, third from right", 1, 1, -4.2, -1.1}, {"bm", "Bottom middle-right", 0.5, 1, 1.6, -1.1},
	{"ur", "Above bottom right", 1, 1, -1.0, -2.7}, {"ur2", "Above, second from right", 1, 1, -2.6, -2.7},
	{"mr", "Right middle", 1, 0.5, -0.9, 0}, {"tr", "Top right", 1, 0.5, -0.9, -1.6}}
local spot = {}
for _, s in ipairs(D.SPOTS) do spot[s[1]] = s end
D.LAYOUTS = {
	{"right", "Pedals right, accelerator outside", {gas = "br", brake = "br2", exit = "mr"}},
	{"swap", "Pedals right, brake outside", {gas = "br2", brake = "br", exit = "mr"}},
	{"stack", "Pedals stacked", {gas = "ur", brake = "br", exit = "tr"}},
	{"wide", "Pedals far apart", {gas = "br", brake = "br3", exit = "tr"}},
	{"custom", "My own places", nil}}

function D.options(player)
	local m = player:get_meta()
	local function get(key, default) local v = m:get_string("afcraft:drive_" .. key); return v ~= "" and v or default end
	return {layout = get("layout", "right"), gas = get("gas", "br"), brake = get("brake", "br2"), exit = get("exit", "mr"),
		size = get("size", "medium"), side = get("side", "left"), dash = get("dash", "on"), sens = get("sens", "medium"), mode = get("mode", "easy")}
end
function D.set(player, key, value) player:get_meta():set_string("afcraft:drive_" .. key, value) end
function D.places(player)
	local o = D.options(player)
	for _, l in ipairs(D.LAYOUTS) do if l[1] == o.layout and l[3] then return l[3] end end
	return {gas = o.gas, brake = o.brake, exit = o.exit}
end

-- what the driver is asking for
function D.read(player, flying)
	local c = player:get_player_control()
	local touch = D.is_touch(player:get_player_name())
	return {gas = c.up or (touch and not flying and c.jump), reverse = c.down, brake = c.aux1,
		hand = not touch and not flying and c.jump, left = c.left, right = c.right}
end
function D.sensitivity(player) return ({low = 0.7, medium = 1, high = 1.35})[D.options(player).sens] or 1 end

---------------------------------------------------------------- the touch buttons
-- the engine reloads this setting at once, so it changes the buttons under your thumbs
function D.layout_json(places)
	local saved = core.settings:get("touch_layout")
	local data = saved and saved ~= "" and core.parse_json(saved, nil, false)
	local function meta(px, py, ox, oy) return {position_x = px, position_y = py, offset_x = ox, offset_y = oy} end
	local layout = data and data.layout or {jump = meta(1, 1, -1, -0.5), sneak = meta(1, 1, -2.5, -0.5), overflow = meta(1, 1, -0.75, -5),
		dig = meta(1, 1, -1, -3), place = meta(1, 1, -2.5, -3)}
	for button, key in pairs({jump = places.gas, aux1 = places.brake, sneak = places.exit}) do
		local s = spot[key] or spot.br
		layout[button] = meta(s[3], s[4], s[5], s[6])
	end
	layout.zoom = nil
	return core.write_json({version = 1, layout = layout})
end
local swapped
local function restore()
	local saved = storage:get_string("touch_before")
	if saved == "" then return end
	storage:set_string("touch_before", "")
	core.settings:set("touch_layout", saved == "none" and "" or saved)
	swapped = nil
end
local function swap(player)
	if swapped or not host(player:get_player_name()) then return end
	local before = core.settings:get("touch_layout") or ""
	local json = D.layout_json(D.places(player))
	storage:set_string("touch_before", before == "" and "none" or before)
	core.settings:set("touch_layout", json)
	swapped = player:get_player_name()
end
restore() -- in case the game closed while someone was driving
core.register_on_shutdown(restore)

---------------------------------------------------------------- the dashboard
local huds = {} -- player name -> {ids, shown values}

local function clear(player)
	local name = player:get_player_name()
	local h = huds[name]
	if not h then return end
	for _, id in pairs(h.ids) do player:hud_remove(id) end
	huds[name] = nil
	if swapped == name then restore() end
end

local function build(player, vehicle)
	local name = player:get_player_name()
	local o, i = D.options(player), info(name)
	local touch = i and i.touch_controls and i.size
	if touch and not vehicle.air then swap(player) end
	local h = {ids = {}, v = {}}
	huds[name] = h
	if o.dash == "off" then return h end
	local grow = ({small = 0.75, medium = 1, large = 1.3})[o.size] or 1
	local function image(key, text, position, offset, scale, z)
		h.ids[key] = player:hud_add({type = "image", position = position, offset = offset, scale = scale, text = text, z_index = z})
	end
	if touch then
		-- drawn exactly under the joystick and the two pedal buttons
		local w, hgt = i.size.x, i.size.y
		local b = math.min(hgt / 4.5, 65 * (i.real_hud_scaling or 1))
		local function at(key, text, x, y, size, z)
			image(key, text, {x = x / w, y = y / hgt}, {x = 0, y = 0}, {x = -100 * size / w, y = -100 * size / hgt}, z)
		end
		at("wheel", "af_wheel_4.png", 2 * b, hgt - 2 * b, 2.5 * b * grow, 40)
		local places = host(name) and D.places(player)
		if places and not vehicle.air then
			for key, part in pairs({gas = places.gas, brake = places.brake}) do
				local s = spot[part] or spot.br
				at(key, "af_pedal_" .. key .. ".png", s[3] * w + s[5] * b, s[4] * hgt + s[6] * b, 1.45 * b * grow, 41)
			end
		end
	else
		local left = o.side ~= "right"
		local wheel_x, pedal_x = left and 0 or 1, left and 1 or 0
		local dir = left and 1 or -1
		image("wheel", "af_wheel_4.png", {x = wheel_x, y = 1}, {x = dir * 100 * grow, y = -130 * grow}, {x = 1.25 * grow, y = 1.25 * grow}, 40)
		image("brake", "af_pedal_brake.png", {x = pedal_x, y = 1}, {x = -dir * 170 * grow, y = -90 * grow}, {x = 0.8 * grow, y = 0.8 * grow}, 40)
		image("gas", "af_pedal_gas.png", {x = pedal_x, y = 1}, {x = -dir * 75 * grow, y = -115 * grow}, {x = 0.9 * grow, y = 0.9 * grow}, 40)
	end
	image("plate", "af_dash.png", {x = 0.5, y = 0}, {x = 0, y = 48}, {x = 1.2, y = 1.2}, 40)
	h.ids.speed = player:hud_add({type = "text", position = {x = 0.5, y = 0}, offset = {x = 0, y = 38}, text = "0 km/h",
		number = 0xFFFFFF, style = 1, size = {x = 2, y = 2}, z_index = 42})
	h.ids.gear = player:hud_add({type = "text", position = {x = 0.5, y = 0}, offset = {x = 0, y = 66}, text = "N",
		number = 0xFFC348, style = 1, z_index = 42})
	return h
end

local function change(player, h, key, field, value)
	if h.ids[key] and h.v[key .. field] ~= value then
		h.v[key .. field] = value
		player:hud_change(h.ids[key], field, value)
	end
end

function D.update(player)
	local vehicle = afcraft.vehicles.riding(player:get_player_name())
	if not vehicle then clear(player) return end
	local name = player:get_player_name()
	local v = vehicle.kind == "helicopter" and {air = true} or {}
	local h = huds[name] or build(player, v)
	local ask = D.read(player, v.air)
	local speed = vehicle.speed or (vehicle.engine and vehicle.engine:get_luaentity() and vehicle.engine:get_luaentity().speed) or 0
	change(player, h, "speed", "text", ("%d km/h"):format(math.floor(math.abs(speed) * 3.6 + 0.5)))
	change(player, h, "gear", "text", speed > 0.3 and "D" or (speed < -0.3 and "R" or "N"))
	change(player, h, "gas", "text", ask.gas and "af_pedal_gas_on.png" or "af_pedal_gas.png")
	change(player, h, "brake", "text", (ask.brake or ask.hand) and "af_pedal_brake_on.png" or "af_pedal_brake.png")
	change(player, h, "wheel", "text", "af_wheel_" .. math.floor(4.5 + (vehicle.steer or 0) * 4) .. ".png")
end
function D.refresh(player) clear(player) D.update(player) end

local timer = 0
core.register_globalstep(function(dt)
	timer = timer + dt
	if timer < 0.1 then return end
	timer = 0
	for _, player in ipairs(core.get_connected_players()) do D.update(player) end
end)
core.register_on_leaveplayer(function(player)
	if swapped == player:get_player_name() then restore() end
	huds[player:get_player_name()] = nil
end)
