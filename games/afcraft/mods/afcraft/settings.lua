-- One place for the things you can change: time, seasons, weather, driving and people.
local S = {}
afcraft.world = S
local storage = core.get_mod_storage()
local F = core.formspec_escape

local SEASONS = {
	{"spring", "Spring", sky = "#86c6f5", horizon = "#cfe9f8", saturation = 1.25, sun = 1.2, clouds = 0.32, drop = "af_petal.png", amount = 60, fall = 1.4, size = 1.4},
	{"summer", "Summer", sky = "#5aa9ff", horizon = "#bfe0ff", saturation = 1.18, sun = 1.55, clouds = 0.22},
	{"monsoon", "Monsoon", sky = "#8395aa", horizon = "#a9b6c4", saturation = 0.98, sun = 0.8, clouds = 0.75, drop = "af_rain.png", amount = 500, fall = 14, size = 3},
	{"autumn", "Autumn", sky = "#92b4e2", horizon = "#f0d8b8", saturation = 1.08, sun = 1.25, clouds = 0.38, drop = "af_falling_leaf.png", amount = 55, fall = 1.8, size = 1.8},
	{"winter", "Winter", sky = "#b4c8de", horizon = "#e4ecf4", saturation = 0.8, sun = 1.0, clouds = 0.55, drop = "af_snowflake.png", amount = 220, fall = 1.6, size = 1.1}}
local by_id = {}
for _, s in ipairs(SEASONS) do by_id[s[1]] = s end
local SEASON_DAYS = 4

