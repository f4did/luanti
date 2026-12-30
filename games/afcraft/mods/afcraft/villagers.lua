-- Villagers live around village wells and barter. Village places are saved with
-- the world; the villagers themselves are recreated when a player comes near.
local storage = core.get_mod_storage()
local villages = core.deserialize(storage:get_string("villages")) or {}
local F = core.formspec_escape
local PER_VILLAGE = 5

function afcraft.add_village(pos)
	for _, v in ipairs(villages) do
		if vector.distance(v, pos) < 16 then return end
	end
	villages[#villages + 1] = vector.new(pos)
	storage:set_string("villages", core.serialize(villages))
end

function afcraft.near_village(pos)
	for _, v in ipairs(villages) do
		if vector.distance(pos, v) < 40 then return true end
	end
	return false
end

local TRADES = {
	farmer = {title = "Farmer",
		{"afcraft:wheat 6", "afcraft:bread 3"}, {"afcraft:coal 4", "afcraft:apple 4"},
		{"afcraft:apple 6", "afcraft:seeds 8"}, {"afcraft:iron_ingot 1", "afcraft:cooked_meat 4"}},
	mason = {title = "Mason",
		{"afcraft:coal 3", "afcraft:torch 12"}, {"afcraft:cobblestone 16", "afcraft:brick 8"},
		{"afcraft:bread 2", "afcraft:glass 6"}, {"afcraft:iron_ingot 2", "afcraft:polished_marble 16"}},
	trader = {title = "Trader",
		{"afcraft:iron_ingot 4", "afcraft:crystal 1"}, {"afcraft:crystal 1", "afcraft:iron_ingot 3"},
		{"afcraft:fabric_white 3", "afcraft:iron_ingot 1"}, {"afcraft:bread 4", "afcraft:birch_sapling 2"}},
}
local JOBS = {"farmer", "mason", "trader"}
local RESIDENTS = {"farmer", "mason", "trader", "doctor", "officer"}
local open = {} -- player name -> {job, object}

local function show(name, note)
	local t = open[name]
	local trades = TRADES[t.job]
	local fs = {"formspec_version[4]size[9,8]label[0.5,0.6;" .. trades.title .. "]label[0.5,1.2;You give]label[5,1.2;You get]"}
	for i, trade in ipairs(trades) do
		local give, get = ItemStack(trade[1]), ItemStack(trade[2])
		local y = 1.5 + (i - 1) * 1.3
		fs[#fs + 1] = ("item_image[0.5,%f;1,1;%s]label[1.7,%f;x%d]item_image[5,%f;1,1;%s]label[6.2,%f;x%d]button[7,%f;1.5,0.9;t%d;Trade]"):format(
			y, F(give:get_name()), y + 0.5, give:get_count(), y, F(get:get_name()), y + 0.5, get:get_count(), y + 0.05, i)
		fs[#fs + 1] = ("tooltip[0.5,%f;2,1;%s]tooltip[5,%f;2,1;%s]"):format(y, F(give:get_short_description()), y, F(get:get_short_description()))
	end
	if note then fs[#fs + 1] = "label[0.5,7.4;" .. F(note) .. "]" end
	core.show_formspec(name, "afcraft:trade", table.concat(fs))
end

-- swaps the items only if the player can both pay and carry the result
function afcraft.trade(player, job, index)
	local trade = TRADES[job] and TRADES[job][index]
	if not trade then return false, "No such trade" end
	local inv = player:get_inventory()
	local give, get = ItemStack(trade[1]), ItemStack(trade[2])
	if not inv:contains_item("main", give) then return false, "You don't have enough for that." end
	local before = inv:get_list("main")
	inv:remove_item("main", give)
	if not inv:room_for_item("main", get) then
		inv:set_list("main", before)
		return false, "Your inventory is full."
	end
	inv:add_item("main", get)
	return true, "Done."
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:trade" then return end
	local name = player:get_player_name()
	local t = open[name]
	if not t or fields.quit then open[name] = nil return true end
	local pos = t.object:get_pos()
	if not pos or vector.distance(pos, player:get_pos()) > 8 then
		core.close_formspec(name, formname)
		open[name] = nil
		return true
	end
	for i = 1, #TRADES[t.job] do
		if fields["t" .. i] then
			local _, note = afcraft.trade(player, t.job, i)
			show(name, note)
			break
		end
	end
	return true
end)
core.register_on_leaveplayer(function(player) open[player:get_player_name()] = nil end)

for _, job in ipairs(JOBS) do
	afcraft.register_mob("villager_" .. job, {hp = 20, speed = 0.7, voice = "woolly", npc = true, tether = 10,
		box = {-0.3, 0, -0.3, 0.3, 1.7, 0.3}, drops = {},
		rightclick = function(self, clicker)
			if not (clicker and clicker:is_player()) then return end
			self.idle, self.turn = true, 8 -- stand still while trading
			local name = clicker:get_player_name()
			open[name] = {job = job, object = self.object}
			show(name)
		end})
end

local function free_spot(center)
	for _ = 1, 12 do
		local x, z = center.x + math.random(-6, 6), center.z + math.random(-6, 6)
		for y = center.y + 3, center.y - 3, -1 do
			local below = core.registered_nodes[core.get_node({x = x, y = y - 1, z = z}).name]
			if below and below.walkable and core.get_node({x = x, y = y, z = z}).name == "air"
					and core.get_node({x = x, y = y + 1, z = z}).name == "air" then
				return {x = x, y = y, z = z}
			end
		end
	end
end

local timer = 0
core.register_globalstep(function(dt)
	timer = timer + dt
	if timer < 4 then return end
	timer = 0
	for _, village in ipairs(villages) do
		local near = false
		for _, p in ipairs(core.get_connected_players()) do
			if vector.distance(p:get_pos(), village) < 48 then near = true break end
		end
		if near and core.get_node_or_nil(village) then
			local have = {}
			for _, o in ipairs(core.get_objects_inside_radius(village, 40)) do
				local e = o:get_luaentity()
				local job = e and e.name:match("^afcraft:villager_(.+)$")
				if job then have[job] = true end
			end
			for i = 1, PER_VILLAGE do
				local job = RESIDENTS[i]
				local spot = not have[job] and free_spot(village)
				if spot then core.add_entity(spot, "afcraft:villager_" .. job, core.pos_to_string(village)) end
			end
		end
	end
end)
