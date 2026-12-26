local GameJoinCard = script:FindFirstAncestor("GameJoinCard")

local Types = require(script.Parent.Types)
local useGameJoinCardAnalytics = require(GameJoinCard.Analytics.useGameJoinCardAnalytics)

local function getTelemetryFields(p)
	local telemetry = p.telemetry
	local universeId = telemetry.universeId
	return {
		friendId = p.userId,
		universeId = if universeId ~= nil and universeId ~= "" then universeId else nil,
		absolutePosition = telemetry.absolutePosition,
		joinGameCardId = telemetry.joinGameCardId,
	}
end

return getTelemetryFields