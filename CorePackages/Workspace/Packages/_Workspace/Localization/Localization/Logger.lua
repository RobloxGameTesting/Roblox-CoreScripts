local parent = script.Parent
local parent2 = parent.Parent

local Lumberyak = require(parent2.Lumberyak)

local logger = Lumberyak.Logger.new(nil, "LocalizationPackage")

logger:addSink({
	maxLevel = logger.Levels.Warning,
	log = function(_, p, _)
		print(p)
	end,
})

return logger