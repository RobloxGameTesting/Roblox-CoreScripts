local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local BackgroundStyleContext = require(Foundation.Providers.Style.BackgroundStyleContext)
local Icon = require(Foundation.Components.Icon)
local InputSize = require(Foundation.Enums.InputSize)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useBackgroundStyle = BackgroundStyleContext.useBackgroundStyle
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local useScrimVariants = require(script.Parent.useScrimVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local v = {
	easingStyle = Tokens.defaultTokens.Ease.StandardOut,
	duration = Tokens.defaultTokens.Time.Time_200,
}

local function lerpNumberSequence(sequence, sequence2, p: number): NumberSequence
	local keypoints = sequence.Keypoints
	local sequenceKeypoints = sequence2.Keypoints
	local numberSequenceKeypoints = {}
	for k, keypoint in keypoints do
		local keypoint2 = sequenceKeypoints[k]
		numberSequenceKeypoints[k] = NumberSequenceKeypoint.new(
			keypoint.Time + (keypoint2.Time - keypoint.Time) * p,
			keypoint.Value + (keypoint2.Value - keypoint.Value) * p
		)
	end
	return NumberSequence.new(numberSequenceKeypoints)
end

local function Scrim(props)
	local tokens = useTokens()
	local backgroundStyle = useBackgroundStyle()
	local scrimVariants = useScrimVariants(tokens, props.alignment, props.preferredInput)

	local isRight = props.alignment == Enum.HorizontalAlignment.Right
	local isTouch = props.preferredInput == Enum.PreferredInput.Touch
		or props.preferredInput == Enum.PreferredInput.Gamepad

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(if props.isHovered then 1 else 0)
	React.useEffect(function()
		fn(ReactOtter.ease(if props.isHovered then 1 else 0, v))
	end, { props.isHovered })

	local position = animatedBinding:map(function(value): UDim2
		if isTouch then
			return UDim2.fromScale(0.5, 0.5)
		end

		local sign = if isRight then 1 else -1
		return UDim2.fromScale(0.5 + sign * (1 - value), 0.5)
	end)

	local size = props.rowHeight:map(function(value: number)
		return UDim2.new(0, value + scrimVariants.fade, 1, 0)
	end)

	local transparency = animatedBinding:map(function(value)
		if isTouch then
			return scrimVariants.hoverGradient
		end
		return lerpNumberSequence(scrimVariants.gradient, scrimVariants.hoverGradient, value)
	end)

	local groupTransparency, fn2 = ReactOtter.useAnimatedBinding(if props.isVisible then 0 else 1)
	React.useEffect(function()
		fn2(ReactOtter.ease(if props.isVisible then 0 else 1, v))
	end, { props.isVisible })

	return React.createElement(
		View,
		withCommonProps(props, {
			Size = size,
			GroupTransparency = groupTransparency,
		}),
		{
			Scrim = React.createElement(View, {
				tag = "size-full",
				backgroundStyle = backgroundStyle,
				onActivated = props.onActivated,
				stateLayer = { affordance = StateLayerAffordance.None },
				onStateChanged = props.onStateChanged,
				isDisabled = not props.isVisible,
				selection = { Selectable = false },
				testId = `{props.testId}--button`,
			}, {
				Gradient = React.createElement("UIGradient", { Transparency = transparency }),

				DirectionIcon = React.createElement(View, {
					tag = scrimVariants.iconAlignmentTag,
					Size = UDim2.fromScale(0, 1),
					aspectRatio = {
						AspectRatio = 1,
						AspectType = Enum.AspectType.ScaleWithParentSize,
						DominantAxis = Enum.DominantAxis.Height,
					},
					ZIndex = 2,
				}, {
					Icon = React.createElement(Icon, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = position,
						size = props.size,
						name = scrimVariants.directionIcon,
						testId = `{props.testId}--direction-indicator`,
					}),
				}),
			}),
		}
	)
end

return Scrim