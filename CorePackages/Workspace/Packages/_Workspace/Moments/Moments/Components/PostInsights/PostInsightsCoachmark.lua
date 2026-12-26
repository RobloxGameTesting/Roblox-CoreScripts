local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local usePostInsightsCoachmarkViewModel = require(script.Parent.usePostInsightsCoachmarkViewModel)

local function PostInsightsCoachmark(props)
	local postInsightsCoachmarkViewModel = usePostInsightsCoachmarkViewModel(props)

	if not postInsightsCoachmarkViewModel.shouldMount then
		return props.children
	end

	local PersistentCoachmark = require(parent.MomentsCommon.PersistentCoachmark)

	return React.createElement(PersistentCoachmark, {
		title = postInsightsCoachmarkViewModel.title,
		text = postInsightsCoachmarkViewModel.text,
		impressionCache = postInsightsCoachmarkViewModel.impressionCache,
		maxImpressions = postInsightsCoachmarkViewModel.maxImpressions,
		autoDismissSeconds = postInsightsCoachmarkViewModel.autoDismissSeconds,
		isSessionHandled = postInsightsCoachmarkViewModel.isSessionHandled,
		onSessionHandled = postInsightsCoachmarkViewModel.onSessionHandled,
		onImpression = postInsightsCoachmarkViewModel.onImpression,
		onDismissed = postInsightsCoachmarkViewModel.onDismissed,
		hidden = postInsightsCoachmarkViewModel.hidden,
		side = Foundation.Enums.PopoverSide.Left,
		align = Foundation.Enums.PopoverAlign.Center,
	}, props.children)
end

return PostInsightsCoachmark