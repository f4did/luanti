-- Smooth play on ordinary computers, and aiming with your finger on phones.
local function host(name) return core.is_singleplayer() or name == core.settings:get("name") end

-- Applied once; after that the player's own choice in Settings > Graphics stays.
local function speed_up()
	if core.settings:get("afcraft_speed_017") == "1" then return false end
	core.settings:set("afcraft_speed_017", "1")
	local range = tonumber(core.settings:get("viewing_range")) or 160
	if range > 100 then core.settings:set("viewing_range", "100") end
	for _, key in ipairs({"enable_dynamic_shadows", "enable_bloom", "enable_volumetric_lighting", "enable_water_reflections"}) do
		core.settings:set(key, "false")
	end
	core.settings:set("client_mesh_chunk", "4") -- far fewer things to draw, from the next start
	core.settings:set("active_block_range", "3")
	core.settings:set("max_block_send_distance", "8")
	core.settings:set("dedicated_server_step", "0.09")
	return true
end

core.register_on_joinplayer(function(player)
	local name = player:get_player_name()
	if host(name) then
		speed_up()
		-- a tap or long press works on the block under your finger, not under a crosshair
		core.settings:set("touch_interaction_style", "tap")
	end
	core.after(1.5, function()
		local p = core.get_player_by_name(name)
		if not (p and afcraft.drive.is_touch(name)) then return end
		-- finger aiming works in the view through your own eyes, so start there
		p:set_camera({mode = "first"})
		core.after(1, function() if p:is_valid() then p:set_camera({mode = "any"}) end end)
		core.chat_send_player(name, "Tap a block to build right there. Hold on a block to break it.")
	end)
end)
