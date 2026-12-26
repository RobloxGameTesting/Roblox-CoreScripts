local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Players = game:GetService("Players")

local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local VerticalPager = require(Moments.Components.VerticalPager)
local useFeedOptional = require(Moments.Components.Feed.FeedContext).useFeedOptional
local createMomentStore = require(Moments.Components.Feed.Items.Moment.createMomentStore)
local firePostInsightsCoachmarkEvent = require(script.Parent.firePostInsightsCoachmarkEvent)
local getPostInsightsCoachmarkSessionStore = require(script.Parent.getPostInsightsCoachmarkSessionStore)
local getPostInsightsPageStore = require(script.Parent.getPostInsightsPageStore)
local postInsightsCoachmarkImpressionCache = require(script.Parent.postInsightsCoachmarkImpressionCache)
local postInsightsStrings = require(script.Parent.postInsightsStrings)

local FFlagMomentsComments = SharedFlags.FFlagMomentsComments

local getCommentsSheetStore =
	if FFlagMomentsComments then require(Moments.Components.Comments.Sheet.getCommentsSheetStore) else nil

local EventNames = MomentsCommon.Analytics.EventNames
local RecommendationSource = MomentsCommon.Analytics.RecommendationSource
local GetFIntMomentsCoachmarkMaxImpressions = MomentsCommon.Flags.GetFIntMomentsCoachmarkMaxImpressions
local GetFIntMomentsCoachmarkAutoDismissSeconds = MomentsCommon.Flags.GetFIntMomentsCoachmarkAutoDismissSeconds

local useLocalization = Localization.Hooks.useLocalization

local function onImpression()
	firePostInsightsCoachmarkEvent(EventNames.FTUXTooltipImpression)
end

local function onDismissed()
	firePostInsightsCoachmarkEvent(EventNames.FTUXTooltipDismissed)
end

local function usePostInsightsCoachmarkViewModel(data)
	local localization = useLocalization(postInsightsStrings.TOOLTIP_KEYS)
	local feedOptional = useFeedOptional()
	local verticalPager = VerticalPager.useVerticalPager()
	local item = VerticalPager.usePagerItem().item

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return item ~= nil and verticalPager.store.getCurrentItem(p) == item
		end)
	end, { verticalPager, item })
	local signalState = SignalsReact.useSignalState(computed)

	local signalState2 = SignalsReact.useSignalState(getPostInsightsPageStore(false).getIsOpen)
	local signalState3 = false
	if getCommentsSheetStore ~= nil then
		signalState3 = SignalsReact.useSignalState(getCommentsSheetStore(false).getIsOpen)
	end

	local flag = feedOptional ~= nil
		and feedOptional.recommendationSource == RecommendationSource.Profile
		and data.momentStore ~= nil
		and not data.isDisabled
		and data.moment.creatorId == (if Players.LocalPlayer then Players.LocalPlayer.UserId else nil)
	local isActiveFeed = flag and signalState and feedOptional ~= nil and feedOptional.isActiveFeed

	local state, setState = React.useState(false)
	React.useEffect(function()
		if isActiveFeed then
			setState(true)
		end
	end, { isActiveFeed })

	local state2, setState2 = React.useState(false)
	React.useEffect(function()
		if data.isMenuOpen then
			setState2(true)
		end
	end, { data.isMenuOpen })

	local postInsightsCoachmarkSessionStore = getPostInsightsCoachmarkSessionStore(false)

	return {
		shouldMount = flag and (isActiveFeed or state),
		hidden = not isActiveFeed or data.isMenuOpen or state2 or signalState3 or signalState2,
		title = localization.title,
		text = localization.text,
		impressionCache = postInsightsCoachmarkImpressionCache,
		maxImpressions = GetFIntMomentsCoachmarkMaxImpressions(),
		autoDismissSeconds = GetFIntMomentsCoachmarkAutoDismissSeconds(),
		isSessionHandled = postInsightsCoachmarkSessionStore.getIsHandled(false),
		onSessionHandled = postInsightsCoachmarkSessionStore.markHandled,
		onImpression = onImpression,
		onDismissed = onDismissed,
	}
end

return usePostInsightsCoachmarkViewModel