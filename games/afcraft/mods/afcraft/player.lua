local F = core.formspec_escape
-- every main menu is 15.4 x 13.4 (afcraft.MENU), so none of them changes size
afcraft.MENU = "15.4,13.4"
local COLS = 11
local state, list = {}, {}
local TABS_CREATIVE = {{"all", "All"}, {"build", "Build"}, {"colour", "Colour"}, {"shape", "Shapes"}, {"home", "Home"}, {"nature", "Nature"}, {"item", "Items"}, {"recipes", "Recipes"}}
local TABS_SURVIVAL = {{"craft", "Inventory"}, {"recipes", "Recipes"}}

core.register_on_mods_loaded(function()
	for name, def in pairs(core.registered_items) do
		if name:sub(1, 8) == "afcraft:" and core.get_item_group(name, "not_in_creative_inventory") == 0 then
			local cat = def.af_cat
			if not cat then cat = def.type == "node" and "build" or "item" end
			list[#list + 1] = {name = name, cat = cat, text = (def.description or name):lower()}
		end
	end
	local order = {build = 1, colour = 2, shape = 3, home = 4, nature = 5, item = 6}
	table.sort(list, function(a, b)
		if a.cat ~= b.cat then return order[a.cat] < order[b.cat] end
		return a.name < b.name
	end)
end)

local function matches(cat, query, craftable)
	local out = {}
	for _, e in ipairs(list) do
		if (cat == "all" or cat == "recipes" or e.cat == cat) and (query == "" or e.text:find(query, 1, true))
				and (not craftable or core.get_craft_recipe(e.name).items) then
			out[#out + 1] = e.name
		end
	end
	return out
end

local function grid(fs, st, items, y0, rows)
	local per = COLS * rows
	local pages = math.max(1, math.ceil(#items / per))
	st.page = math.min(math.max(st.page, 1), pages)
	for i = 1, per do
		local item = items[(st.page - 1) * per + i]
		if item then
			local x = 0.875 + ((i - 1) % COLS) * 1.25
			local y = y0 + math.floor((i - 1) / COLS) * 1.25
			fs[#fs + 1] = ("item_image_button[%f,%f;1.15,1.15;%s;pick_%s;]"):format(x, y, item, item:sub(9))
		end
	end
	return pages
end

local function search_bar(fs, st, y, pages)
	fs[#fs + 1] = ("field[0.875,%f;7.6,0.8;q;;%s]field_close_on_enter[q;false]button[8.7,%f;2,0.8;find;Search]" ..
		"button[11.2,%f;0.9,0.8;prev;<]label[12.5,%f;%d/%d]button[13.6,%f;0.9,0.8;next;>]"):format(
		y, F(st.query), y, y, y + 0.4, st.page, pages, y)
end

local function recipe_view(fs, st, y0)
	local recipes = core.get_all_craft_recipes(st.recipe) or {}
	if #recipes == 0 then return end
	st.variant = (st.variant - 1) % #recipes + 1
	local r = recipes[st.variant]
	local kind = r.method == "cooking" and "Cook in a furnace" or (r.width == 0 and "Craft in any arrangement" or "Craft in this shape")
	fs[#fs + 1] = ("label[0.875,%f;%s]"):format(y0, F(kind))
	local width = r.width == 0 and 3 or r.width
	if r.method == "cooking" then width = 1 end
	for i, item in pairs(r.items) do
		local x = 0.875 + ((i - 1) % width) * 1.1
		local y = y0 + 0.4 + math.floor((i - 1) / width) * 1.1
		local group = item:match("^group:(.+)$")
		local shown = group and ({planks = "afcraft:oak_planks", log = "afcraft:oak_log", fabric = "afcraft:fabric_white"})[group] or item
		fs[#fs + 1] = ("item_image_button[%f,%f;1,1;%s;rg_%d;%s]"):format(x, y, F(shown), i, group and "any" or "")
	end
	fs[#fs + 1] = ("label[4.7,%f;=>]item_image_button[5.4,%f;1.3,1.3;%s;rg_out;]"):format(y0 + 1.9, y0 + 1.25, F(r.output))
	if #recipes > 1 then
		fs[#fs + 1] = ("button[8.5,%f;4,0.8;variant;Other recipe %d/%d]"):format(y0 + 1.5, st.variant, #recipes)
	end
end

local function refresh(player)
	local name = player:get_player_name()
	local st = state[name]
	local creative = core.is_creative_enabled(name)
	local tabs = creative and TABS_CREATIVE or TABS_SURVIVAL
	local fs = {"formspec_version[4]size[" .. afcraft.MENU .. "]"}
	local w = 14.8 / #tabs
	for i, t in ipairs(tabs) do
		local skin = st.tab == t[1] and "style[tab_%s;bgimg=af_gold.png;bgimg_hovered=af_gold.png;textcolor=#3a2004;font=bold]" or "style[tab_%s;textcolor=#ffffff]"
		fs[#fs + 1] = (skin .. "button[%f,0.25;%f,0.8;tab_%s;%s]"):format(t[1], 0.3 + (i - 1) * w, w - 0.04, t[1], t[2])
	end
	if st.tab == "craft" then
		fs[#fs + 1] = "label[2.6,1.6;Crafting]list[current_player;craft;2.6,2;3,3;]label[6.7,3.8;=>]" ..
			"list[current_player;craftpreview;7.6,3.25;1,1;]list[current_player;main;2.825,6.8;8,4;]" ..
			"listring[current_player;main]listring[current_player;craft]" ..
			"button[10.2,2;3.6,0.8;people;People & Pets]button[10.2,2.95;3.6,0.8;views;Views]button[10.2,3.9;3.6,0.8;map;Map]button[10.2,4.85;3.6,0.8;settings;Settings]"
	elseif st.tab == "recipes" then
		local items = matches("all", st.query, true)
		local rows = st.recipe and 3 or 8
		local grid_fs = {}
		local pages = grid(grid_fs, st, items, 2.4, rows)
		search_bar(fs, st, 1.3, pages)
		for _, s in ipairs(grid_fs) do fs[#fs + 1] = s end
		if st.recipe then recipe_view(fs, st, 6.6)
		else fs[#fs + 1] = "label[0.875,12.9;Tap any item to see how to make it]" end
	else
		local grid_fs = {}
		local pages = grid(grid_fs, st, matches(st.tab, st.query), 2.4, 6)
		search_bar(fs, st, 1.3, pages)
		for _, s in ipairs(grid_fs) do fs[#fs + 1] = s end
		fs[#fs + 1] = "list[current_player;main;2.825,10.1;8,2;]"
		if creative then
			fs[#fs + 1] = "button[0.5,12.45;3.2,0.7;buildings;Buildings]button[3.8,12.45;3.6,0.7;people;People & Pets]" ..
				"button[7.5,12.45;2.2,0.7;views;Views]button[9.8,12.45;2.2,0.7;map;Map]button[12.1,12.45;2.8,0.7;settings;Settings]"
		else
			fs[#fs + 1] = "button[0.5,12.45;4.8,0.7;people;People & Pets]button[5.4,12.45;3,0.7;views;Views]" ..
				"button[8.5,12.45;3,0.7;map;Map]button[11.6,12.45;3.3,0.7;settings;Settings]"
		end
	end
	player:set_inventory_formspec(table.concat(fs))
end

local function welcome(name)
	local info = core.get_player_window_information and core.get_player_window_information(name)
	local touch = info and info.touch_controls
	local cards = touch and {
		{"Move", "Joystick to walk. Double tap up or down: jetpack."},
		{"Build", "Hold a block to break it. Tap to place or use."},
		{"Discover", "The inventory button opens blocks, recipes and the map."},
	} or {
		{"Move", "W A S D to walk, Space to jump. Double tap Space or Shift: jetpack."},
		{"Build", "Left click breaks. Right click places, opens, sits or sleeps."},
		{"Discover", "I opens blocks, recipes, ready-made buildings and the map."},
	}
	local fs = {"formspec_version[6]size[11,7.4]style_type[label;font=bold;font_size=+8]label[0.6,0.8;Welcome to AFCRAFT]" ..
		"style_type[label;font=normal;font_size=+0]box[0.6,1.25;1.6,0.07;#ffc348]"}
	for i, c in ipairs(cards) do
		local y = 1.65 + (i - 1) * 1.4
		fs[#fs + 1] = ("image[0.6,%f;9.8,1.25;af_btn.png;15]style_type[label;font=bold;textcolor=#ffc348]label[1,%f;%s]" ..
			"style_type[label;font=normal;textcolor=#ffffff]label[1,%f;%s]"):format(y, y + 0.38, F(c[1]), y + 0.88, F(c[2]))
	end
	fs[#fs + 1] = "style[go;bgimg=af_gold.png;bgimg_hovered=af_gold.png;textcolor=#3a2004;font=bold]button_exit[3.5,6;4,1;go;Start playing]"
	core.show_formspec(name, "afcraft:welcome", table.concat(fs))
end

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	local creative = core.is_creative_enabled(name)
	state[name] = {page = 1, query = "", tab = creative and "all" or "craft", variant = 1}
	local inv = player:get_inventory()
	inv:set_size("main", 32)
	inv:set_size("craft", 9)
	inv:set_width("craft", 3)
	player:hud_set_hotbar_itemcount(8)
	player:hud_set_hotbar_image("af_hotbar.png")
	player:hud_set_hotbar_selected_image("af_hotbar_selected.png")
	player:set_formspec_prepend("bgcolor[#00000000]background9[0,0;1,1;af_panel.png;true;15]" ..
		"style_type[button;bgimg=af_btn.png;bgimg_hovered=af_btn_hover.png;bgimg_pressed=af_btn_press.png;bgimg_middle=15;border=false;padding=-11]" ..
		"listcolors[#232c4a;#3d5a86;#6478b4;#141a30;#ffffff]")
	if creative then
		local privs = core.get_player_privs(name)
		privs.fly, privs.fast = true, true
		core.set_player_privs(name, privs)
	end
	-- creative players break blocks almost instantly
	inv:set_size("hand", creative and 1 or 0)
	if creative then inv:set_stack("hand", 1, "afcraft:creative_hand") end
	refresh(player)
	local meta = player:get_meta()
	if meta:get_int("afcraft:welcomed") == 0 then
		meta:set_int("afcraft:welcomed", 1)
		core.after(1.5, function() if core.get_player_by_name(name) then welcome(name) end end)
	end
end)
core.register_on_leaveplayer(function(player) state[player:get_player_name()] = nil end)
core.register_chatcommand("help_afcraft", {description = "Show the controls", func = function(name) welcome(name) return true end})

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "" then return end
	local name = player:get_player_name()
	local st = state[name]
	if not st then return end
	local creative = core.is_creative_enabled(name)
	local redraw = false
	if fields.q then st.query = fields.q:lower():sub(1, 40) end
	if fields.map then afcraft.map.open(player) return true end
	if fields.people then afcraft.people.show(name) return true end
	if fields.views then afcraft.hud.show_views(name) return true end
	if fields.settings then afcraft.world.show(name) return true end
	if fields.buildings and creative then afcraft.presets.show(name) return true end
	if fields.find or fields.key_enter_field == "q" then st.page, redraw = 1, true end
	if fields.prev then st.page, redraw = st.page - 1, true end
	if fields.next then st.page, redraw = st.page + 1, true end
	if fields.variant then st.variant, redraw = st.variant + 1, true end
	for _, t in ipairs(creative and TABS_CREATIVE or TABS_SURVIVAL) do
		if fields["tab_" .. t[1]] then st.tab, st.page, st.query, st.recipe, redraw = t[1], 1, "", nil, true end
	end
	for key in pairs(fields) do
		local item = key:match("^pick_(.+)$")
		item = item and "afcraft:" .. item
		if item and core.registered_items[item] then
			if st.tab == "recipes" then
				st.recipe, st.variant, st.page, redraw = item, 1, 1, true
			elseif creative then
				local stack = ItemStack(item)
				stack:set_count(stack:get_stack_max())
				player:get_inventory():add_item("main", stack)
			end
		end
	end
	if redraw then refresh(player) end
	return true
end)

-- creative: placing does not use up items, digging does not duplicate them
core.register_on_placenode(function(_, _, placer)
	return placer and placer:is_player() and core.is_creative_enabled(placer:get_player_name())
end)
local drops = core.handle_node_drops
function core.handle_node_drops(pos, items, digger)
	if digger and digger:is_player() and core.is_creative_enabled(digger:get_player_name()) then
		return
	end
	return drops(pos, items, digger)
end

-- a brand new player can spawn inside a tree; lift them into open air
core.register_on_newplayer(function(player)
	local function lift(tries)
		if not player:is_valid() then return end
		local p = vector.round(player:get_pos())
		for up = 0, 24 do
			local feet = core.get_node({x = p.x, y = p.y + up, z = p.z}).name
			local head = core.get_node({x = p.x, y = p.y + up + 1, z = p.z}).name
			if feet == "ignore" or head == "ignore" then break end
			if feet == "air" and head == "air" then
				if up > 0 then player:set_pos({x = p.x, y = p.y + up, z = p.z}) end
				return
			end
		end
		if tries > 0 then core.after(1, lift, tries - 1) end
	end
	core.after(1, lift, 10)
end)
