local parent = script.Parent.Parent
local parent2 = parent.Parent
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)
local AnalyticsFactory = SocialLuaAnalytics.Analytics.AnalyticsFactory
local DefaultAnalyticsService = SocialLuaAnalytics.Analytics.DefaultAnalyticsService

local EventStreamActionList = require(script.Parent.EventStreamActionList)
local DiagActionList = require(script.Parent.DiagActionList)

local React = require(parent2.React)
local GetFFlagIsSquadEnabled = require(parent2.SharedFlags).GetFFlagIsSquadEnabled
local RoactChatAnalyticsContext = require(script.Parent.RoactChatAnalyticsContext)
local Logger = require(script.Parent.Logger)

local chatEntryPointNames = require(parent2.SocialCommon).Enums.ChatEntryPointNames

local useSelector = require(parent2.RoactUtils).Hooks.RoactRodux.useSelector

return function(p)
	local entryPoint = p.entryPoint
	if not entryPoint or not chatEntryPointNames[entryPoint] then
		Logger:warning("entryPoint=" .. tostring(entryPoint) .. " is not a reigstered value.")
		entryPoint = chatEntryPointNames.Unknown
	end

	local v = if GetFFlagIsSquadEnabled()
		then useSelector(function(p)
			local currentSquad = p.Squad and p.Squad.Squad and p.Squad.Squad.currentSquad
			return if currentSquad and currentSquad.squadId then currentSquad.squadId else nil
		end)
		else nil

	local playSessionId = RbxAnalyticsService:GetPlaySessionId()

	local value = React.useMemo(function()
		local fn = AnalyticsFactory.setUpAnalyticsFactory({
			eventLists = {
				EventStream = EventStreamActionList,
				Diag = DiagActionList,
			},
			analyticsImpl = {
				EventStream = DefaultAnalyticsService.EventStream,
				Diag = DefaultAnalyticsService.Diag,
			},
			staticInfoForAllEvents = {
				squadId = if GetFFlagIsSquadEnabled() then v else nil,
				entryPoint = entryPoint,
				channelsApiEnabled = true,
				playSessionId = playSessionId,
			},
		})
		return fn()
	end, {
		v,
		entryPoint,
		playSessionId,
	})

	return React.createElement(RoactChatAnalyticsContext.Provider, { value = value }, p.children)
end