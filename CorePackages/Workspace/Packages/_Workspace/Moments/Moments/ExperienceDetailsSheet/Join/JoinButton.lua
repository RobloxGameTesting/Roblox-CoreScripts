local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Button = Foundation.Button

local useSignalState = SignalsReact.useSignalState

local Types = require(Moments.ExperienceDetailsSheet.Types)
local FeedContext = require(Moments.Components.Feed.FeedContext)
local useJoinExperience = require(script.Parent.useJoinExperience)
local useJoinCtaImpression = require(script.Parent.useJoinCtaImpression)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)

local FFlagMomentsFixRecommendationImpressionLifecycle = require(Moments.Flags.FFlagMomentsFixRecommendationImpressionLifecycle)
local NavigationDestinationType = require(Moments.Enums.NavigationDestinationType)
local FFlagMomentsNavigationEvent = require(Moments.Flags.FFlagMomentsNavigationEvent)
local FFlagMomentsPlayEvent = require(Moments.Flags.FFlagMomentsPlayEvent)

local function JoinButton(props)
	local joinExperience = useJoinExperience()
	local signalState = useSignalState(GetMomentsPreferencesStore(false).getIsTeleporting)

	useJoinCtaImpression(props.isDisabled == true, props.reportsImpression == true)
	local feedOptional
	if FFlagMomentsFixRecommendationImpressionLifecycle then
		feedOptional = FeedContext.useFeedOptional()
	end

	local context = props.context

	return React.createElement(Button, {
		LayoutOrder = props.LayoutOrder,
		text = props.text,
		size = Foundation.Enums.InputSize.Medium,
		variant = Foundation.Enums.ButtonVariant.Emphasis,
		isDisabled = props.isDisabled == true or signalState,
		testId = props.testId,
		onActivated = function()
			local result
			if FFlagMomentsFixRecommendationImpressionLifecycle and feedOptional ~= nil then
				result = feedOptional.flushView(
					if FFlagMomentsNavigationEvent then NavigationDestinationType.ExperienceJoin else nil
				)
			end
			joinExperience(context, nil, if FFlagMomentsPlayEvent then result else nil)
		end,
	})
end

return React.memo(JoinButton)