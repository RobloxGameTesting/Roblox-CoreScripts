local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local useTokens = Foundation.Hooks.useTokens
local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local function MomentSearchTileView(props)
	local tokens = useTokens()
	local white_100 = tokens.Color.Extended.White.White_100
	local hasReactionText = props.reactionText ~= nil

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		onActivated = props.onActivated,
		tag = "size-full radius-small clip",
		testId = `--moments-search-tile-{props.id}`,
	}, {
		Media = React.createElement(MomentsCommon.Media.MomentMediaTile, {
			mediaItem = props.mediaItem,
			isActive = false,
		}),
		BottomGradient = if hasReactionText
			then React.createElement(GradientBackdrop, {
				anchorPoint = Vector2.new(0, 1),
				color3 = tokens.Color.Common.Scrim.Color3,
				position = UDim2.fromScale(0, 1),
				rotation = -90,
				size = UDim2.fromScale(1, 0.5),
				startingTransparency = 0,
				zIndex = 2,
			})
			else nil,

		Reactions = if hasReactionText
			then React.createElement(
				View,
				{
					tag = "row align-y-center gap-xxsmall position-bottom-right anchor-bottom-right auto-xy padding-small",
					ZIndex = 3,
				},
				{
					Icon = React.createElement(Icon, {
						LayoutOrder = 1,
						name = BuilderIcons.Icon.ThumbUp,
						variant = BuilderIcons.IconVariant.Filled,
						size = Foundation.Enums.IconSize.XSmall,
						style = white_100,
					}),
					Count = React.createElement(Text, {
						LayoutOrder = 2,
						Text = props.reactionText,
						textStyle = white_100,
						tag = "auto-xy text-body-small",
					}),
				}
			)
			else nil,
	})
end

return MomentSearchTileView