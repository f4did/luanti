local path = core.get_modpath("afcraft")
for _, f in ipairs({"sounds", "blocks", "tools", "materials", "shapes", "functional",
		"furnace", "farming", "craft", "mapgen", "structures", "builder", "presets",
		"hunger", "mobs", "villagers", "special", "player", "builds2", "vehicles", "map", "power"}) do
	dofile(path .. "/" .. f .. ".lua")
end
