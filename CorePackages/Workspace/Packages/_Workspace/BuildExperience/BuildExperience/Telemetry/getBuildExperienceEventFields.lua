local HttpService = game:GetService("HttpService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local chatOpenTelemetry = require(parent.DataHydration.CreatorAgentChat).chatOpenTelemetry

local function getBuildExperienceEventFields(eventType: string, data, value)
	local eventIds, v = chatOpenTelemetry.resolveEventIds(data.chatOpenId, data.conversationId, data.universeId)
	local conversationId = data.conversationId or v
	return {
		eventType = eventType,
		universeId = data.universeId,
		placeId = data.placeId,
		conversationId = conversationId,
		messageId = data.messageId,
		turnId = data.turnId,
		chatOpenId = eventIds,
		parameters = if value then HttpService:JSONEncode(value) else nil,
	}
end

return getBuildExperienceEventFields