-- Atmosphere: graphics modes, thunderstorms, aurora and shooting stars, winter snow and ice.
local S = afcraft.sounds
local storage = core.get_mod_storage()
local W = {}
afcraft.sky = W

---------------------------------------------------------------- graphics modes
local function host(name) return core.is_singleplayer() or name == core.settings:get("name") end
W.OPTIONS = { -- setting, label
	{"enable_dynamic_shadows", "Shadows"}, {"enable_bloom", "Glow"}, {"enable_volumetric_lighting", "Sun rays"},
	{"enable_waving_water", "Waves"}, {"enable_water_reflections", "Reflections"}, {"enable_waving_leaves", "Wind in leaves"}}
W.MODES = { -- id, title, view distance, options that are on, shadow, bloom, rays
	{"performance", "Performance", 70, {}, 0, 0, 0},
	{"classic", "Classic", 110, {}, 0.2, 0.02, 0},
	{"enhanced", "Enhanced", 140, {enable_dynamic_shadows = true, enable_bloom = true, enable_waving_water = true,
		enable_waving_leaves = true}, 0.33, 0.05, 0.08},
	{"cinematic", "Cinematic", 200, {enable_dynamic_shadows = true, enable_bloom = true, enable_volumetric_lighting = true,
		enable_waving_water = true, enable_water_reflections = true, enable_waving_leaves = true}, 0.45, 0.08, 0.18}}
W.DISTANCES = {70, 110, 160, 240}

local function put(key, on)
	core.settings:set(key, on and "true" or "false")
	if key == "enable_waving_leaves" then core.settings:set("enable_waving_plants", on and "true" or "false") end
end
function W.mode() local v = storage:get_string("graphics"); return v ~= "" and v or "custom" end
function W.light(player)
	for _, m in ipairs(W.MODES) do
		if m[1] == W.mode() then
			player:set_lighting({shadows = {intensity = m[5]}, bloom = {intensity = m[6], strength_factor = 0.9, radius = 1},
				volumetric_light = {strength = m[7]}})
		end
	end
end
function W.set_mode(id)
	for _, m in ipairs(W.MODES) do
		if m[1] == id then
			for _, o in ipairs(W.OPTIONS) do put(o[1], m[4][o[1]]) end
			core.settings:set("viewing_range", tostring(m[3]))
			storage:set_string("graphics", id)
			for _, p in ipairs(core.get_connected_players()) do W.light(p) end
			return true
		end
	end
	return false
end
function W.toggle(key)
	for _, o in ipairs(W.OPTIONS) do
		if o[1] == key then
			put(key, not core.settings:get_bool(key))
			storage:set_string("graphics", "custom")
		end
	end
end
function W.distance(n) core.settings:set("viewing_range", tostring(n)) storage:set_string("graphics", "custom") end
core.register_on_joinplayer(function(player) core.after(0.5, function() if player:is_valid() then W.light(player) end end) end)

---------------------------------------------------------------- thunderstorms
function W.storms_on() return storage:get_string("storms") ~= "off" end
function W.events_on() return storage:get_string("events") ~= "off" end
function W.cover_on() return storage:get_string("cover") ~= "off" end
function W.set(key, value) storage:set_string(key, value) end

local function outside(player)
	return core.get_node_light(vector.round(vector.offset(player:get_pos(), 0, 1.5, 0)), 0.5) == 15
end

function W.lightning(player, life)
	local name = player:get_player_name()
	local p = player:get_pos()
	local angle = math.random() * math.pi * 2
	local far = math.random(45, 80)
	local at = vector.offset(p, math.cos(angle) * far, 24, math.sin(angle) * far)
	core.add_particle({pos = at, expirationtime = life or 0.28, size = 420, texture = "af_bolt.png", glow = 14, playername = name})
	if outside(player) then
		player:override_day_night_ratio(1)
		core.after(0.13, function() if player:is_valid() then player:override_day_night_ratio(nil) end end)
	end
	core.after(0.6 + far / 90, function()
		core.sound_play("af_thunder", {to_player = name, gain = outside(player) and 0.55 or 0.25}, true)
	end)
end

---------------------------------------------------------------- the night sky
local function night() local t = core.get_timeofday(); return t > 0.8 or t < 0.2 end

function W.aurora(player)
	local p = player:get_pos()
	for i = -3, 3 do
		core.add_particle({pos = vector.offset(p, i * 17 + math.random(-4, 4), 40 + math.random(0, 12), 75 + math.random(-6, 6)),
			velocity = {x = math.random(-6, 6) / 10, y = 0, z = 0}, expirationtime = 9, size = 220,
			texture = {name = "af_aurora.png", alpha_tween = {0.1, 1, style = "pulse", reps = 1}, blend = "add"},
			glow = 14, playername = player:get_player_name()})
	end
