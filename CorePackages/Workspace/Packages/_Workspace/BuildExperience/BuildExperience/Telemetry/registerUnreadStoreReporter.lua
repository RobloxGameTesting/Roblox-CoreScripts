local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local unreadDotTelemetry = require(script.Parent.unreadDotTelemetry)

local unreadStoreReporter = {
	ack = unreadDotTelemetry.reportUnreadAck,
	refresh = unreadDotTelemetry.reportUnreadRefresh,
}

local function registerUnreadStoreReporter()
	CreatorAgentChat.setUnreadStoreReporter(unreadStoreReporter)
end

return registerUnreadStoreReporter