-- Townsfolk you can choose, pets that follow you, shops with coins, and more.
local F = core.formspec_escape
local function say(name, text) core.chat_send_player(name, text) end
local function near(player, obj)
	local p = obj:is_valid() and obj:get_pos()
	return p and vector.distance(p, player:get_pos()) < 8
end

---------------------------------------------------------------- coins
local START = 30
local function coins(player) return player:get_meta():get_int("afcraft:coins") end
local function add_coins(player, n) player:get_meta():set_int("afcraft:coins", coins(player) + n) end
core.register_on_newplayer(function(player) add_coins(player, START) end)


---------------------------------------------------------------- pets
local PETS = {{"dog", "Dog", 2.6, 0.75}, {"cat", "Cat", 2.4, 0.65}, {"rabbit", "Rabbit", 2.8, 0.55}, {"parrot", "Parrot", 3.0, 0.65}}
for _, p in ipairs(PETS) do
	local kind, label, speed, height = p[1], p[2], p[3], p[4]
	local full = "afcraft:pet_" .. kind
	local box = {-0.3, 0, -0.3, 0.3, height, 0.3}
	local tex = "af_mob_" .. kind .. ".png"
	local function caption(self)
		self.object:set_properties({infotext = ("%s's %s%s"):format(self.owner or "Someone", label:lower(), self.stay and " (waiting)" or "")})
	end
	core.register_entity(full, {
		initial_properties = {visual = "mesh", mesh = "af_" .. kind .. ".glb", textures = {tex, tex, tex, tex, tex, tex},
			visual_size = {x = 10, y = 10}, collisionbox = box, selectionbox = box, physical = true, stepheight = 1.1,
			static_save = true, backface_culling = false},
		on_activate = function(self, data)
			local d = core.deserialize(data or "", true) or {}
			self.owner, self.stay, self.t = d.owner, d.stay, 0
			self.object:set_armor_groups({immortal = 1})
			self.object:set_acceleration({x = 0, y = -9.8, z = 0})
			caption(self)
		end,
		get_staticdata = function(self) return core.serialize({owner = self.owner, stay = self.stay}) end,
		on_rightclick = function(self, clicker)
			if not (clicker and clicker:is_player()) then return end
			local name = clicker:get_player_name()
			if self.owner and name ~= self.owner then say(name, "This " .. label:lower() .. " belongs to " .. self.owner .. ".") return end
			self.owner, self.stay = name, not self.stay
			caption(self)
			core.sound_play("af_woolly", {object = self.object, gain = 0.5, pitch = 1.8}, true)
			say(name, self.stay and ("Your " .. label:lower() .. " will wait here.") or ("Your " .. label:lower() .. " follows you."))
		end,
		on_punch = function(self, puncher)
			if puncher and puncher:is_player() and puncher:get_player_name() == self.owner and puncher:get_player_control().sneak then
				local left = puncher:get_inventory():add_item("main", full)
				if left:is_empty() then self.object:remove() end
			end
			return true
		end,
		on_step = function(self, dt)
			self.t = self.t + dt
			if self.t < 0.2 then return end
			self.t = 0
			local obj = self.object
			local pos = obj:get_pos()
			local owner = not self.stay and self.owner and core.get_player_by_name(self.owner)
			local v = obj:get_velocity()
			local go = 0
			if owner then
				local at = owner:get_pos()
				local far = vector.distance(at, pos)
				if far > 18 and not owner:get_attach() then
					obj:set_pos(vector.offset(at, 1, 0.5, 1))
					return
				end
				if far > 2.5 then
					obj:set_yaw(core.dir_to_yaw(vector.subtract(at, pos)))
					go = far > 7 and speed * 2 or speed
				end
			end
			local dir = core.yaw_to_dir(obj:get_yaw())
			obj:set_velocity({x = dir.x * go, y = math.max(v.y, -8), z = dir.z * go})
			afcraft.walk(self, obj, go > 0, math.max(0.8, go))
		end})
	core.register_craftitem(full, {description = label .. "\nPlace to let it out. Right-click it: wait or follow.", af_cat = "item",
		inventory_image = "af_icon_" .. kind .. ".png", stack_max = 1,
		on_place = function(stack, placer, pointed)
			if pointed.type ~= "node" or not placer then return stack end
			local name = placer:get_player_name()
			if core.is_protected(pointed.above, name) then return stack end
			local obj = core.add_entity(vector.offset(pointed.above, 0, -0.45, 0), full, core.serialize({owner = name}))
			if obj and not core.is_creative_enabled(name) then stack:take_item() end
			return stack
		end})
