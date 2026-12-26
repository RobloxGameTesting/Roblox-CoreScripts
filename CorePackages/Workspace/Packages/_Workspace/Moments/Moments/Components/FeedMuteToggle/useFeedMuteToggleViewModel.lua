local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local getFeedMuteVariant = require(script.Parent.getFeedMuteVariant)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent

local function useFeedMuteToggleViewModel(placement, momentId: string)
	local momentsPreferencesStore = GetMomentsPreferencesStore(false)
	local isMuted = SignalsReact.useSignalState(momentsPreferencesStore.getFeedGlobalMute)

	local onActivated = React.useCallback(function()
		fireAnalyticsEvent(
			if isMuted then EventNames.FeedUnmuteButtonPressed else EventNames.FeedMuteButtonPressed,
			{ placement = placement, momentId = momentId }
		)

		momentsPreferencesStore.toggleFeedGlobalMute()
	end, { isMuted, placement, momentId, momentsPreferencesStore })

	return {
		isMuted = isMuted,
		onActivated = onActivated,
	}
end

return useFeedMuteToggleViewModel