end

function W.shooting_star(player)
	local p = player:get_pos()
	core.add_particle({pos = vector.offset(p, math.random(-60, 60), math.random(45, 65), math.random(30, 80)),
		velocity = {x = math.random(14, 26), y = -math.random(8, 14), z = 0}, expirationtime = 1.4, size = 70,
		texture = "af_meteor.png", glow = 14, playername = player:get_player_name()})
end

local t_bolt, t_sky, t_star = 12, 0, 0
core.register_globalstep(function(dt)
	local season = afcraft.world and afcraft.world.season()
	if not season then return end
	local players = core.get_connected_players()
	t_bolt = t_bolt - dt
	if t_bolt <= 0 then
		t_bolt = math.random(12, 32)
		if season == "monsoon" and W.storms_on() and afcraft.world.weather_on() then
			for _, p in ipairs(players) do W.lightning(p) end
		end
	end
	if not (W.events_on() and night()) then return end
	t_sky = t_sky - dt
	if t_sky <= 0 then
		t_sky = 8
		-- the northern lights on winter nights
		if season == "winter" then for _, p in ipairs(players) do if outside(p) then W.aurora(p) end end end
	end
	t_star = t_star - dt
	if t_star <= 0 then
		-- every third night is a meteor shower, otherwise a star now and then
		t_star = core.get_day_count() % 3 == 2 and math.random(5, 14) / 10 or math.random(12, 30)
		for _, p in ipairs(players) do if outside(p) then W.shooting_star(p) end end
	end
end)

---------------------------------------------------------------- snow and ice that come and go
core.register_node("afcraft:season_snow", {description = "Snow Cover", tiles = {"af_season_snow.png"}, drawtype = "nodebox",
	paramtype = "light", sunlight_propagates = true, walkable = false, buildable_to = true, floodable = true, drop = "",
	node_box = {type = "fixed", fixed = {-0.5, -0.5, -0.5, 0.5, -0.375, 0.5}},
	groups = {soil = 3, attached_node = 1}, sounds = S.snow})
core.register_node("afcraft:season_ice", {description = "Winter Ice", tiles = {"af_season_ice.png"}, drawtype = "glasslike",
	use_texture_alpha = "blend", paramtype = "light", sunlight_propagates = true, drop = "",
	groups = {stone = 3, slippery = 3, not_in_creative_inventory = 1}, sounds = S.glass})

local function solid(name)
	local d = core.registered_nodes[name]
	return d and d.walkable and (d.drawtype == "normal" or d.drawtype == "allfaces_optional")
end

-- cover or freeze the top of one column near y; returns true if something changed
function W.freeze_column(x, z, y, player_name)
	for dy = 30, -12, -1 do
		local p = {x = x, y = y + dy, z = z}
		local n = core.get_node(p).name
		-- unloaded sky counts as empty
		if n ~= "air" and n ~= "ignore" then
			local above = {x = x, y = p.y + 1, z = z}
			if core.get_node(above).name ~= "air" or (core.get_node_light(above, 0.5) or 0) < 12
					or core.is_protected(above, player_name) then return false end
			if n == "afcraft:water_source" then core.set_node(p, {name = "afcraft:season_ice"}) return true end
			if solid(n) and n ~= "afcraft:season_ice" then core.set_node(above, {name = "afcraft:season_snow"}) return true end
			return false
		end
	end
	return false
end

local function thaw(pos)
	local lo, hi = vector.offset(pos, -32, -16, -32), vector.offset(pos, 32, 20, 32)
	local found = core.find_nodes_in_area(lo, hi, {"afcraft:season_snow", "afcraft:season_ice"})
	for i = 1, math.min(#found, 140) do
		local p = found[i]
		local ice = core.get_node(p).name == "afcraft:season_ice"
		core.set_node(p, {name = ice and "afcraft:water_source" or "air"})
	end
	return #found
end
W.thaw = thaw

local t_cover = 0
core.register_globalstep(function(dt)
	t_cover = t_cover + dt
	if t_cover < 1 or not (afcraft.world and W.cover_on()) then return end
	t_cover = 0
	local winter = afcraft.world.season() == "winter"
	for _, player in ipairs(core.get_connected_players()) do
		local pos = vector.round(player:get_pos())
		if winter then
			for _ = 1, 30 do
				W.freeze_column(pos.x + math.random(-28, 28), pos.z + math.random(-28, 28), pos.y, player:get_player_name())
			end
		else
			-- looking for leftover snow is a big search, so it is done now and then
			W.since = (W.since or 0) + 1
			if W.since % 6 == 0 then thaw(pos) end
		end
	end
end)
