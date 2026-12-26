local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local Navigation = require(parent.Navigation)
local SignalsReact = require(parent.SignalsReact)
local useNavigationFocus = Navigation.useNavigationFocus
local useSignalState = SignalsReact.useSignalState

local useMomentsTabIsVisible = require(Moments.Hooks.useMomentsTabIsVisible)

local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)

local feedPlaybackSuspension = MomentsCommon.Media.feedPlaybackSuspension

local function useFeedPlaybackActive()
	local navigationFocus = useNavigationFocus()
	local momentsTabIsVisible = useMomentsTabIsVisible()

	local signalState = useSignalState(feedPlaybackSuspension.getSuspended)

	local signalState2 = useSignalState(GetMomentsPreferencesStore(false).getIsTeleporting)

	return navigationFocus and momentsTabIsVisible and not signalState and not signalState2
end

return useFeedPlaybackActive