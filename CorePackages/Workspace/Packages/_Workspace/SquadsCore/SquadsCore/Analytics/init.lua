local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local AnalyticsFactory = SocialLuaAnalytics.Analytics.AnalyticsFactory
local DefaultAnalyticsService = SocialLuaAnalytics.Analytics.DefaultAnalyticsService

local EventNames = require(script.EventNames)
local EventStreamActionList = require(script.EventStreamActionList)

local playSessionId = RbxAnalyticsService:GetPlaySessionId()

local staticInfoForAllEvents = {
	playSessionId = if playSessionId ~= "" then playSessionId else nil,
	placeId = if game.PlaceId > 0 then tostring(game.PlaceId) else nil,
	universeId = if game.GameId > 0 then tostring(game.GameId) else nil,
	placeInstanceId = if game.JobId ~= "" then tostring(game.JobId) else nil,
}

return {
	Analytics = AnalyticsFactory.setUpAnalyticsFactory({
		eventLists = {
			EventStream = EventStreamActionList,
			Diag = nil,
		},
		analyticsImpl = {
			EventStream = DefaultAnalyticsService.EventStream,
			Diag = nil,
		},
		staticInfoForAllEvents = staticInfoForAllEvents,
	}),
	EventNames = EventNames,
	logInExpCoplayTelemetry = require(script.logInExpCoplayTelemetry),
}