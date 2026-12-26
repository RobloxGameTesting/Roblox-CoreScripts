local BuildExperience = script:FindFirstAncestor("BuildExperience")

local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local GoalLockedActionId = require(BuildExperience.Analytics.Goals.GoalLockedActionId)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local FFlagBuildExperienceEventContextTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceEventContextTelemetry)

local function getGranularity(universeId: number, p) -- 4 equivalent calls inferred from this helper
	return {
		universeId = universeId,
		placeId = if p ~= nil then p.placeId else nil,
		conversationId = if p ~= nil then p.conversationId else nil,
	}
end

local function goalImpression(universeId: number, goalId: string, state: string, windowId, p)
	local v = {
		goalId = goalId,
		state = state,
		windowId = windowId,
	}
	sendBuildExperienceEvent(
		"ANALYTICS_PAGE_GOAL_IMPRESSION",
		if FFlagBuildExperienceEventContextTelemetry then getGranularity(universeId, p) else { universeId = universeId }, -- inferred equivalent call
		v
	)
end

local function goalClick(universeId: number, goalId: string, p)
	sendBuildExperienceEvent(
		"ANALYTICS_PAGE_GOAL_CLICK",
		if FFlagBuildExperienceEventContextTelemetry then getGranularity(universeId, p) else { universeId = universeId }, -- inferred equivalent call
		{ goalId = goalId }
	)
end

local function goalCtaImpression(universeId: number, goalId: string, actionId, slot: string, p)
	local v = {
		goalId = goalId,
		actionId = actionId,
		slot = slot,
	}
	sendBuildExperienceEvent(
		"ANALYTICS_PAGE_GOAL_CTA_IMPRESSION",
		if FFlagBuildExperienceEventContextTelemetry then getGranularity(universeId, p) else { universeId = universeId }, -- inferred equivalent call
		v
	)
end

local function goalCtaClick(universeId: number, goalId: string, actionId, slot: string, p)
	local v = {
		goalId = goalId,
		actionId = actionId,
		slot = slot,
	}
	sendBuildExperienceEvent(
		"ANALYTICS_PAGE_GOAL_CTA_CLICK",
		if FFlagBuildExperienceEventContextTelemetry then getGranularity(universeId, p) else { universeId = universeId }, -- inferred equivalent call
		v
	)
end

return {
	goalImpression = goalImpression,
	goalClick = goalClick,
	goalCtaImpression = goalCtaImpression,
	goalCtaClick = goalCtaClick,
}