local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local getFeedMuteVariant = require(script.Parent.getFeedMuteVariant)

local IconButton = Foundation.IconButton
local InputSize = Foundation.Enums.InputSize
local View = Foundation.View

local function FeedMuteToggleView(props)
	local isPlayButton = props.placement == "PlayButton"
	local button = React.createElement(IconButton, {
		icon = if props.isMuted then BuilderIcons.Icon.SpeakerSlash else BuilderIcons.Icon.Speaker,
		isCircular = isPlayButton,
		size = if isPlayButton then InputSize.Large else InputSize.Medium,
		onActivated = props.onActivated,
		LayoutOrder = props.LayoutOrder,
		testId = isPlayButton and "--moments-feed-mute-toggle" or "--moments-feed-mute-toggle-under-more",
	})
	if not isPlayButton then
		return button
	end

	return React.createElement(
		View,
		{ tag = "auto-xy radius-circle bg-over-media-0" },
		{ Button = button }
	)
end

return FeedMuteToggleView