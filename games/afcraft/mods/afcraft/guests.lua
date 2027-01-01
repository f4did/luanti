-- What friends who join your world may do. The host can always do everything.
local G = {}
local storage = core.get_mod_storage()
local mine = core.deserialize(storage:get_string("guest_blocks")) or {} -- position -> who put it there
local dirty = false

G.MODES = {{"own", "Build, and break only what they built"}, {"all", "Build and break anything"}, {"look", "Only look around"}}

function G.mode()
	local m = storage:get_string("visitors")
	return (m == "all" or m == "look") and m or "own"
end
function G.set_mode(m)
	if m == "own" or m == "all" or m == "look" then storage:set_string("visitors", m) end
end

local function host(name)
	return core.is_singleplayer() or not name or name == "" or name == core.settings:get("name")
end
function G.full(name) return host(name) or G.mode() == "all" end
function G.may_join(name) return host(name) or G.mode() ~= "look" end
function G.owns(pos, name) return G.full(name) or (G.mode() == "own" and mine[core.hash_node_position(pos)] == name) end
function G.mark(pos, name)
	if host(name) then return end
	mine[core.hash_node_position(pos)] = name
	dirty = true
end

local before = core.is_protected
function core.is_protected(pos, name)
	if not G.full(name) then
		if G.mode() == "look" then return true end
		local node = core.get_node(vector.round(pos))
		local def = core.registered_nodes[node.name]
		-- an empty spot is somewhere to build; anything else must be theirs
		if not (node.name == "air" or (def and def.buildable_to)) and not G.owns(vector.round(pos), name) then return true end
	end
	return before(pos, name)
end

core.register_on_protection_violation(function(pos, name)
	core.chat_send_player(name, G.mode() == "look" and "The host lets visitors look around only."
		or "That belongs to the host. You can break what you built.")
end)

-- remember what visitors put down, so they can take it back
core.register_on_placenode(function(pos, node, placer)
	if placer and placer:is_player() then G.mark(pos, placer:get_player_name()) end
end)
core.register_on_dignode(function(pos)
	local key = core.hash_node_position(pos)
	if mine[key] then mine[key] = nil; dirty = true end
end)

local function save()
	if dirty then storage:set_string("guest_blocks", core.serialize(mine)); dirty = false end
end
local timer = 0
core.register_globalstep(function(dt)
	timer = timer + dt
	if timer > 20 then timer = 0; save() end
end)
core.register_on_shutdown(save)

afcraft.guests = G
