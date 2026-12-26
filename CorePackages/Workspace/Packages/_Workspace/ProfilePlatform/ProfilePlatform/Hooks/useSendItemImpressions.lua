local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactAnalytics = require(parent.RoactServiceTags).RoactAnalytics

local AppEventIngestService = require(parent.RoactServiceTags).AppEventIngestService

local UnifiedLogging = require(parent.UnifiedLogging)
local SendItemImpressions = UnifiedLogging.SendItemImpressions

local AppPage = require(parent.RobloxAppEnums).AppPage

local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)

local EventNames = require(ProfilePlatform.Analytics.EventNames)

return function(p, p2: number, p3: string, p4: number, component: string)
	local roactService = useRoactService(AppEventIngestService)
	local roactService2 = useRoactService(RoactAnalytics)
	local profilePlatform = AppPage.ProfilePlatform
	local profileAnalyticsContext = useProfileAnalyticsContext()

	return React.useCallback(function(p5)
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileImpressionsSent, {
			component = component,
		})
		if SendItemImpressions and SendItemImpressions.sendFromProfile then
			SendItemImpressions.sendFromProfile(
				roactService,
				roactService2,
				p5,
				p,
				p2,
				profilePlatform,
				p3,
				p4,
				component
			)
		end
	end, {
		roactService2,
		p4,
		component,
		p3,
		roactService,
		profilePlatform,
		p,
		p2,
		SendItemImpressions,
	})
end