local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local FeedMuteToggleView = require(script.Parent.FeedMuteToggleView)
local getFeedMuteVariant = require(script.Parent.getFeedMuteVariant)
local MomentContext = require(Moments.Components.Feed.Items.Moment.MomentContext)
local useFeedMuteButtonImpression = require(script.Parent.useFeedMuteButtonImpression)
local useFeedMuteToggleViewModel = require(script.Parent.useFeedMuteToggleViewModel)

local function FeedMuteToggleContainer(props)
	local moment = MomentContext.useMoment()
	local feedMuteToggleViewModel = useFeedMuteToggleViewModel(props.placement, moment.momentId)
	useFeedMuteButtonImpression(
		props.placement,
		moment.momentId,
		props.placement == "UnderMore" and "feedMuteToggle" or nil
	)
	return React.createElement(FeedMuteToggleView, {
		isMuted = feedMuteToggleViewModel.isMuted,
		onActivated = feedMuteToggleViewModel.onActivated,
		placement = props.placement,
		LayoutOrder = props.LayoutOrder,
	})
end

return FeedMuteToggleContainer