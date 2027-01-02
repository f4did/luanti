local path = core.get_modpath("afcraft")
for _, f in ipairs({"sounds", "blocks", "tools", "materials", "shapes", "functional",
		"furnace", "farming", "craft", "mapgen", "structures", "builder", "presets",
		"hunger", "mobs", "villagers", "special", "player", "builds2", "vehicles", "map", "power", "furniture", "people", "life", "mall", "city", "places2", "drive","touchui", "settings", "hud", "sky", "lift", "places3", "skylands", "farm","foods","comfort","homes","places4","guests","quests","flights","places5","traffic","places6","places7","fun","crew"}) do
	dofile(path .. "/" .. f .. ".lua")
end
