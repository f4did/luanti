-- Builder Wand (creative): select two corners, then fill, clear, copy, paste, undo
local MAX, UNDO_STEPS = 20000, 5
local sel, clip, undo = {}, {}, {}

local function say(name, text) core.chat_send_player(name, "[Builder] " .. text) end
local function allowed(name)
	if core.is_creative_enabled(name) then return true end
	say(name, "The Builder Wand works in Creative worlds only.")
end

local function bounds(a, b)
	return vector.new(math.min(a.x, b.x), math.min(a.y, b.y), math.min(a.z, b.z)),
		vector.new(math.max(a.x, b.x), math.max(a.y, b.y), math.max(a.z, b.z))
end

local function selection(name)
	local s = sel[name]
	if not (s and s.a and s.b) then say(name, "Choose both corners first.") return end
	local lo, hi = bounds(s.a, s.b)
	local n = (hi.x - lo.x + 1) * (hi.y - lo.y + 1) * (hi.z - lo.z + 1)
	if n > MAX then say(name, "That area has " .. n .. " blocks. The limit is " .. MAX .. ".") return end
	return lo, hi
end

-- never overwrite protected places or containers that still hold items
local function writable(pos, name)
	if core.is_protected(pos, name) then return false end
	for _, list in pairs(core.get_meta(pos):get_inventory():get_lists()) do
		for _, stack in ipairs(list) do
			if not stack:is_empty() then return false end
		end
	end
	return true
end

