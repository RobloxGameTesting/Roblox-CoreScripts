local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local FFlagDebugSquadLogsEnabled = require(parent.SharedFlags).FFlagDebugSquadLogsEnabled
local Logger = require(parent.Lumberyak).Logger

local logger = Logger.new(nil, "SquadsCore")

logger:setContext({ prefix = "[SquadsCore] - " })
logger:addSink({
	maxLevel = if FFlagDebugSquadLogsEnabled then logger.Levels.Debug else logger.Levels.Warning,
	log = function(_, p, _)
		print(p)
	end,
})

return logger