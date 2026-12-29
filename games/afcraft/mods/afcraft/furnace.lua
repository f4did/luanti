local S = afcraft.sounds
local function form(fuel, cook)
	return "formspec_version[4]size[10.75,10]label[0.5,0.5;Furnace]" ..
		"list[context;src;2.5,1;1,1;]list[context;fuel;2.5,3.5;1,1;]list[context;dst;6,2.25;2,1;]" ..
		"label[1.3,1.5;Input]label[1.3,4;Fuel]label[2.5,2.75;Heat " .. fuel .. "%]label[4,2.75;=> " .. cook .. "%]" ..
		"list[current_player;main;0.5,5;8,4;]listring[context;dst]listring[current_player;main]" ..
		"listring[context;src]listring[current_player;main]listring[context;fuel]listring[current_player;main]"
end

local function set_active(pos, active)
	local n = core.get_node(pos)
	local want = active and "afcraft:furnace_lit" or "afcraft:furnace"
	if n.name ~= want then core.swap_node(pos, {name = want, param2 = n.param2}) end
end

local function tick(pos, elapsed)
	local meta = core.get_meta(pos)
	local inv = meta:get_inventory()
	local burn, total, done = meta:get_float("burn"), meta:get_float("total"), meta:get_float("done")
	local step = math.min(elapsed, 60)
	while step > 0 do
		local result, after = core.get_craft_result({method = "cooking", width = 1, items = inv:get_list("src")})
		local can = result.time > 0 and inv:room_for_item("dst", result.item)
		if can and burn <= 0 then
			local fuel, rest = core.get_craft_result({method = "fuel", width = 1, items = inv:get_list("fuel")})
			if fuel.time > 0 then
				burn, total = fuel.time, fuel.time
				inv:set_list("fuel", rest.items)
			end
		end
		local dt = math.min(step, 1)
		step = step - dt
		if burn > 0 then
			burn = burn - dt
			if can then
				done = done + dt
				if done >= result.time then
					inv:add_item("dst", result.item)
					inv:set_list("src", after.items)
					done = 0
				end
			else
				done = 0
			end
		else
			done = 0
			break
		end
	end
	burn = math.max(burn, 0)
	meta:set_float("burn", burn); meta:set_float("total", total); meta:set_float("done", done)
	local result = core.get_craft_result({method = "cooking", width = 1, items = inv:get_list("src")})
	meta:set_string("formspec", form(total > 0 and math.floor(burn / total * 100) or 0,
		result.time > 0 and math.floor(done / result.time * 100) or 0))
	set_active(pos, burn > 0)
	return burn > 0
end

local function wake(pos)
	local t = core.get_node_timer(pos)
	if not t:is_started() then t:start(1) end
end

for _, lit in ipairs({false, true}) do
	core.register_node("afcraft:furnace" .. (lit and "_lit" or ""), {
		description = "Furnace", af_cat = "build", paramtype2 = "facedir",
		tiles = {"af_furnace_top.png", "af_furnace_top.png", "af_furnace_side.png", "af_furnace_side.png",
			"af_furnace_side.png", lit and "af_furnace_front_lit.png" or "af_furnace_front.png"},
		light_source = lit and 8 or 0, drop = "afcraft:furnace", sounds = S.stone,
		groups = {stone = 2, not_in_creative_inventory = lit and 1 or nil},
		on_construct = function(pos)
			local meta = core.get_meta(pos)
			local inv = meta:get_inventory()
			inv:set_size("src", 1); inv:set_size("fuel", 1); inv:set_size("dst", 2)
			meta:set_string("formspec", form(0, 0))
		end,
		can_dig = function(pos)
			local inv = core.get_meta(pos):get_inventory()
			return inv:is_empty("src") and inv:is_empty("fuel") and inv:is_empty("dst")
		end,
		allow_metadata_inventory_put = function(pos, list, _, stack, player)
			if core.is_protected(pos, player:get_player_name()) or list == "dst" then return 0 end
			return stack:get_count()
		end,
		on_metadata_inventory_put = wake, on_metadata_inventory_move = wake, on_metadata_inventory_take = wake,
		on_timer = tick,
	})
end
local C = "afcraft:cobblestone"
core.register_craft({output = "afcraft:furnace", recipe = {{C, C, C}, {C, "", C}, {C, C, C}}})
local function cook(out, from, time) core.register_craft({type = "cooking", output = out, recipe = from, cooktime = time or 6}) end
cook("afcraft:stone", C); cook("afcraft:glass", "afcraft:sand"); cook("afcraft:iron_ingot", "afcraft:raw_iron", 9)
cook("afcraft:charcoal", "group:log"); cook("afcraft:terracotta", "afcraft:clay"); cook("afcraft:cooked_meat", "afcraft:raw_meat")
cook("afcraft:baked_egg", "afcraft:egg")
local function fuel(item, time) core.register_craft({type = "fuel", recipe = item, burntime = time}) end
fuel("afcraft:coal", 40); fuel("afcraft:charcoal", 40); fuel("group:log", 15); fuel("group:planks", 8); fuel("afcraft:stick", 3)
