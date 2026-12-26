local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local FFlagMomentsFixOverlayRemountImpressions = require(Moments.Flags.FFlagMomentsFixOverlayRemountImpressions)
local MomentImpressionMemory = require(Moments.Components.Feed.Items.Moment.MomentImpressionMemory)
local getFeedMuteVariant = require(script.Parent.getFeedMuteVariant)
local useIsSettledActiveMoment = require(script.Parent.useIsSettledActiveMoment)

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent

local function useFeedMuteButtonImpression(placement, momentId: string, p: string?)
	local current = useIsSettledActiveMoment()

	local ref = if FFlagMomentsFixOverlayRemountImpressions and p ~= nil
		then MomentImpressionMemory.useImpressionRef(p)
		else React.useRef(false)

	React.useEffect(function()
		local refCurrent = ref.current
		ref.current = current
		if current and not refCurrent then
			fireAnalyticsEvent(EventNames.FeedMuteButtonImpression, { placement = placement, momentId = momentId })
		end
	end, { current, placement, momentId })
end

return useFeedMuteButtonImpression