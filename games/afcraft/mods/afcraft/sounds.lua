afcraft = {}
local function set(step, dug)
	return {footstep = {name = step, gain = 0.25}, dig = {name = step, gain = 0.5},
		dug = {name = dug or step, gain = 0.8}, place = {name = "af_place", gain = 0.8}}
end
afcraft.sounds = {
	stone = set("af_stone"), soil = set("af_soil"), wood = set("af_wood"),
	leaves = set("af_leaves"), sand = set("af_sand"), glass = set("af_stone", "af_glass"),
}
