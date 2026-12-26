local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useSignalState = SignalsReact.useSignalState

local InExperienceDetailsPromptContainer = require(parent.InExperienceDetailsPrompt.InExperienceDetailsPromptContainer)

local getExperienceDetailsSheetStore = require(script.Parent.getExperienceDetailsSheetStore)
local useHideTabBarWhileOpen = require(script.Parent.useHideTabBarWhileOpen)
local useJoinExperience = require(Moments.ExperienceDetailsSheet.Join.useJoinExperience)

local FFlagMomentsFixRecommendationImpressionLifecycle = require(Moments.Flags.FFlagMomentsFixRecommendationImpressionLifecycle)
local FFlagMomentsTabsBehindModalScrim = require(Moments.Flags.FFlagMomentsTabsBehindModalScrim)
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)
local FFlagMomentsPlayEvent = require(Moments.Flags.FFlagMomentsPlayEvent)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)

local Analytics = MomentsCommon.Analytics
local EventNames = Analytics.EventNames
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent

local function ExperienceDetailsSheet()
	local experienceDetailsSheetStore = getExperienceDetailsSheetStore(false)
	local signalState = useSignalState(experienceDetailsSheetStore.getIsOpen)

	local signalState2 = useSignalState(experienceDetailsSheetStore.getContext)
	local joinExperience = useJoinExperience()

	if not FFlagMomentsTabsBehindModalScrim then
		useHideTabBarWhileOpen(signalState)
	end

	React.useEffect(function()
		if signalState and signalState2 then
			if signalState2.feedItemId ~= nil and signalState2.feedItemId ~= "" then
				fireAnalyticsEvent(EventNames.ExperienceDetailsOpened, {
					feedItemId = signalState2.feedItemId,
					feedSessionId = signalState2.tracingId or "",
					placeId = tostring(signalState2.placeId),
					universeId = tostring(signalState2.universeId),
				})
			else
				local text = signalState2.feedItemId == nil and "nil" or "empty"
				Analytics.reportMomentSkip("feed_action", text, { action = "edp" })
			end
		end
	end, { signalState, signalState2 })

	local onJoin = React.useCallback(function(p: number?)
		if signalState2 then
			local result
			if FFlagMomentsFixRecommendationImpressionLifecycle and signalState2.onBeforeJoin ~= nil then
				result = signalState2.onBeforeJoin(
					if FFlagMomentsNavigationEvent then NavigationDestinationType.ExperienceJoin else nil
				)
			end
			joinExperience(signalState2, p, if FFlagMomentsPlayEvent then result else nil)
		end
		experienceDetailsSheetStore.close()
	end, { joinExperience, signalState2, experienceDetailsSheetStore.close })

	if not signalState or signalState2 == nil then
		return nil
	end

	return React.createElement(InExperienceDetailsPromptContainer, {
		universeId = tostring(signalState2.universeId),
		onClose = experienceDetailsSheetStore.close,
		onJoin = onJoin,
	})
end

return React.memo(ExperienceDetailsSheet)