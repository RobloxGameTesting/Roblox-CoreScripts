local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local FFlagMomentsCommentHeartReactions = require(Moments.Flags.FFlagMomentsCommentHeartReactions)
local FFlagMomentsCommentRowRedesign = require(Moments.Flags.FFlagMomentsCommentRowRedesign)
local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)
local FFlagMomentsUseSharedReactions = require(Moments.Flags.FFlagMomentsUseSharedReactions)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local reaction =
	if FFlagMomentsUseSharedReactions then require(parent.Reactions.Reaction) else MomentsCommon.Components.Reaction
local ReactionAssets = MomentsCommon.Components.ReactionAssets
local ReactionSize = MomentsCommon.Enums.ReactionSize
local ReactionType = MomentsCommon.Enums.ReactionType

local v = { Color3 = Color3.new(1, 1, 1), Transparency = 0 }

local v2 = { frequency = 5, dampingRatio = 0.5 }
local v3 = {
	frequency = 6,
	dampingRatio = 1,
}

local function CommentReactionButton(props)
	local tokens = useTokens()
	local testId = `moments-comment-reaction-button-{props.commentId}`

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(if props.isReactionSelected then 1 else 0)
	local ref = React.useRef({ commentId = props.commentId, isReactionSelected = props.isReactionSelected })
	React.useLayoutEffect(function()
		local current = ref.current
		ref.current = { commentId = props.commentId, isReactionSelected = props.isReactionSelected }
		local v = if props.isReactionSelected then 1 else 0

		if current.commentId ~= props.commentId then
			fn((ReactOtter.instant(v)))
		elseif current.isReactionSelected ~= props.isReactionSelected then
			fn(ReactOtter.spring(v, if props.isReactionSelected then v2 else v3))
		end
	end, { props.commentId, props.isReactionSelected })

	local v4 = if FFlagMomentsCommentRowRedesign then tokens.Color.Content.Emphasis else tokens.Color.Content.Default
	local style = animatedBinding:map(function(value: number)
		return getColorStyleWithTransparency(v4, math.clamp(value, 0, 1))
	end)
	local scale = animatedBinding:map(function(value: number)
		return math.lerp(1, 0.6, math.clamp(value, 0, 1))
	end)
	local imageStyle = animatedBinding:map(function(value: number)
		return getColorStyleWithTransparency(v, 1 - math.clamp(value, 0, 1))
	end)

	local v5
	if FFlagMomentsCommentRowRedesign then
		v5 = tokens.Size.Size_400 / ReactionAssets.getSizePixels(ReactionSize.XSmall)
	else
		v5 = 1
	end

	if FFlagMomentsUseSharedReactions and FFlagMomentsCommentRowRedesign then
		v5 = tokens.Size.Size_400 / tokens.Size.Size_500
	end
	local animatedBindingScale = animatedBinding:map(function(value: number)
		return math.lerp(0.6, 1, value) * v5
	end)

	local small = tokens.Padding.Small
	local rightInset = props.rightInset or small

	local v6
	if FFlagMomentsCommentRowRedesign then
		v6 = small - (tokens.Size.Size_600 - tokens.Size.Size_400) / 2
	else
		v6 = small
	end

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, tokens.Radius.Medium),
			offset = 0,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens })

	return React.createElement(View, {
		tag = {
			["size-0-600 auto-x"] = FFlagMomentsCommentRowRedesign,
			["auto-xy"] = not FFlagMomentsCommentRowRedesign,
		},
		LayoutOrder = props.LayoutOrder,
		testId = `moments-comment-reaction-{props.commentId}`,
	}, {
		PaddedContent = React.createElement(View, {
			tag = "auto-xy",
			AnchorPoint = if FFlagMomentsCommentRowRedesign then Vector2.new(0, 0.5) else nil,
			Position = if FFlagMomentsCommentRowRedesign then UDim2.new(0, 0, 0.5, -1) else nil,
			padding = {
				right = UDim.new(0, rightInset),
				bottom = if FFlagMomentsCommentRowRedesign then nil else UDim.new(0, small),
			},
		}, {
			Content = React.createElement(View, {
				tag = "row align-y-center gap-xsmall auto-xy",
				testId = `moments-comment-reaction-content-{props.commentId}`,
				GroupTransparency = if props.isReactionDisabled then 0.5 else nil,
			}, {
				IconSlot = React.createElement(View, {
					tag = {
						["size-400-400"] = FFlagMomentsCommentRowRedesign,
						["size-500-500"] = not FFlagMomentsCommentRowRedesign,
					},
					LayoutOrder = 1,
					testId = `moments-comment-reaction-icon-slot-{props.commentId}`,
				}, {
					Thumb = React.createElement(View, {
						tag = "position-center-center anchor-center-center size-full",
						scale = scale,
					}, {
						Icon = React.createElement(Icon, {
							name = if FFlagMomentsCommentHeartReactions
								then BuilderIcons.Icon.Heart
								else BuilderIcons.Icon.ThumbUp,
							size = if FFlagMomentsCommentRowRedesign then IconSize.Small else IconSize.Medium,
							style = style,
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromScale(0.5, 0.5),
							testId = `{testId}--icon`,
						}),
					}),
					Reacted = React.createElement(reaction, {
						reactionType =
							if FFlagMomentsCommentHeartReactions then ReactionType.Heart else ReactionType.ThumbsUp,
						size = ReactionSize.XSmall,
						imageStyle = imageStyle,
						scale = animatedBindingScale,
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						testId = `{testId}--image`,
					}),
				}),
				Count = if props.isReactionCountHidden
					then nil
					else React.createElement(Text, {
						tag = {
							["auto-xy"] = true,
							["text-label-small content-emphasis"] = FFlagMomentsCommentRowRedesign,
							["text-title-small content-emphasis"] = not FFlagMomentsCommentRowRedesign
								and props.isReactionSelected,
							["text-body-small content-default"] = not FFlagMomentsCommentRowRedesign
								and not props.isReactionSelected,
						},
						Text = props.reactionCountLabel,
						testId = `moments-comment-reaction-count-{props.commentId}`,
						LayoutOrder = 2,
					}),
			}),
		}),
		HitArea = React.createElement(View, {
			tag = "radius-medium",
			Position = UDim2.fromOffset(-small, -v6),
			Size =
				if FFlagMomentsCommentRowRedesign then UDim2.new(1, small, 1, 2 * v6) else UDim2.new(1, small, 1, small),
			ZIndex = 2,
			cursor = cursor,
			isDisabled = props.isReactionDisabled,
			onActivated = if props.isReactionDisabled then nil else props.onReactionActivated,
			selection = {
				Selectable = not props.isReactionDisabled,
			},
			testId = testId,
		}),
	})
end

return React.memo(CommentReactionButton)