local Squads = script:FindFirstAncestor("Squads")
local parent = Squads.Parent
local FFlagDebugSquadLogsEnabled = require(parent.SharedFlags).FFlagDebugSquadLogsEnabled
local Logger = require(parent.Lumberyak).Logger

local logger = Logger.new(nil, "Squads")

logger:setContext({ prefix = "[Squads] - " })
logger:addSink({
	maxLevel = if FFlagDebugSquadLogsEnabled then logger.Levels.Debug else logger.Levels.Warning,
	log = function(_, p, _)
		print(p)
	end,
})

return logger