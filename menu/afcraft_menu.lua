-- AFCRAFT start screen and menus
-- SPDX-License-Identifier: LGPL-2.1-or-later
local GAME, VERSION = "afcraft", "0.17"

-- nicer light and moving leaves, set once; after that the Settings screen is in charge
if core.settings:get("afcraft_gfx") ~= "1" then
	core.settings:set("afcraft_gfx", "1")
	local set = {enable_waving_leaves = "true", enable_waving_plants = "true", smooth_lighting = "true"}
	if PLATFORM ~= "Android" then
		set.enable_waving_water, set.enable_bloom, set.enable_dynamic_shadows = "true", "true", "true"
		set.tone_mapping, set.shadow_map_texture_size, set.shadow_map_max_distance = "true", "1024", "80"
		set.enable_volumetric_lighting = "true"
	end
	for k, v in pairs(set) do core.settings:set(k, v) end
end
local ART = core.get_mainmenu_path() .. DIR_DELIM .. "afcraft" .. DIR_DELIM
local E = core.formspec_escape
local transfer = dofile(core.get_mainmenu_path() .. DIR_DELIM .. "afcraft_transfer.lua")
local ANDROID = PLATFORM == "Android"
local function art(n) return E(ART .. n .. ".png") end

local function style(selector, skin)
	local ink = skin == "gold" and "#3a2004" or "#ffffff"
	return ("style[%s;border=false;bgimg=%s;bgimg_hovered=%s;bgimg_pressed=%s;bgimg_middle=15;padding=-11;textcolor=%s]"):format(
		selector, art(skin), art(skin .. "_hover"), art(skin .. "_press"), ink)
end

local function animated(x, y, w, h, name, frames, ms)
	return ("animated_image[%f,%f;%f,%f;%s;%s;%d;%d]"):format(x, y, w, h, name, art(name), frames, ms)
end

local function frame(w, h)
	return { "formspec_version[6]", ("size[%f,%f]"):format(w, h), "bgcolor[#00000000;neither]",
		"style_type[button;border=false;bgimg=" .. art("btn") .. ";bgimg_hovered=" .. art("btn_hover") ..
		";bgimg_pressed=" .. art("btn_press") .. ";bgimg_middle=15;padding=-11]",
		animated(0, 0, w, h, "sparks", 20, 120) }
end

