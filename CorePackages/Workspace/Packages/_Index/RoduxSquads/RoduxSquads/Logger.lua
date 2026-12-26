local RoduxSquads = script:FindFirstAncestor("RoduxSquads")
local parent = RoduxSquads.Parent

local Lumberyak = require(parent.Lumberyak)

local FFlagDebugSquadLogsEnabled = require(parent.SharedFlags).FFlagDebugSquadLogsEnabled

local logger = Lumberyak.Logger.new(nil, "RoduxSquads")

logger:setContext({ prefix = "[RoduxSquads] - " })
logger:addSink({
	maxLevel = if FFlagDebugSquadLogsEnabled then logger.Levels.Debug else logger.Levels.Warning,
	log = function(_, p, _)
		print(p)
	end,
})

return logger