-- Writes many blocks in one go: light and the picture on screen are worked out once,
-- not once per block, so even a tower appears in seconds.
local function write(name, list, before)
	local lo, hi = vector.new(list[1].pos), vector.new(list[1].pos)
	for _, c in ipairs(list) do
		local p = c.pos
		if p.x < lo.x then lo.x = p.x elseif p.x > hi.x then hi.x = p.x end
		if p.y < lo.y then lo.y = p.y elseif p.y > hi.y then hi.y = p.y end
		if p.z < lo.z then lo.z = p.z elseif p.z > hi.z then hi.z = p.z end
	end
	local vm = VoxelManip()
	local emin, emax = vm:read_from_map(lo, hi)
	local area = VoxelArea:new({MinEdge = emin, MaxEdge = emax})
	local data, param2 = vm:get_data(), vm:get_param2_data()
	local meta = {}
	for _, p in ipairs(core.find_nodes_with_meta(lo, hi)) do meta[core.hash_node_position(p)] = p end
	local ids, later, skipped = {}, {}, 0
	local ignore = core.CONTENT_IGNORE
	for _, c in ipairs(list) do
		local p, node = c.pos, c.node
		local i = area:index(p.x, p.y, p.z)
		local old = data[i]
		local kept = meta[core.hash_node_position(p)]
		if old == ignore or core.is_protected(p, name) or (kept and not writable(p, name)) then
			skipped = skipped + 1
		else
			local oldname = core.get_name_from_content_id(old)
			before[#before + 1] = {pos = p, node = {name = oldname, param2 = param2[i]}}
			local new, was = core.registered_nodes[node.name], core.registered_nodes[oldname]
			-- blocks that set themselves up (chests, signs, desks...) are placed one by one
			if (new and new.on_construct) or (was and (was.on_destruct or was.after_destruct)) then
				later[#later + 1] = c
			else
				ids[node.name] = ids[node.name] or core.get_content_id(node.name)
				data[i], param2[i] = ids[node.name], node.param2 or 0
				if kept then core.get_meta(p):from_table(nil) end
			end
		end
	end
	vm:set_data(data)
	vm:set_param2_data(param2)
	vm:write_to_map(true)
	vm:update_liquids()
	for _, c in ipairs(later) do core.set_node(c.pos, c.node) end
	return skipped
end

-- watch: build from the ground up over a few seconds instead of all at once
local function apply(name, changes, record, finished, watch)
	local before, skipped, at = {}, 0, 0
	local size = watch and math.max(200, math.ceil(#changes / 45)) or math.max(1, #changes)
	local function step()
		local list = {}
		for i = at + 1, math.min(at + size, #changes) do list[#list + 1] = changes[i] end
		at = at + size
		if #list > 0 then skipped = skipped + write(name, list, before) end
		if at < #changes then core.after(0.15, step) return end
		if record then
			undo[name] = undo[name] or {}
			table.insert(undo[name], before)
			if #undo[name] > UNDO_STEPS then table.remove(undo[name], 1) end
		end
		say(name, #before .. " blocks changed." .. (skipped > 0 and (" " .. skipped .. " skipped.") or ""))
		if finished then finished() end
	end
	step()
end

local actions = {}
function actions.fill(name, lo, hi, node)
	local changes = {}
	for x = lo.x, hi.x do for y = lo.y, hi.y do for z = lo.z, hi.z do
		changes[#changes + 1] = {pos = vector.new(x, y, z), node = node}
	end end end
	apply(name, changes, true)
end

function actions.copy(name, lo, hi)
	local c = {}
	for x = lo.x, hi.x do for y = lo.y, hi.y do for z = lo.z, hi.z do
		local p = vector.new(x, y, z)
		core.load_area(p)
		c[#c + 1] = {off = vector.subtract(p, lo), node = core.get_node(p)}
	end end end
	clip[name] = c
	say(name, #c .. " blocks copied. Choose a corner, then Paste.")
end

function actions.paste(name)
	local s, c = sel[name], clip[name]
	if not c then say(name, "Copy something first.") return end
	if not (s and s.a) then say(name, "Choose corner A where the copy should start.") return end
	local changes = {}
	for i, e in ipairs(c) do
		changes[i] = {pos = vector.add(s.a, e.off), node = e.node}
	end
	apply(name, changes, true)
end

function actions.undo(name)
	local stack = undo[name]
	local last = stack and table.remove(stack)
	if not last then say(name, "Nothing to undo.") return end
	apply(name, last, false)
end

local function run(name, what)
	if not allowed(name) then return end
	if what == "paste" or what == "undo" then return actions[what](name) end
	local lo, hi = selection(name)
	if not lo then return end
	if what == "copy" then return actions.copy(name, lo, hi) end
	if what == "clear" then return actions.fill(name, lo, hi, {name = "air"}) end
	if what == "fill" then
		local player = core.get_player_by_name(name)
		-- fill with the first block found in the hotbar
		for i = 1, 8 do
			local item = player:get_inventory():get_stack("main", i):get_name()
			if core.registered_nodes[item] and item ~= "" then
				return actions.fill(name, lo, hi, {name = item})
			end
		end
		say(name, "Put a block in your hotbar first.")
	end
end

local function menu(name)
	local s = sel[name] or {}
	local function at(p) return p and core.pos_to_string(p) or "not set" end
	core.show_formspec(name, "afcraft:builder", "formspec_version[4]size[9,7]label[0.5,0.6;Builder Wand]" ..
		"label[0.5,1.3;" .. core.formspec_escape("Corner A: " .. at(s.a)) .. "]" ..
		"label[0.5,1.8;" .. core.formspec_escape("Corner B: " .. at(s.b)) .. "]" ..
		"button_exit[0.5,2.4;3.8,0.9;fill;Fill]button_exit[4.7,2.4;3.8,0.9;clear;Clear]" ..
		"button_exit[0.5,3.5;3.8,0.9;copy;Copy]button_exit[4.7,3.5;3.8,0.9;paste;Paste at A]" ..
		"button_exit[0.5,4.6;3.8,0.9;undo;Undo]button_exit[4.7,4.6;3.8,0.9;reset;Reset corners]" ..
		"label[0.5,6.2;Fill uses the first block in your hotbar.]")
end

local function corner(player, pointed, key)
	local name = player:get_player_name()
	if pointed.type ~= "node" or not allowed(name) then return end
	sel[name] = sel[name] or {}
	sel[name][key] = vector.new(pointed.under)
	say(name, "Corner " .. key:upper() .. " set to " .. core.pos_to_string(pointed.under))
end

core.register_tool("afcraft:wand", {description = "Builder Wand\nBreak: corner A. Place: corner B.\nPlace in the air: menu.",
	af_cat = "item", inventory_image = "af_wand.png", range = 8,
	on_use = function(stack, user, pointed) if user then corner(user, pointed, "a") end return stack end,
	on_place = function(stack, user, pointed) if user then corner(user, pointed, "b") end return stack end,
	on_secondary_use = function(stack, user) if user and allowed(user:get_player_name()) then menu(user:get_player_name()) end return stack end})

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:builder" then return end
	local name = player:get_player_name()
	if fields.reset then sel[name] = nil end
	for _, a in ipairs({"fill", "clear", "copy", "paste", "undo"}) do
		if fields[a] then run(name, a) end
	end
	return true
end)

core.register_chatcommand("build", {params = "fill | clear | copy | paste | undo | menu", description = "Builder Wand actions",
	func = function(name, param)
		if param == "" or param == "menu" then if allowed(name) then menu(name) end return true end
		if not ({fill = 1, clear = 1, copy = 1, paste = 1, undo = 1})[param] then return false, "Unknown action" end
		run(name, param)
		return true
	end})
core.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	sel[name], clip[name], undo[name] = nil, nil, nil
end)

afcraft.builder = {sel = sel, run = run, apply = apply, selection = selection}