local function panel(fs, x, y, w, h, title)
	-- an image (not a background) so that the sparks stay behind it
	fs[#fs + 1] = ("image[%f,%f;%f,%f;%s;15]"):format(x, y, w, h, art("panel"))
	if title then
		fs[#fs + 1] = ("style_type[label;font=bold;font_size=+5]label[%f,%f;%s]style_type[label;font=normal;font_size=+0]"):format(x + 0.5, y + 0.55, E(title))
		fs[#fs + 1] = ("box[%f,%f;1.2,0.07;#ffc348]"):format(x + 0.5, y + 0.9)
	end
end

-- an icon lying on the left side of a button
local function icon(fs, x, y, name)
	fs[#fs + 1] = ("image[%f,%f;0.55,0.55;%s]"):format(x, y, art("i_" .. name))
end

local TIPS = {
	"Right-click a chair or sofa to sit down.",
	"Sleep in a bed at night to skip to morning.",
	"Press I for blocks, recipes and ready-made buildings.",
	"A lever, a cable and a power lamp make your first circuit.",
	"Open the map and tap it to see it bigger.",
	"Back up a world before you try something wild.",
}

local function last_world()
	local last = core.settings:get("afcraft_last_world")
	for i, w in ipairs(menudata.worldlist:get_list()) do
		if w.name == last then return i, w.name end
	end
end

local function player_name()
	local n = core.settings:get("name")
	return (n and n ~= "") and n or "Player"
end

local function refresh_worlds()
	menudata.worldlist:set_filtercriteria(GAME)
	menudata.worldlist:refresh()
end

local function world_flag(index, key, default)
	local v = menu_worldmt(index, key)
	if v == nil then return default end
	return core.is_yes(v)
end

local screens = {}

function screens.home(data)
	local fs = frame(16, 10.4)
	data.tip = data.tip or math.random(#TIPS)
	fs[#fs + 1] = animated(8.1, 0.55, 7.6, 7.6, "island", 12, 160)
	fs[#fs + 1] = ("image[0.5,0.3;1.85,1.85;%s]"):format(art("emblem"))
	fs[#fs + 1] = animated(2.5, 0.65, 5.4, 1.17, "logo_shine", 30, 70)
	fs[#fs + 1] = "style_type[label;font=bold;font_size=+3]label[0.75,2.45;" .. E("Build.  Explore.  Survive.") ..
		"]style_type[label;font=normal;font_size=+0]"

	local _, name = last_world()
	panel(fs, 0.5, 2.9, 7.4, name and 6.75 or 5.55)
	local y = 3.25
	fs[#fs + 1] = style("play", "gold") .. "style[play;font=bold;font_size=+9]"
	fs[#fs + 1] = ("button[0.9,%f;6.6,1.5;play;PLAY]"):format(y)
	icon(fs, 1.35, y + 0.47, "play")
	y = y + 1.75
	if name then
		local shown = #name > 20 and name:sub(1, 18) .. "..." or name
		fs[#fs + 1] = ("button[0.9,%f;6.6,1;resume;%s]"):format(y, E("Continue: " .. shown))
		icon(fs, 1.2, y + 0.23, "resume")
		y = y + 1.2
	end
	fs[#fs + 1] = ("button[0.9,%f;6.6,1;multi;Join a friend]"):format(y)
	icon(fs, 1.2, y + 0.23, "friends")
	y = y + 1.2
	fs[#fs + 1] = ("button[0.9,%f;3.2,1;settings;Settings]button[4.3,%f;3.2,1;about;About]"):format(y, y)
	icon(fs, 1.1, y + 0.23, "gear")
	icon(fs, 4.5, y + 0.23, "info")
	y = y + 1.2
	fs[#fs + 1] = ("button[0.9,%f;6.6,0.8;quit;Quit]"):format(y)
	icon(fs, 1.2, y + 0.13, "power")

	panel(fs, 8.3, 8.3, 7.2, 1.35)
	fs[#fs + 1] = "style_type[label;font=bold;textcolor=#ffc348]label[8.7,8.7;DID YOU KNOW]style_type[label;font=normal;textcolor=#ffffff]"
	fs[#fs + 1] = "label[8.7,9.22;" .. E(TIPS[data.tip]) .. "]"
	fs[#fs + 1] = "style_type[label;textcolor=#9aa8d8]label[0.6,10.05;AFCRAFT " .. VERSION .. "  -  works fully offline]style_type[label;textcolor=#ffffff]"
	return fs
end

function screens.worlds(data)
	local fs = frame(16, 10.4)
	panel(fs, 0.5, 0.3, 15, 9.8, "Your worlds")
	local count = menudata.worldlist:size()
	data.selected = math.min(math.max(data.selected or 1, 1), math.max(count, 1))
	fs[#fs + 1] = "textlist[1,1.5;7.8,5.3;worlds;" .. menu_render_worldlist() .. ";" .. data.selected .. "]"
	fs[#fs + 1] = "button[1,7;3.8,1;import;Import world]button[1,8.2;3.8,1;new;+ New world]button[5,8.2;3.8,1;back;Back]"
	if count == 0 then
		if data.message then fs[#fs + 1] = "label[1,9.65;" .. E(data.message) .. "]" end
		fs[#fs + 1] = "label[9.4,2;No worlds yet.]label[9.4,2.6;Press \"+ New world\" to begin.]"
		return fs
	end
	fs[#fs + 1] = "button[5,7;3.8,1;safety;Backup / export]"
	if data.message then fs[#fs + 1] = "label[1,9.65;" .. E(data.message) .. "]" end
	local creative = world_flag(data.selected, "creative_mode", false)
	fs[#fs + 1] = "label[9.4,1.75;Game mode]"
	fs[#fs + 1] = style(creative and "mode_creative" or "mode_survival", "gold")
	fs[#fs + 1] = "button[9.4,2.1;2.6,0.9;mode_survival;Survival]button[12.1,2.1;2.6,0.9;mode_creative;Creative]"
	fs[#fs + 1] = "checkbox[9.4,3.55;host;Let friends on my network join;" .. tostring(data.host == true) .. "]"
	if data.host then
		fs[#fs + 1] = "field[9.4,4.3;2.6,0.8;name;Your name;" .. E(player_name()) .. "]"
		fs[#fs + 1] = "pwdfield[12.1,4.3;2.6,0.8;password;Password]"
		fs[#fs + 1] = "field[9.4,5.5;2.6,0.8;port;Port;" .. E(core.settings:get("port") or "30000") .. "]"
		fs[#fs + 1] = "field_close_on_enter[name;false]field_close_on_enter[port;false]"
	end
	fs[#fs + 1] = style("go", "gold") .. "style[go;font=bold;font_size=+6]button[9.4,6.6;5.3,1.3;go;PLAY]"
	fs[#fs + 1] = "button[9.4,8.2;2.6,1;mods;Mods]button[12.1,8.2;2.6,1;delete;Delete]"
	return fs
end

function screens.safety(data)
	local fs = frame(16, 10.4)
	panel(fs, 2, 0.6, 12, 9.4, "Keep your world safe")
	local world = data.world
	fs[#fs + 1] = "label[2.5,1.9;" .. E("World: " .. world.name) .. "]"
	fs[#fs + 1] = style("backup", "gold") .. "button[2.5,2.3;5.3,1;backup;Back up now]"
	fs[#fs + 1] = "button[8.2,2.3;5.3,1;export;Export .afworld file]"
	local list = transfer.backups(world)
	fs[#fs + 1] = "label[2.5,3.8;Backups (newest first)]"
	local rows = {}
	for i, n in ipairs(list) do local label = n:gsub("_auto$", "   (automatic)"):gsub("_(%d%d)%-(%d%d)%-(%d%d)", "   %1:%2:%3")
		rows[i] = E(label) end
	data.backup = math.min(math.max(data.backup or 1, 1), math.max(#list, 1))
	fs[#fs + 1] = "textlist[2.5,4.1;11,2.9;backups;" .. table.concat(rows, ",") .. ";" .. data.backup .. "]"
	if #list > 0 then fs[#fs + 1] = "button[2.5,7.2;5.3,0.9;restore;Restore as a new world]" end
	if data.exported then
		fs[#fs + 1] = "button[8.2,7.2;5.3,0.9;share;" .. (ANDROID and "Share exported file" or "Open exports folder") .. "]"
	end
	if data.message then fs[#fs + 1] = "label[2.5,8.45;" .. E(data.message) .. "]" end
	fs[#fs + 1] = "button[6,8.8;4,0.9;cancel;Back]"
	return fs
end

function screens.import(data)
	local fs = frame(16, 10.4)
	panel(fs, 2, 0.6, 12, 9.4, "Import a world")
	data.files = transfer.import_list()
	local rows = {}
	for i, f in ipairs(data.files) do rows[i] = E(f.name .. "   (" .. f.folder .. ")") end
	data.file = math.min(math.max(data.file or 1, 1), math.max(#rows, 1))
	local help = ANDROID and "Files exported or restored on this phone are listed here." or
		"Put .afworld files in the imports folder, then press Refresh."
	fs[#fs + 1] = "label[2.5,1.9;" .. E(help) .. "]"
	fs[#fs + 1] = "textlist[2.5,2.3;11,4.9;files;" .. table.concat(rows, ",") .. ";" .. data.file .. "]"
	if #rows > 0 then fs[#fs + 1] = style("doimport", "gold") .. "button[2.5,7.4;3.5,1;doimport;Import]" end
	fs[#fs + 1] = "button[6.25,7.4;3.5,1;refresh;Refresh]"
	if not ANDROID then fs[#fs + 1] = "button[10,7.4;3.5,1;folder;Open folder]" end
	if data.message then fs[#fs + 1] = "label[2.5,8.65;" .. E(data.message) .. "]" end
	fs[#fs + 1] = "button[6,8.8;4,0.9;cancel;Back]"
	return fs
end

function screens.new(data)
	local fs = frame(16, 10.4)
	panel(fs, 3, 1, 10, 8.4, "New world")
	fs[#fs + 1] = "field[3.8,2.6;8.4,0.9;wname;World name;" .. E(data.wname or "") .. "]"
	fs[#fs + 1] = "field[3.8,4.1;8.4,0.9;seed;Seed (leave empty for a random world);" .. E(data.seed or "") .. "]"
	fs[#fs + 1] = "field_close_on_enter[wname;false]field_close_on_enter[seed;false]"
	fs[#fs + 1] = "label[3.8,5.5;Game mode]"
	fs[#fs + 1] = style(data.creative and "new_creative" or "new_survival", "gold")
	fs[#fs + 1] = "button[3.8,5.85;4.1,0.9;new_survival;Survival]button[8.1,5.85;4.1,0.9;new_creative;Creative]"
	if data.error then fs[#fs + 1] = "label[3.8,7.15;" .. E(data.error) .. "]" end
	fs[#fs + 1] = style("create", "gold") .. "button[3.8,7.6;4.1,1.1;create;Create]button[8.1,7.6;4.1,1.1;cancel;Cancel]"
	return fs
end

function screens.join(data)
	local fs = frame(16, 10.4)
	panel(fs, 3, 1, 10, 8.4, "Join a friend")
	fs[#fs + 1] = "field[3.8,2.6;5.8,0.9;address;Address (for example 192.168.1.5);" .. E(core.settings:get("address") or "") .. "]"
	fs[#fs + 1] = "field[9.9,2.6;2.3,0.9;port;Port;" .. E(core.settings:get("remote_port") or "30000") .. "]"
	fs[#fs + 1] = "field[3.8,4.1;4.1,0.9;name;Your name;" .. E(player_name()) .. "]"
	fs[#fs + 1] = "pwdfield[8.1,4.1;4.1,0.9;password;Password]"
	fs[#fs + 1] = "field_close_on_enter[address;false]field_close_on_enter[port;false]field_close_on_enter[name;false]"
	fs[#fs + 1] = "textarea[3.8,5.4;8.4,1.9;;;" .. E("Both devices must be on the same Wi-Fi or hotspot. On the host, open a world with \"Let friends join\" ticked, then type the host's IP address here.") .. "]"
	if data.error then fs[#fs + 1] = "label[3.8,7.3;" .. E(data.error) .. "]" end
	fs[#fs + 1] = style("connect", "gold") .. "button[3.8,7.6;4.1,1.1;connect;Join]button[8.1,7.6;4.1,1.1;cancel;Back]"
	return fs
end

function screens.about(data)
	local fs = frame(16, 10.4)
	panel(fs, 2, 0.8, 12, 8.8, data.screen == "licences" and "Licences" or "About AFCRAFT")
	local text = "AFCRAFT is an offline-first voxel sandbox for Windows and Android.\n\n" ..
		"Build, explore and survive, on your own or with friends on the same network."
	if data.screen == "licences" then
		-- required by the engine's licence
		text = "The AFCRAFT engine is a modified version of Luanti, which is free software under the " ..
			"GNU Lesser General Public License, version 2.1 or later. Copyright belongs to its authors. " ..
			"The licence text and source code come with AFCRAFT.\n\nThe AFCRAFT menu, game, textures, " ..
			"models and sounds are original work."
	end
	fs[#fs + 1] = "textarea[2.7,2.2;10.6,5.4;;;" .. E(text) .. "]"
	if data.screen == "about" then fs[#fs + 1] = "button[3.5,8.1;4,1;licences;Licences]" end
	fs[#fs + 1] = "button[8.5,8.1;4,1;cancel;Back]"
	return fs
end
screens.licences = screens.about

local function start_world(this, fields)
	local data = this.data
	local raw = menudata.worldlist:get_raw_index(data.selected)
	if not raw or raw == 0 then return end
	if transfer.auto_backup(menudata.worldlist:get_raw_element(raw), VERSION) == "failed" then
		if data.warned ~= raw then
			data.warned = raw
			data.message = "Automatic backup failed (free space?). Press PLAY again to continue anyway."
			ui.update()
			return
		end
	end
	core.settings:set_bool("creative_mode", world_flag(data.selected, "creative_mode", false))
	core.settings:set_bool("enable_damage", world_flag(data.selected, "enable_damage", true))
	core.settings:set_bool("enable_server", data.host == true)
	core.settings:set("menu_last_game", GAME)
	core.settings:set("afcraft_last_world", menudata.worldlist:get_raw_element(raw).name)
	gamedata.selected_world = raw
	if data.host then
		local name = (fields.name or ""):gsub("[^%w_-]", "")
		if name == "" then name = player_name() end
		core.settings:set("name", name)
		core.settings:set("port", fields.port or "30000")
		gamedata.mode, gamedata.playername, gamedata.password = "host", name, fields.password or ""
		gamedata.port, gamedata.address = fields.port or "30000", ""
	else
		gamedata.mode = "singleplayer"
	end
	core.start()
end

local function create_world(data)
	local name = (data.wname or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then
		local n = 1
		repeat
			name = "My World " .. n
			n = n + 1
		until not menudata.worldlist:uid_exists_raw(name)
	end
	if menudata.worldlist:uid_exists_raw(name) then return "A world with that name already exists" end
	local seed = data.seed
	if not seed or seed == "" then seed = tostring(math.random(1, 2000000000)) end
	local err = core.create_world(name, GAME, {fixed_map_seed = seed, mg_name = "v7"})
	if err then return err end
	refresh_worlds()
	for i, w in ipairs(menudata.worldlist:get_list()) do
		if w.name == name then
			data.selected = i
			menu_worldmt(i, "creative_mode", tostring(data.creative == true))
			menu_worldmt(i, "enable_damage", tostring(data.creative ~= true))
		end
	end
end

local function child(this, dlg)
	dlg:set_parent(this)
	this:hide()
	dlg:show()
end

local function handle(this, fields)
	local data = this.data
	local screen = data.screen
	local function go(s) data.screen, data.error, data.message, data.tip = s, nil, nil, nil; return true end

	if screen == "new" then
		if fields.wname then data.wname = fields.wname end
		if fields.seed then data.seed = fields.seed end
	end

	if screen == "home" then
		if fields.resume then
			refresh_worlds()
			local i = last_world()
			if i then
				data.selected, data.host = i, false
				start_world(this, fields)
				-- if the backup failed, the warning is shown on the world list
				if data.message then data.screen = "worlds"; ui.update() end
			end
			return true
		end
		if fields.play then
			refresh_worlds()
			local last = core.settings:get("afcraft_last_world")
			for i, w in ipairs(menudata.worldlist:get_list()) do
				if w.name == last then data.selected = i end
			end
			return go("worlds")
		end
		if fields.multi then return go("join") end
		if fields.about then return go("about") end
		if fields.settings then child(this, create_settings_dlg()); return true end
		if fields.quit then core.close(); return true end
	elseif screen == "worlds" then
		if fields.worlds then
			local ev = core.explode_textlist_event(fields.worlds)
			if ev.type == "CHG" or ev.type == "DCL" then data.selected = ev.index end
			if ev.type == "DCL" then start_world(this, fields) end
			return true
		end
		if fields.mode_survival or fields.mode_creative then
			local creative = fields.mode_creative ~= nil
			menu_worldmt(data.selected, "creative_mode", tostring(creative))
			menu_worldmt(data.selected, "enable_damage", tostring(not creative))
			return true
		end
		if fields.host then data.host = core.is_yes(fields.host); return true end
		if fields.go then start_world(this, fields); return true end
		if fields.new then data.wname, data.seed, data.creative = "", "", false; return go("new") end
		if fields.back then return go("home") end
		if fields.import then return go("import") end
		local world = menudata.worldlist:get_list()[data.selected]
		if world and fields.delete then
			child(this, create_delete_world_dlg(world.name, menudata.worldlist:get_raw_index(data.selected)))
			return true
		end
		if world and fields.safety then
			data.world, data.exported, data.backup = world, nil, 1
			return go("safety")
		end
		if world and fields.mods then
			child(this, create_configure_world_dlg(menudata.worldlist:get_raw_index(data.selected)))
			return true
		end
	elseif screen == "safety" then
		if fields.backups then data.backup = core.explode_textlist_event(fields.backups).index; return true end
		if fields.backup then
			local ok, err = transfer.backup(data.world)
			data.message, data.backup = ok and "Backup saved." or err, 1
			return true
		end
		if fields.export then
			local path, err = transfer.export(data.world)
			data.exported = path
			data.message = path and ("Saved as " .. path:match("[^/\\]+$") .. " in the exports folder.") or err
			return true
		end
		if fields.share and data.exported then
			if ANDROID then core.share_file(data.exported) else core.open_dir(transfer.dir("exports")) end
			return true
		end
		if fields.restore then
			local when = transfer.backups(data.world)[data.backup]
			if when then
				local name, err = transfer.restore(data.world, when)
				refresh_worlds()
				data.message = name and ("Restored as \"" .. name .. "\".") or err
			end
			return true
		end
		if fields.cancel then return go("worlds") end
	elseif screen == "import" then
		if fields.files then data.file = core.explode_textlist_event(fields.files).index; return true end
		if fields.refresh then data.message = nil; return true end
		if fields.folder then core.open_dir(transfer.dir("imports")); return true end
		if fields.doimport and data.files[data.file] then
			local name, err = transfer.import(data.files[data.file].path)
			refresh_worlds()
			data.message = name and ("Imported as \"" .. name .. "\".") or err
			return true
		end
		if fields.cancel then return go("worlds") end
	elseif screen == "new" then
		if fields.new_survival then data.creative = false; return true end
		if fields.new_creative then data.creative = true; return true end
		if fields.create then
			local err = create_world(data)
			if err then data.error = err; return true end
			return go("worlds")
		end
		if fields.cancel then return go("worlds") end
	elseif screen == "join" then
		if fields.cancel then return go("home") end
		if fields.connect then
			local name = (fields.name or ""):gsub("[^%w_-]", "")
			local port = tonumber(fields.port)
			local address = (fields.address or ""):gsub("%s", "")
			if address == "" or not port or name == "" then
				data.error = "Fill in the address, port and your name"
				return true
			end
			core.settings:set("name", name)
			core.settings:set("address", address)
			core.settings:set("remote_port", tostring(port))
			gamedata.mode, gamedata.address, gamedata.port = "join", address, port
			gamedata.playername, gamedata.password = name, fields.password or ""
			gamedata.selected_world, gamedata.allow_login_or_register = 0, "any"
			core.start()
			return true
		end
	elseif screen == "about" then
		if fields.licences then return go("licences") end
		if fields.cancel then return go("home") end
	elseif screen == "licences" then
		if fields.cancel then return go("about") end
	end
	return false
end

local main -- the menu itself; the engine passes dialog event handlers only the event
local function events(event)
	local this = main
	if event == "MenuQuit" then
		local screen = this.data.screen
		if screen == "home" then core.close()
		elseif screen == "licences" then this.data.screen = "about"
		elseif screen == "new" or screen == "safety" or screen == "import" then this.data.screen = "worlds"
		else this.data.screen = "home" end
		ui.update()
		return true
	end
	if event == "Refresh" then
		refresh_worlds()
		ui.update()
		return true
	end
	return false
end

local function backdrop()
	core.set_clouds(false)
	core.set_background("background", ART .. "backdrop.png")
	core.set_background("header", "")
	core.set_background("footer", "")
	core.set_background("overlay", "")
end

function afcraft_menu_start()
	gamedata.worldindex = 0
	menudata.worldlist = filterlist.create(core.get_worlds, compare_worlds,
		function(element, uid) return element.name == uid end,
		function(element, gameid) return element.gameid == gameid end)
	menudata.worldlist:add_sort_mechanism("alphabetic", sort_worlds_alphabetic)
	menudata.worldlist:set_sortmode("alphabetic")
	refresh_worlds()

	-- keep our backdrop even when other screens ask for the engine's default one
	mm_game_theme.set_engine = backdrop
	backdrop()

	main = dialog_create("maintab", function(data) return table.concat(screens[data.screen](data)) end, handle, events)
	main.data.screen = "home"
	ui.set_default("maintab")
	main:show()
	ui.update()
end
