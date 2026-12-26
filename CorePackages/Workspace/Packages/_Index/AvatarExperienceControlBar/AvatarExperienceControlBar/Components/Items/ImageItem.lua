local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local usePulseAnimationBinding = require(parent.AvatarExperienceCommon).Hooks.usePulseAnimationBinding

local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)
local useHoverBinding = require(AvatarExperienceControlBar.Hooks.useHoverBinding)

local function ImageItem(props, ref)
	local semanticTokens = useSemanticTokens()
	local hoverBinding, onStateChanged = useHoverBinding()
	local ref2 = React.useRef(nil)

	local size = if props.size then props.size else semanticTokens.defaultIconContainerSize
	local pulseAnimationBinding = usePulseAnimationBinding(props.enableFocusAnimation)

	return React.createElement(Foundation.View, {
		tag = "auto-xy radius-circle",
		ref = ref,
		LayoutOrder = props.LayoutOrder,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		onStateChanged = onStateChanged,
		onActivated = props.onActivated,
		disabled = props.disabled,
		Visible = props.Visible,
	}, {
		Thumbnail = React.createElement(Foundation.Image, {
			Image = props.thumbnailUrl,
			Size = UDim2.fromOffset(size, size),
			tag = "radius-circle",
			backgroundStyle = hoverBinding:map(function(value)
				if value then
					return semanticTokens.hoverThumbnailBackgroundStyle
				end
				return semanticTokens.thumbnailBackgroundStyle
			end),
		}),
		Indicator = if not props.hideIndicator
			then React.createElement(
				Foundation.View,
				{
					tag = "auto-xy position-bottom-right anchor-bottom-right bg-surface-300 radius-circle size-400-400",
					ZIndex = 2,
				},
				{
					IndicatorImage = React.createElement(Foundation.Image, {
						Image = "icons/actions/truncationExpand_small",
						imageStyle = semanticTokens.contentForegroundStyle,
						tag = "radius-circle position-center-center anchor-center-center size-250-250",
					}),
				}
			)
			else nil,

		UIStroke = if props.enableFocusAnimation
			then React.createElement("UIStroke", {
				Color = semanticTokens.imageBorderFocusStyle,
				Thickness = pulseAnimationBinding:map(function(value)
					return value.thickness
				end),
				Transparency = pulseAnimationBinding:map(function(value)
					return value.transparency
				end),
				ref = ref2,
			})
			else nil,
	})
end

return React.forwardRef(ImageItem)