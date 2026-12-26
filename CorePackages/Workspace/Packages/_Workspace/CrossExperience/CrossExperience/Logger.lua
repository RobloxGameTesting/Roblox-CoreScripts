local CrossExperience = script:FindFirstAncestor("CrossExperience")

local dependencies = require(CrossExperience.dependencies)
local Lumberyak = dependencies.Lumberyak

local logger = Lumberyak.Logger.new(nil, "CrossExperience")

logger:addSink({
	maxLevel = game:DefineFastString("CrossExpEventLoggingLevel", Lumberyak.Logger.Levels.Error),

	log = function(_, p, _)
		print(p)
	end,
})

return logger