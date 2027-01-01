-- On touch screens AFCRAFT draws the controls itself, so that on foot you see
-- walking controls and in a vehicle only the vehicle's. The engine's own button
-- pictures are empty; these are drawn exactly underneath the real buttons.
local D = afcraft.drive
local T = {}
afcraft.touchui = T

-- where the engine puts buttons that nobody has moved
local DEFAULT = {jump = {1, 1, -1, -0.5}, sneak = {1, 1, -2.5, -0.5}, aux1 = {1, 1, -0.75, -2}, overflow = {1, 1, -0.75, -5}}

local function layout(name)
	local out = {}
	for k, v in pairs(DEFAULT) do out[k] = v end
	-- only the host's saved layout is readable here
	if core.is_singleplayer() or name == core.settings:get("name") then
		local saved = core.settings:get("touch_layout")
		local data = saved and saved ~= "" and core.parse_json(saved, nil, false)
		if data and data.layout then
			out.aux1 = nil
			for k, m in pairs(data.layout) do out[k] = {m.position_x, m.position_y, m.offset_x, m.offset_y} end
		end
	end
	return out
end

-- every picture wanted right now: key -> {texture, x, y, width in pixels, z}
function T.wanted(player, i)
	local name = player:get_player_name()
	local w, h = i.size.x, i.size.y
	local b = math.min(h / 4.5, 65 * (i.real_hud_scaling or 1))
	local at = layout(name)
	local list = {}
	local function button(key, id, texture, size)
		local m = at[id]
		if m then list[key] = {texture, m[1] * w + m[3] * b, m[2] * h + m[4] * b, size * b, 41} end
	end
	local vehicle = afcraft.vehicles.riding(name)
	local kind = vehicle and vehicle.kind
	local air = kind == "helicopter" or kind == "balloon" or kind == "ufo"
	local grow = ({small = 0.75, medium = 1, large = 1.3})[D.options(player).size] or 1
	if vehicle and not air then
		local ask = D.read(player, false)
		list.wheel = {"af_wheel_" .. math.floor(4.5 + (vehicle.steer or 0) * 4) .. ".png", 2 * b, h - 2 * b, 2.5 * b * grow, 40}
		button("gas", "jump", ask.gas and "af_pedal_gas_on.png" or "af_pedal_gas.png", 1.45 * grow)
		button("brake", "aux1", ask.brake and "af_pedal_brake_on.png" or "af_pedal_brake.png", 1.45 * grow)
		button("exit", "sneak", "af_touch_exit.png", 1.1)
		return list
	end
	local c = player:get_player_control()
	list.stick = {"af_touch_stick.png", 2 * b, h - 2 * b, 2.4 * b, 39}
	list.knob = {"af_touch_knob.png", 2 * b + (c.movement_x or 0) * b * 0.8, h - 2 * b - (c.movement_y or 0) * b * 0.8, 0.9 * b, 40}
	button("up", "jump", "af_touch_up.png", 1)
	button("down", "sneak", air and "af_touch_exit.png" or "af_touch_down.png", 1)
	if not air then
		button("run", "aux1", "af_touch_run.png", 1)
		button("menu", "overflow", "af_touch_menu.png", 0.8)
	end
	return list
end

local huds = {}
local HIDDEN = {hotbar = false, wielditem = false, healthbar = false, breathbar = false, crosshair = false}

function T.update(player, i)
	local name = player:get_player_name()
	local h = huds[name]
	if not h then h = {ids = {}}; huds[name] = h end
	local w, hgt = i.size.x, i.size.y
	local list = T.wanted(player, i)
	for key, e in pairs(list) do
		local position = {x = e[2] / w, y = e[3] / hgt}
		local scale = {x = -100 * e[4] / w, y = -100 * e[4] / hgt}
		local old = h.ids[key]
		if not old then
			h.ids[key] = {id = player:hud_add({type = "image", position = position, offset = {x = 0, y = 0}, scale = scale,
				text = e[1], z_index = e[5]}), t = e[1], x = e[2], y = e[3], s = e[4]}
		else
			if old.t ~= e[1] then player:hud_change(old.id, "text", e[1]); old.t = e[1] end
			if math.abs(old.x - e[2]) > 1 or math.abs(old.y - e[3]) > 1 then
				player:hud_change(old.id, "position", position); old.x, old.y = e[2], e[3]
			end
			if math.abs(old.s - e[4]) > 1 then player:hud_change(old.id, "scale", scale); old.s = e[4] end
		end
	end
	for key, old in pairs(h.ids) do
		if not list[key] then player:hud_remove(old.id); h.ids[key] = nil end
	end
	-- at the wheel there is no hand and no hotbar
	local driving = afcraft.vehicles.riding(name) ~= nil
	if driving and not h.before then
		h.before = player:hud_get_flags()
		player:hud_set_flags(HIDDEN)
	elseif not driving and h.before then
		local back = {}
		for k in pairs(HIDDEN) do back[k] = h.before[k] end
		player:hud_set_flags(back)
		h.before = nil
	end
end

local timer = 0
core.register_globalstep(function(dt)
	timer = timer + dt
	if timer < 0.08 then return end
	timer = 0
	for _, player in ipairs(core.get_connected_players()) do
		local name = player:get_player_name()
		local i = core.get_player_window_information and core.get_player_window_information(name)
		if i and i.touch_controls and i.size then T.update(player, i) end
	end
end)
core.register_on_leaveplayer(function(player) huds[player:get_player_name()] = nil end)
