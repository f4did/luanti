afcraft = {}
local function set(step, dug)
	return {footstep = {name = step, gain = 0.07}, dig = {name = step, gain = 0.3},
		dug = {name = dug or step, gain = 0.7}, place = {name = "af_place", gain = 0.5}}
end
afcraft.sounds = {
	stone = set("af_stone"), soil = set("af_soil"), wood = set("af_wood"),
	leaves = set("af_leaves"), sand = set("af_sand"), glass = set("af_stone", "af_glass"), snow = set("af_snow"), metal = set("af_metal"),
}