local function chosen() local v = storage:get_string("season"); return v ~= "" and v or "auto" end
function S.season()
	local v = chosen()
	if by_id[v] then return v end
	return SEASONS[math.floor(core.get_day_count() / SEASON_DAYS) % #SEASONS + 1][1]
end
function S.weather_on() return storage:get_string("weather") ~= "off" end
local SPEEDS = {{"144", "Day lasts 10 minutes"}, {"72", "Day lasts 20 minutes"}, {"36", "Day lasts 40 minutes"}, {"0", "Time stands still"}}
if storage:get_string("time_speed") ~= "" then core.settings:set("time_speed", storage:get_string("time_speed")) end
for _, key in ipairs({"afcraft_busy", "afcraft_animals"}) do
	if storage:get_string(key) ~= "" then core.settings:set(key, storage:get_string(key)) end
end

---------------------------------------------------------------- sky and weather
local sky = {} -- player name -> {season, spawner}
local function stop_weather(name, s)
	if s.spawner then core.delete_particlespawner(s.spawner, name); s.spawner = nil end
end
function S.apply(player)
	local name = player:get_player_name()
	local s = sky[name] or {}
	sky[name] = s
	local id = S.season()
	local look = by_id[id]
	if s.season ~= id then
		stop_weather(name, s)
		s.season = id
		player:set_sky({type = "regular", clouds = true, sky_color = {day_sky = look.sky, day_horizon = look.horizon,
			dawn_sky = "#b9b6ee", dawn_horizon = "#ffd0b4", night_sky = "#101a42", night_horizon = "#26345f", indoors = "#646464"}})
		player:set_sun({scale = look.sun})
		player:set_clouds({density = look.clouds, color = id == "monsoon" and "#b9c2d0ee" or "#fff6fbe8", thickness = 18, height = 130})
		player:set_lighting({saturation = look.saturation})
		if s.told then core.chat_send_player(name, "[World] " .. look[2] .. " has arrived.") end
		s.told = true
	end
	-- it only rains or snows where you can see the sky
	local head = vector.round(vector.offset(player:get_pos(), 0, 1.5, 0))
	local open = S.weather_on() and look.drop and core.get_node_light(head, 0.5) == 15
	if open and not s.spawner then
		s.spawner = core.add_particlespawner({amount = look.amount, time = 0, playername = name, attached = player,
			minpos = {x = -16, y = 9, z = -16}, maxpos = {x = 16, y = 14, z = 16},
			minvel = {x = -0.6, y = -look.fall * 1.2, z = -0.6}, maxvel = {x = 0.6, y = -look.fall, z = 0.6},
			minexptime = 14 / look.fall, maxexptime = 16 / look.fall, minsize = look.size * 0.8, maxsize = look.size * 1.2,
			texture = look.drop, collisiondetection = true, collision_removal = true})
	elseif not open then
		stop_weather(name, s)
	end
end
local timer = 0
core.register_globalstep(function(dt)
	timer = timer + dt
	if timer < 2 then return end
	timer = 0
	for _, p in ipairs(core.get_connected_players()) do S.apply(p) end
end)
core.register_on_joinplayer(function(player) core.after(1, function() if player:is_valid() then S.apply(player) end end) end)
core.register_on_leaveplayer(function(player) sky[player:get_player_name()] = nil end)

---------------------------------------------------------------- the screen
local tab = {}
local function boss(name)
	return core.is_singleplayer() or name == core.settings:get("name") or core.check_player_privs(name, {server = true})
end
-- positions below are written for an 12 x 12 page and stretched to the menu size
local function X(x) return 0.5 + (x - 0.5) * 1.309 end
local function Y(y) return y * 1.1 end
local function choice(fs, x, y, w, id, label, on)
	if on then fs[#fs + 1] = ("style[%s;bgimg=af_gold.png;bgimg_hovered=af_gold_hover.png;textcolor=#3a2004]"):format(id) end
	fs[#fs + 1] = ("button[%f,%f;%f,0.8;%s;%s]"):format(X(x), Y(y), w * 1.309, id, F(label))
end
local function heading(fs, y, text)
	fs[#fs + 1] = ("style_type[label;textcolor=#ffc348;font=bold]label[0.5,%f;%s]style_type[label;textcolor=#ffffff;font=normal]"):format(Y(y), F(text))
end

local function show(name, which)
	local player = core.get_player_by_name(name)
	if not player then return end
	tab[name] = which or tab[name] or "world"
	local t = tab[name]
	local fs = {"formspec_version[6]size[" .. afcraft.MENU .. "]style_type[label;font=bold;font_size=+6]label[0.5,0.65;Settings]style_type[label;font=normal;font_size=+0]"}
	for i, e in ipairs({{"world", "World"}, {"drive", "Driving"}, {"people", "People"}, {"graphics", "Graphics"}}) do
		choice(fs, 0.5 + (i - 1) * 2.8, 1.15, 2.7, "tab_" .. e[1], e[2], t == e[1])
	end
	if t == "world" then
		heading(fs, 2.45, "Time of day")
		for i, e in ipairs({{"morning", "Morning"}, {"noon", "Noon"}, {"evening", "Evening"}, {"night", "Night"}}) do
			choice(fs, 0.5 + (i - 1) * 2.8, 2.75, 2.7, "time_" .. e[1], e[2])
		end
		heading(fs, 4.0, "Length of a day")
		local speed = core.settings:get("time_speed") or "72"
		for i, e in ipairs(SPEEDS) do
			choice(fs, 0.5 + ((i - 1) % 2) * 5.55, 4.3 + math.floor((i - 1) / 2) * 0.85, 5.45, "speed_" .. e[1], e[2], tonumber(speed) == tonumber(e[1]))
		end
		heading(fs, 6.35, "Season (now: " .. by_id[S.season()][2] .. ")")
		choice(fs, 0.5, 6.65, 3.6, "season_auto", "Changes by itself", chosen() == "auto")
		for i, e in ipairs(SEASONS) do
			choice(fs, 0.5 + (i % 3) * 3.7, 6.65 + math.floor(i / 3) * 0.85, 3.6, "season_" .. e[1], e[2], chosen() == e[1])
		end
		heading(fs, 8.75, "Rain, snow, petals and leaves")
		choice(fs, 0.5, 9.05, 3.6, "weather_on", "On", S.weather_on())
		choice(fs, 4.2, 9.05, 3.6, "weather_off", "Off", not S.weather_on())
		local W = afcraft.sky
		for i, e in ipairs({{"storms", "Thunderstorms", W.storms_on()}, {"events", "Night sky shows", W.events_on()}, {"cover", "Winter snow", W.cover_on()}}) do
			choice(fs, 0.5 + (i - 1) * 3.7, 10.2, 3.6, "flip_" .. e[1], e[2] .. (e[3] and ": on" or ": off"), e[3])
		end
		if not boss(name) then fs[#fs + 1] = "label[0.5,12.75;Only the host can change the world.]" end
	elseif t == "graphics" then
		local W = afcraft.sky
		heading(fs, 2.45, "Look")
		for i, m in ipairs(W.MODES) do
			choice(fs, 0.5 + ((i - 1) % 2) * 5.55, 2.75 + math.floor((i - 1) / 2) * 0.85, 5.45, "mode_" .. m[1], m[2], W.mode() == m[1])
		end
		heading(fs, 4.9, "Or choose your own")
		for i, o in ipairs(W.OPTIONS) do
			local on = core.settings:get_bool(o[1])
			choice(fs, 0.5 + ((i - 1) % 2) * 5.55, 5.2 + math.floor((i - 1) / 2) * 0.85, 5.45, "gfx_" .. i, o[2] .. (on and ": on" or ": off"), on)
		end
		heading(fs, 8.15, "How far you can see (blocks)")
		for i, d in ipairs(W.DISTANCES) do
			choice(fs, 0.5 + (i - 1) * 2.8, 8.45, 2.7, "far_" .. d, tostring(d), tonumber(core.settings:get("viewing_range")) == d)
		end
		fs[#fs + 1] = "label[0.5,11;Phone or a warm laptop: use Performance or Classic.]label[0.5,11.55;Leave the world and enter again if a look does not change.]"
	elseif t == "drive" then
		local o = afcraft.drive.options(player)
		choice(fs, 0.5, 2.2, 5.45, "mode_easy", "Easy: goes where you look", o.mode == "easy")
		choice(fs, 6.05, 2.2, 5.45, "mode_wheel", "Wheel: steer left and right", o.mode == "wheel")
		heading(fs, 3.2, "Touch buttons while driving (joystick bottom left)")
		for i, l in ipairs(afcraft.drive.LAYOUTS) do
			choice(fs, 0.5 + ((i - 1) % 2) * 5.55, 3.5 + math.floor((i - 1) / 2) * 0.85, 5.45, "layout_" .. l[1], l[2], o.layout == l[1])
		end
		if o.layout == "custom" then
			local names, keys = {}, {}
			for i, s in ipairs(afcraft.drive.SPOTS) do names[i], keys[s[1]] = F(s[2]), i end
			for i, e in ipairs({{"gas", "Accelerator"}, {"brake", "Brake"}, {"exit", "Get out"}}) do
				fs[#fs + 1] = ("label[%f,6.95;%s]dropdown[%f,7.15;4.7,0.7;spot_%s;%s;%d;true]"):format(
					X(0.5 + (i - 1) * 3.7), e[2], X(0.5 + (i - 1) * 3.7), e[1], table.concat(names, ","), keys[o[e[1]]] or 1)
			end
		end
		local function row(y, title, key, list)
			heading(fs, y, title)
			for i, e in ipairs(list) do choice(fs, 0.5 + (i - 1) * 3.7, y + 0.3, 3.6, key .. "_" .. e[1], e[2], o[key] == e[1]) end
		end
		row(7.5, "Dashboard size", "size", {{"small", "Small"}, {"medium", "Medium"}, {"large", "Large"}})
		row(8.65, "Steering", "sens", {{"low", "Gentle"}, {"medium", "Normal"}, {"high", "Quick"}})
		row(9.8, "Wheel side (keyboard play)", "side", {{"left", "Left"}, {"right", "Right"}})
		row(10.95, "Dashboard", "dash", {{"on", "Show"}, {"off", "Hide"}})
	else
		local busy = core.settings:get_bool("afcraft_busy") ~= false
		local animals = core.settings:get_bool("afcraft_animals") ~= false
		heading(fs, 2.45, "People at work")
		choice(fs, 0.5, 2.75, 3.6, "busy_on", "Busy", busy); choice(fs, 4.2, 2.75, 3.6, "busy_off", "Calm", not busy)
		heading(fs, 4.0, "Wild animals")
		choice(fs, 0.5, 4.3, 3.6, "animals_on", "On", animals); choice(fs, 4.2, 4.3, 3.6, "animals_off", "Off", not animals)
		heading(fs, 5.55, "Fill the place around you with visitors")
		choice(fs, 0.5, 5.85, 3.6, "fill_6", "Add 6"); choice(fs, 4.2, 5.85, 3.6, "fill_14", "Add 14")
		fs[#fs + 1] = "label[0.5,7.85;Hold Sneak and hit someone to send them away.]"
		heading(fs, 7.85, "Friends who visit your world can")
		for i, e in ipairs(afcraft.guests.MODES) do
			choice(fs, 0.5, 8.15 + (i - 1) * 0.85, 11, "visit_" .. e[1], e[2], afcraft.guests.mode() == e[1])
		end
	end
	core.show_formspec(name, "afcraft:settings", table.concat(fs))
end
S.show = show

local TIMES = {morning = 0.26, noon = 0.5, evening = 0.75, night = 0.95}
core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:settings" then return end
	local name = player:get_player_name()
	if fields.quit then return true end
	local function keep(key, value) storage:set_string(key, value) core.settings:set(key, value) end
	local changed, drive = false, false
	for field in pairs(fields) do
		local what, value = field:match("^(%a+)_(.+)$")
		if what == "tab" then tab[name], changed = value, true
		elseif what == "time" and boss(name) and TIMES[value] then core.set_timeofday(TIMES[value])
		elseif what == "speed" and boss(name) and tonumber(value) then keep("time_speed", value) changed = true
		elseif what == "season" and boss(name) and (value == "auto" or by_id[value]) then storage:set_string("season", value) changed = true
		elseif what == "weather" and boss(name) then storage:set_string("weather", value) changed = true
		elseif what == "visit" and boss(name) then afcraft.guests.set_mode(value) changed = true
		elseif what == "busy" and boss(name) then keep("afcraft_busy", value == "on" and "true" or "false") changed = true
		elseif what == "animals" and boss(name) then keep("afcraft_animals", value == "on" and "true" or "false") changed = true
		elseif what == "fill" and boss(name) and tonumber(value) then
			local n = afcraft.life.populate(player, math.min(20, tonumber(value)))
			core.chat_send_player(name, "[World] " .. n .. " visitors arrived.")
		elseif what == "mode" and (value == "easy" or value == "wheel") then
			afcraft.drive.set(player, "mode", value) changed, drive = true, true
		elseif what == "mode" and boss(name) then changed = afcraft.sky.set_mode(value)
		elseif what == "gfx" and boss(name) and afcraft.sky.OPTIONS[tonumber(value) or 0] then
			afcraft.sky.toggle(afcraft.sky.OPTIONS[tonumber(value)][1]) changed = true
		elseif what == "far" and boss(name) and tonumber(value) then afcraft.sky.distance(tonumber(value)) changed = true
		elseif what == "flip" and boss(name) then
			local on = ({storms = afcraft.sky.storms_on, events = afcraft.sky.events_on, cover = afcraft.sky.cover_on})[value]
			if on then afcraft.sky.set(value, on() and "off" or "on") changed = true end
		elseif what == "layout" or what == "size" or what == "sens" or what == "side" or what == "dash" then
			afcraft.drive.set(player, what, value) changed, drive = true, true
		end
	end
	-- dropdowns send their value along with every button press
	local o = afcraft.drive.options(player)
	for _, key in ipairs({"gas", "brake", "exit"}) do
		local s = afcraft.drive.SPOTS[tonumber(fields["spot_" .. key] or "") or 0]
		if s and s[1] ~= o[key] then afcraft.drive.set(player, key, s[1]) drive = true end
	end
	for _, p in ipairs(core.get_connected_players()) do S.apply(p) end
	if drive then afcraft.drive.refresh(player) end
	if changed then show(name) end
	return true
end)
core.register_chatcommand("settings", {description = "World, driving and people settings",
	func = function(name) show(name) return true end})
