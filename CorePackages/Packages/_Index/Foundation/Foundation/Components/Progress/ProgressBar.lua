local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local constants = require(script.Parent.constants)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local mapBindable = require(Foundation.Utility.mapBindable)
local usePreferences = require(Foundation.Providers.Preferences.usePreferences)
local useProgressBinding = require(script.Parent.useProgressBinding)
local useProgressVariants = require(script.Parent.useProgressVariants)
local usePulseBinding = require(Foundation.Utility.usePulseBinding)
local useRotation = require(Foundation.Utility.useRotation)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ProgressShape = require(Foundation.Enums.ProgressShape)

local ProgressSize = require(Foundation.Enums.ProgressSize)

local function getFillSizeFromProgress(value: number?): UDim2
	return UDim2.fromScale(value or 0, 1)
end

local function getIndeterminateShimmerTransparency(
	p: number,
	reducedMotion: boolean,
	emphasisTransparency: number
): NumberSequence
	if reducedMotion then
		return NumberSequence.new(p)
	end

	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 1),
		NumberSequenceKeypoint.new(0.5, emphasisTransparency),
		NumberSequenceKeypoint.new(0.8, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
end

local function getIndeterminateShimmerOffset(p: number, reducedMotion: boolean): Vector2
	if reducedMotion then
		return Vector2.new(0, 0)
	end

	return Vector2.new(p * constants.INDETERMINATE_SHIMMER_SPEED % 360 / 360 * 2 - 1, 0)
end

local function ProgressBarIndeterminateGradient(props)
	local rotation = useRotation(1)
	local pulseBinding = usePulseBinding(1 / constants.INDETERMINATE_SHIMMER_SPEED)

	return React.createElement("UIGradient", {
		Color = ColorSequence.new(props.emphasisColor3),
		Transparency = pulseBinding:map(function(value: number)
			return getIndeterminateShimmerTransparency(value, props.reducedMotion, props.emphasisTransparency)
		end),
		Offset = rotation:map(function(value: number)
			return getIndeterminateShimmerOffset(value, props.reducedMotion)
		end),
		[React.Tag] = getTestIdTag(props.testId),
	})
end

local v = {
	size = ProgressSize.Medium,
	width = UDim.new(1, 0),
	showLabel = false,
	minValueLabel = "0",
	maxValueLabel = "100",
}

local function ProgressBar(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local preferences = usePreferences()
	local progressVariants = useProgressVariants(
		tokens,
		if result.size == ProgressSize.Small then ProgressSize.Small else ProgressSize.Medium
	)
	local progressBinding, v2 = useProgressBinding(result.value)

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = "col gap-xsmall size-full-0 auto-y",
			Size = UDim2.new(result.width, UDim.new(0, 0)),
			ref = result.ref,
		}),
		{
			Track = React.createElement(View, {
				Size = UDim2.new(UDim.new(1, 0), UDim.new(0, progressVariants.bar.height)),
				cornerRadius = UDim.new(0, tokens.Radius.Circle),
				tag = "size-full-0 clip bg-shift-400",
				LayoutOrder = 1,
				testId = `{result.testId}--track`,
			}, {
				Fill = React.createElement(
					View,
					{
						backgroundStyle = tokens.Color.Content.Emphasis,
						cornerRadius = UDim.new(0, tokens.Radius.Circle),
						Size =
							if v2 then UDim2.fromScale(1, 1) else mapBindable(progressBinding, getFillSizeFromProgress),
						tag = v2 and "size-full" or nil,
						testId = `{result.testId}--fill`,
					},
					if v2 then {
						Gradient = React.createElement(ProgressBarIndeterminateGradient, {
							emphasisColor3 = tokens.Color.Content.Emphasis.Color3,
							emphasisTransparency = tokens.Color.Content.Emphasis.Transparency,
							reducedMotion = preferences.reducedMotion,
							testId = `{result.testId}--fill--gradient`,
						}),
					} else nil
				),
			}),

			Labels = if result.showLabel and not v2
				then React.createElement(View, {
					tag = "row size-full-0 auto-y",
					LayoutOrder = 2,
					testId = `{result.testId}--labels`,
				}, {
					MinValue = React.createElement(Text, {
						Text = result.minValueLabel,
						tag = "fill auto-xy text-label-medium text-align-x-left content-default",
						LayoutOrder = 1,
						testId = `{result.testId}--label-min`,
					}),
					MaxValue = React.createElement(Text, {
						Text = result.maxValueLabel,
						tag = "fill auto-xy text-label-medium text-align-x-right content-default",
						LayoutOrder = 2,
						testId = `{result.testId}--label-max`,
					}),
				})
				else nil,
		}
	)
end

return ProgressBar