end

---------------------------------------------------------------- shops
local SHOPS = {
	general = {"General Store", {{"afcraft:torch 8", 3}, {"afcraft:map", 10}, {"afcraft:flask_empty", 2}, {"afcraft:coat", 15},
		{"afcraft:seeds 4", 2}, {"afcraft:oak_sapling 2", 3}, {"afcraft:glass 8", 6}, {"afcraft:lantern 2", 6}}},
	food = {"Food Court", {{"afcraft:bread", 3}, {"afcraft:carrot 3", 2}, {"afcraft:burger", 7}, {"afcraft:pizza", 8},
		{"afcraft:sandwich", 5}, {"afcraft:cake", 6}, {"afcraft:soda", 3}, {"afcraft:fruit_juice", 4},
		{"afcraft:milkshake", 5}, {"afcraft:tea", 2}, {"afcraft:cocoa", 3}, {"afcraft:cooked_meat", 6}}},
	pets = {"Pet Shop", {{"afcraft:pet_dog", 30}, {"afcraft:pet_cat", 25}, {"afcraft:pet_rabbit", 20}, {"afcraft:pet_parrot", 35}}},
	home = {"Furniture Store", {{"afcraft:bed", 12}, {"afcraft:chair_oak", 4}, {"afcraft:sofa_blue", 10}, {"afcraft:tv", 20},
		{"afcraft:computer", 25}, {"afcraft:fridge", 18}, {"afcraft:lamp_post", 8}, {"afcraft:pot_red", 3}}},
	cars = {"Vehicle Showroom", {{"afcraft:kart", 40}, {"afcraft:sedan", 60}, {"afcraft:taxi", 60}, {"afcraft:jeep", 70},
		{"afcraft:sports_car", 110}, {"afcraft:sultan", 200}, {"afcraft:rosso", 260}, {"afcraft:bus", 90}, {"afcraft:boat", 30}, {"afcraft:helicopter", 180}}},
	sultan = {"Sultan Showroom", {{"afcraft:sultan", 200}, {"afcraft:sultan_coupe", 210}, {"afcraft:nawab", 180}, {"afcraft:sedan", 60}}},
	rosso = {"Rosso Supercar Gallery", {{"afcraft:rosso", 260}, {"afcraft:rosso_spider", 290}, {"afcraft:toofan", 450}, {"afcraft:racing_car", 300}}},
}
-- what shops pay: item, how many, coins
local SELL = {{"afcraft:apple", 2, 1}, {"afcraft:wheat", 2, 1}, {"afcraft:coal", 2, 1}, {"afcraft:cobblestone", 16, 1},
	{"afcraft:egg", 1, 1}, {"afcraft:raw_meat", 1, 2}, {"afcraft:iron_ingot", 1, 3}, {"afcraft:crystal", 1, 12}}

local open = {} -- player name -> {shop, object, tab}

local function card(fs, x, y, item, top, button, id)
	local stack = ItemStack(item)
	local short = stack:get_short_description()
	fs[#fs + 1] = ("image[%f,%f;2.7,2.9;af_card.png;15]item_image[%f,%f;1.3,1.3;%s]label[%f,%f;%s]button[%f,%f;2.3,0.7;%s;%s]tooltip[%f,%f;2.7,1.9;%s]"):format(
		x, y, x + 0.7, y + 0.2, F(stack:get_name()), x + 0.2, y + 1.75, F(top), x + 0.2, y + 2.05, id, F(button), x, y, F(short))
end

