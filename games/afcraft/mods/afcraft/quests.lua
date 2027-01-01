-- Small jobs from the people you meet. One from each kind of person per game day.
local Q = {}
local F = core.formspec_escape
local open = {}

-- item, how many, coins
local JOBS = {
	king = {title = "King", {"afcraft:cake", 1, 25}, {"afcraft:iron_ingot", 5, 30}, {"afcraft:stone_brick", 20, 20}},
	queen = {title = "Queen", {"afcraft:red_flower", 6, 15}, {"afcraft:milkshake", 1, 14}, {"afcraft:yellow_flower", 6, 15}},
	chef = {title = "Chef", {"afcraft:carrot", 6, 12}, {"afcraft:wheat", 8, 14}, {"afcraft:apple", 5, 12}},
	butler = {title = "Butler", {"afcraft:tea", 2, 10}, {"afcraft:torch", 10, 12}, {"afcraft:glass", 8, 14}},
	guard = {title = "Guard", {"afcraft:bread", 4, 14}, {"afcraft:torch", 12, 14}, {"afcraft:cooked_meat", 3, 18}},
	police = {title = "Police", {"afcraft:tea", 2, 10}, {"afcraft:sandwich", 2, 20}},
	man = {title = "Neighbour", {"afcraft:oak_planks", 12, 10}, {"afcraft:burger", 1, 12}, {"afcraft:coal", 6, 12}},
	woman = {title = "Neighbour", {"afcraft:bread", 3, 11}, {"afcraft:fruit_juice", 1, 9}, {"afcraft:apple", 4, 10}},
}
JOBS.policewoman = JOBS.police
Q.jobs = JOBS

-- the job this person has for you now, or nil when you have done today's
function Q.current(player, role)
	local list = JOBS[role]
	if not list then return end
	local meta = player:get_meta()
	if meta:get_int("afcraft:quest_day_" .. role) == core.get_day_count() + 1 then return end
	return list[meta:get_int("afcraft:quest_n_" .. role) % #list + 1]
end

function Q.hand_in(player, role)
	local job = Q.current(player, role)
	if not job then return false, "Nothing more today." end
	local inv, want = player:get_inventory(), ItemStack(job[1] .. " " .. job[2])
	if not inv:contains_item("main", want) then return false, "You don't have enough yet." end
	inv:remove_item("main", want)
	afcraft.people.add_coins(player, job[3])
	local meta = player:get_meta()
	meta:set_int("afcraft:quest_day_" .. role, core.get_day_count() + 1)
	meta:set_int("afcraft:quest_n_" .. role, meta:get_int("afcraft:quest_n_" .. role) + 1)
	meta:set_int("afcraft:quests_done", meta:get_int("afcraft:quests_done") + 1)
	return true, "Thank you! You earned " .. job[3] .. " coins."
end

local function held(player, item)
	local n = 0
	for _, s in ipairs(player:get_inventory():get_list("main")) do
		if s:get_name() == item then n = n + s:get_count() end
	end
	return n
end

local function show(player)
	local name = player:get_player_name()
	local t = open[name]
	local job = JOBS[t.role]
	local want = Q.current(player, t.role)
	local fs = {"formspec_version[6]size[9,6.4]style_type[label;font=bold;font_size=+6]label[0.6,0.75;", F(job.title),
		"]style_type[label;font=normal;font_size=+0]box[0.6,1.2;1.6,0.07;#ffc348]label[0.6,1.75;", F(t.line), "]"}
	if want then
		local label = ItemStack(want[1]):get_short_description()
		fs[#fs + 1] = ("label[0.6,2.5;%s]item_image[0.6,2.9;1.2,1.2;%s]label[2.1,3.25;%s]label[2.1,3.75;%s]"):format(
			F("Could you bring me this?"), want[1], F(want[2] .. " x " .. label),
			F("You have " .. math.min(held(player, want[1]), want[2]) .. ". Reward: " .. want[3] .. " coins."))
		fs[#fs + 1] = "button[0.6,4.9;3.8,1;give;Hand over]button_exit[4.6,4.9;3.8,1;later;Not now]"
	else
		fs[#fs + 1] = "label[0.6,2.8;That is all for today. Come back tomorrow.]button_exit[0.6,4.9;7.8,1;later;Bye]"
	end
	if t.note then fs[#fs + 1] = "label[0.6,4.5;" .. F(t.note) .. "]" end
	core.show_formspec(name, "afcraft:quest", table.concat(fs))
end

-- true when this kind of person has jobs to give
function Q.offer(role, player, object, line)
	if not JOBS[role] then return false end
	open[player:get_player_name()] = {role = role, object = object, line = (line:gsub("^%a+: ", ""))}
	show(player)
	return true
end

core.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= "afcraft:quest" then return end
	local name = player:get_player_name()
	local t = open[name]
	if not t or fields.quit or fields.later then open[name] = nil return true end
	local at = t.object and t.object:get_pos()
	if not at or vector.distance(at, player:get_pos()) > 10 then core.close_formspec(name, formname) open[name] = nil return true end
	if fields.give then
		local _, note = Q.hand_in(player, t.role)
		t.note = note
		show(player)
	end
	return true
end)
core.register_on_leaveplayer(function(player) open[player:get_player_name()] = nil end)

afcraft.quests = Q