local function show_shop(name, note)
	local o = open[name]
	local player = core.get_player_by_name(name)
	local shop = SHOPS[o.shop]
	local free = core.is_creative_enabled(name)
	local list = o.tab == "sell" and SELL or shop[2]
	local rows = math.ceil(#list / 4)
	local h = 2.4 + rows * 3.1 + 0.6
	local fs = {("formspec_version[6]size[12.2,%f]style_type[label;font=bold;font_size=+6]label[0.5,0.7;%s]style_type[label;font=normal;font_size=+0]" ..
		"label[8.2,0.7;%s]button[0.5,1.25;2.4,0.8;buy;Buy]button[3.1,1.25;2.4,0.8;sell;Sell]style[%s;bgimg=af_gold.png;bgimg_hovered=af_gold_hover.png;textcolor=#3a2004]" ..
		"button[%s;%s]"):format(h, F(shop[1]), F(free and "Creative: everything is free" or ("Your coins: " .. coins(player))),
		o.tab, o.tab == "sell" and "3.1,1.25;2.4,0.8;sell" or "0.5,1.25;2.4,0.8;buy", o.tab == "sell" and "Sell" or "Buy")}
	for i, e in ipairs(list) do
		local x, y = 0.5 + ((i - 1) % 4) * 2.85, 2.4 + math.floor((i - 1) / 4) * 3.1
		if o.tab == "sell" then
			card(fs, x, y, e[1] .. " " .. e[2], ("x%d for %d"):format(e[2], e[3]), "Sell", "s" .. i)
		else
			local count = ItemStack(e[1]):get_count()
			card(fs, x, y, e[1], free and "Free" or (e[2] .. " coins" .. (count > 1 and (" x" .. count) or "")), "Get", "b" .. i)
		end
	end
	if note then fs[#fs + 1] = ("label[0.5,%f;%s]"):format(h - 0.35, F(note)) end
	core.show_formspec(name, "afcraft:shop", table.concat(fs))
end

local function open_shop(player, shop, object)
	local name = player:get_player_name()
	open[name] = {shop = SHOPS[shop] and shop or "general", object = object, tab = "buy"}
	show_shop(name)
end

local function buy(player, shop, i)
	local e = SHOPS[shop] and SHOPS[shop][2][i]
	if not e then return false, "Not for sale." end
	local free = core.is_creative_enabled(player:get_player_name())
	local inv, stack = player:get_inventory(), ItemStack(e[1])
	if not free and coins(player) < e[2] then return false, "You need " .. e[2] .. " coins. Sell something first." end
	if not inv:room_for_item("main", stack) then return false, "Your inventory is full." end
	inv:add_item("main", stack)
	if not free then add_coins(player, -e[2]) end
	return true, "Enjoy your " .. stack:get_short_description():match("^[^\n]*") .. "!"
end

local function sell(player, i)
	local e = SELL[i]
	if not e then return false end
	local inv, stack = player:get_inventory(), ItemStack(e[1] .. " " .. e[2])
	if not inv:contains_item("main", stack) then return false, "You don't have that many." end
	inv:remove_item("main", stack)
	add_coins(player, e[3])
	return true, ("Sold. +%d coins."):format(e[3])
end

---------------------------------------------------------------- the townsfolk
local ROLES = { -- id, title, shop or nil
	{"man", "Man"}, {"woman", "Woman"}, {"police", "Police"}, {"policewoman", "Lady Cop"}, {"officer", "IAS"},
	{"doctor", "Doctor"}, {"nurse", "Nurse"}, {"firefighter", "Fireman"}, {"teacher", "Teacher"}, {"chef", "Chef", "food"},
	{"shopkeeper", "Seller", "general"}, {"petkeeper", "Pet Seller", "pets"},
	{"banker", "Banker"}, {"guard", "Guard"},
	{"pilot", "Pilot"}, {"air_hostess", "Air Hostess"}, {"steward", "Steward"}, {"ground_crew", "Crew"},
	{"astronaut", "Astronaut"}, {"scientist", "Scientist"}, {"engineer", "Engineer"}, {"painter", "Painter"}, {"singer", "Singer"},
	{"gardener", "Gardener"}, {"grandma", "Grandma"}, {"grandpa", "Grandpa"}, {"boy", "Boy"}, {"girl", "Girl"}, {"clown", "Clown"}, {"ninja", "Ninja"}, {"king", "King"}, {"queen", "Queen"}, {"butler", "Butler"}, {"farmer", "Farmer"}, {"mason", "Mason"}, {"trader", "Trader"}}

local LINES = {
	man = {"Lovely day for building.", "Have you seen the new mall?"}, woman = {"Hi there! Nice to meet you.", "A sofa makes any house a home."},
	police = {"Police: All safe here.", "Police: Call me if anyone takes your things."}, firefighter = {"Firefighter: Keep water near your fireplace!", "Firefighter: Ready for anything."},
}
LINES.policewoman = LINES.police
LINES.guard = {"Guard: The castle is safe.", "Guard: None shall pass... except you."}
LINES.king = {"King: Welcome to my castle!", "King: Stay for the feast tonight."}
LINES.queen = {"Queen: How lovely to have visitors.", "Queen: Have you seen the gardens?"}
LINES.pilot = {"Pilot: Tap the blue flight desk and I will fly you.", "Pilot: Clear skies today!"}
LINES.air_hostess = {"Air Hostess: Welcome aboard!", "Air Hostess: Enjoy your flight."}
LINES.steward = {"Steward: May I take your bag?", "Steward: Your seat is ready."}
LINES.ground_crew = {"Ground crew: Runway is clear."}
LINES.astronaut = {"Astronaut: The stars are amazing from up there."}
LINES.scientist = {"Scientist: I am testing something exciting."}
LINES.engineer = {"Engineer: This will stand for a hundred years."}
LINES.painter = {"Painter: Every house needs a little colour."}
LINES.singer = {"Singer: La la laa! Come to my show."}
LINES.gardener = {"Gardener: The roses are blooming."}
LINES.grandma = {"Grandma: Have you eaten, dear?", "Grandma: In my day this was all fields."}
LINES.grandpa = {"Grandpa: Sit, I will tell you a story."}
LINES.boy = {"Boy: Race you to the well!"}
LINES.girl = {"Girl: I saw a balloon in the sky!"}
LINES.clown = {"Clown: Honk honk!"}
LINES.ninja = {"Ninja: You saw nothing."}
LINES.butler = {"Butler: Shall I bring some tea?", "Butler: Your room is ready."}

local quiz = {}
local function ask_question(player, object)
	local a, b = math.random(2, 12), math.random(2, 12)
	local name = player:get_player_name()
	quiz[name] = {answer = a * b, object = object}
	core.show_formspec(name, "afcraft:quiz", ("formspec_version[6]size[7,4]label[0.6,0.8;Teacher: What is %d x %d?]" ..
		"field[0.6,1.5;5.8,0.9;answer;;]field_close_on_enter[answer;false]button[2,2.7;3,0.9;check;Check]"):format(a, b))
end

local function serve(role, self, player)
	local name = player:get_player_name()
	if role == "doctor" then afcraft.heal(player)
	elseif role == "nurse" then
		player:set_hp(20); say(name, "Nurse: There you go, good as new.")
	elseif role == "teacher" then ask_question(player, self.object)
	elseif role == "pilot" and afcraft.flights.menu(player, self.object:get_pos()) then return
	elseif role == "air_hostess" or role == "steward" then afcraft.flights.snack(player, role)
	elseif role == "banker" then
		local day = core.get_day_count() + 1
		if player:get_meta():get_int("afcraft:bank_day") < day then
			player:get_meta():set_int("afcraft:bank_day", day); add_coins(player, 10)
			say(name, "Banker: Here is today's 10 coins. You have " .. coins(player) .. ".")
		else
			say(name, "Banker: You have " .. coins(player) .. " coins. Come back tomorrow.")
		end
	else
		local lines = LINES[role] or {"Hello!"}
		local line = lines[math.random(#lines)]
		if not afcraft.quests.offer(role, player, self.object, line) then say(name, line) end
	end
end

local mobs = afcraft.mob_defs
for _, r in ipairs(ROLES) do
	local id, title, shop = r[1], r[2], r[3]
	local full = "afcraft:villager_" .. id
	if shop or not mobs[full] then
		afcraft.register_mob("villager_" .. id, {hp = 20, speed = 0.7, voice = "woolly", npc = true, tether = 8,
			box = {-0.3, 0, -0.3, 0.3, 1.85, 0.3}, drops = {},
			think = (id == "police" or id == "policewoman") and mobs["afcraft:villager_officer"].think or nil,
			rightclick = function(self, clicker)
				if not (clicker and clicker:is_player()) then return end
				self.idle, self.turn = true, 8
				local to = vector.subtract(clicker:get_pos(), self.object:get_pos())
				self.yaw = core.dir_to_yaw(to); self.object:set_yaw(self.yaw)
				if self.shop or shop then open_shop(clicker, self.shop or shop, self.object)
				else serve(id, self, clicker) end
			end})
	end
end

for _, id in ipairs({"boy", "girl"}) do
	core.registered_entities["afcraft:villager_" .. id].initial_properties.visual_size = {x = 7.5, y = 7.5}
end

---------------------------------------------------------------- choosing who to invite
local HIRE = 20
local PAGE, page = 21, {} -- people per page
local function show_people(name, note)
	local free = core.is_creative_enabled(name)
	local fs = {"formspec_version[6]size[15.4,13.4]style_type[label;font=bold;font_size=+6]label[0.5,0.7;People and pets]" ..
		"style_type[label;font=normal;font_size=+0]label[0.5,1.3;" .. F(free and "Tap someone to bring them here." or
		("Inviting costs " .. HIRE .. " coins. You have " .. coins(core.get_player_by_name(name)) .. ".")) ..
		"  Sneak + hit sends them away.]style_type[button;font_size=-4]"}
	local pages = math.ceil(#ROLES / PAGE)
	local at = math.max(1, math.min(pages, page[name] or 1))
	page[name] = at
	for i = 1, PAGE do
		local r = ROLES[(at - 1) * PAGE + i]
		if not r then break end
		local x, y = 0.5 + ((i - 1) % 7) * 2.07, 1.7 + math.floor((i - 1) / 7) * 3.25
		fs[#fs + 1] = ("image[%f,%f;1.97,3.1;af_card.png;15]image[%f,%f;1.3,2.17;af_portrait_%s.png]button[%f,%f;1.86,0.65;p_%s;%s]"):format(
			x, y, x + 0.33, y + 0.12, r[1], x + 0.06, y + 2.35, r[1], F(r[2]))
	end
	for i, p in ipairs(PETS) do
		local x = 0.5 + (i - 1) * 2.42 -- pets
		fs[#fs + 1] = ("image[%f,11.45;2.25,1.55;af_card.png;15]image[%f,11.5;0.8,0.8;af_icon_%s.png]button[%f,12.3;2.05,0.6;a_%s;%s]"):format(
			x, x + 0.72, p[1], x + 0.1, p[1], F(p[2]))
	end
	fs[#fs + 1] = ("button[10.4,0.35;1.4,0.65;prev;<]label[12.1,0.68;%d / %d]button[13.4,0.35;1.4,0.65;next;>]"):format(at, pages)
	if note then fs[#fs + 1] = "label[10.3,12.2;" .. F(note) .. "]" end
	core.show_formspec(name, "afcraft:people", table.concat(fs))
end

local function spot_before(player)
	local pos, dir = player:get_pos(), core.yaw_to_dir(player:get_look_horizontal())
	for _, dist in ipairs({2.5, 1.5, 0}) do
		local p = vector.offset(pos, dir.x * dist, 0.1, dir.z * dist)
		local def = core.registered_nodes[core.get_node(vector.round(vector.offset(p, 0, 0.5, 0))).name]
		if def and not def.walkable then return p end
	end
	return pos
end

local function invite(player, role)
	local name = player:get_player_name()
	local free = core.is_creative_enabled(name)
	if not free and coins(player) < HIRE then return false, "Not enough coins." end
	local at = spot_before(player)
	if core.is_protected(vector.round(at), name) then return false, "This place is protected." end
	local obj = core.add_entity(at, "afcraft:villager_" .. role, "stay:" .. core.pos_to_string(vector.round(at)) .. "|")
	if not obj then return false, "No room here." end
	obj:set_yaw(player:get_look_horizontal() + math.pi)
	if not free then add_coins(player, -HIRE) end
	return true
end

core.register_on_player_receive_fields(function(player, formname, fields)
	local name = player:get_player_name()
	if formname == "afcraft:shop" then
		local o = open[name]
		if not o or fields.quit then open[name] = nil return true end
		if o.object and not near(player, o.object) then core.close_formspec(name, formname) open[name] = nil return true end
		if fields.buy then o.tab = "buy" show_shop(name)
		elseif fields.sell then o.tab = "sell" show_shop(name)
		else
			for i = 1, 12 do
				local note
				if fields["b" .. i] then note = select(2, buy(player, o.shop, i)) elseif fields["s" .. i] then note = select(2, sell(player, i)) end
				if note then show_shop(name, note) break end
			end
		end
		return true
	elseif formname == "afcraft:quiz" then
		local q = quiz[name]
		if not q or fields.quit then quiz[name] = nil return true end
		if fields.check or fields.key_enter_field == "answer" then
			quiz[name] = nil
			core.close_formspec(name, formname)
			if tonumber(fields.answer) == q.answer and near(player, q.object) then
				add_coins(player, 3)
				say(name, "Teacher: Correct! +3 coins.")
			else
				say(name, "Teacher: Not quite. It was " .. q.answer .. ".")
			end
		end
		return true
	elseif formname == "afcraft:people" then
		if fields.prev or fields.next then
			page[name] = (page[name] or 1) + (fields.next and 1 or -1)
			show_people(name)
			return true
		end
		for _, r in ipairs(ROLES) do
			if fields["p_" .. r[1]] then
				local ok, why = invite(player, r[1])
				if ok then core.close_formspec(name, formname) else show_people(name, why) end
				return true
			end
		end
		for _, p in ipairs(PETS) do
			if fields["a_" .. p[1]] then
				local free = core.is_creative_enabled(name)
				if free then
					core.add_entity(spot_before(player), "afcraft:pet_" .. p[1], core.serialize({owner = name}))
					core.close_formspec(name, formname)
				else
					show_people(name, "Buy pets at a pet shop.")
				end
				return true
			end
		end
		return true
	end
end)
core.register_on_leaveplayer(function(player) local n = player:get_player_name(); open[n], quiz[n] = nil, nil end)

core.register_chatcommand("people", {description = "Choose people and pets", func = function(name) show_people(name) return true end})

---------------------------------------------------------------- who works where
local P = afcraft.presets
local function staff(id, list)
	local old = P.make[id]
	if not old then return end
	P.make[id] = function()
		local c = old()
		c.entities = c.entities or {}
		for _, s in ipairs(list) do
			c.entities[#c.entities + 1] = {s[1], s[2], s[3], s[4]:find("^pet_") and ("afcraft:" .. s[4]) or ("afcraft:villager_" .. s[4]),
				not s[4]:find("^pet_") and "stay" or nil}
		end
		return c
	end
end
staff("police", {{5, 1, 3, "police"}, {11, 1, 3, "policewoman"}, {8, 1, 7, "officer"}})
staff("fire_station", {{7, 1, 3, "firefighter"}, {11, 1, 3, "firefighter"}})
staff("hospital", {{6, 1, 8, "doctor"}, {14, 1, 8, "nurse"}})
staff("school", {{11, 1, 3, "teacher"}})
staff("art_studio", {{7, 1, 4, "teacher"}})
staff("bank", {{7, 1, 4, "banker"}})
staff("shop", {{3, 1, 4, "shopkeeper"}})
staff("villa", {{6, 1, 5, "woman"}})
staff("hotel", {{6, 1, 3, "woman"}, {8, 1, 3, "man"}})

-- for machines that sell things
local function spend(player, price, item)
	local free = core.is_creative_enabled(player:get_player_name())
	local inv = player:get_inventory()
	if not free and coins(player) < price then return false, "You need " .. price .. " coins." end
	if not inv:room_for_item("main", item) then return false, "Your inventory is full." end
	inv:add_item("main", item)
	if not free then add_coins(player, -price) end
	return true
end

afcraft.people = {spend = spend, roles = ROLES, pets = PETS, shops = SHOPS, sell = SELL, buy = buy, sell_one = sell, coins = coins,
	add_coins = add_coins, invite = invite, show = show_people, open_shop = open_shop}
