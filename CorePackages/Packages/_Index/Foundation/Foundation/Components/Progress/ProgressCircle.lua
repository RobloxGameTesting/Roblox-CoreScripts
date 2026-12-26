local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local constants = require(script.Parent.constants)
local Image = require(Foundation.Components.Image)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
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

local v = { size = ProgressSize.Medium }

local function getRotationFromProgress(p: number?, side): number -- 1 equivalent call inferred from this helper
	local min = if side == Enum.HorizontalAlignment.Left then 180 else 0
	local max = if side == Enum.HorizontalAlignment.Left then 360 else 180
	return if p == nil then 0 else math.clamp(p * 360, min, max)
end

local function getLabelFromProgress(p: number?): string
	return p == nil and "0%" or `{math.floor(p * 100)}%`
end

local function getCapAngleFromProgress(value: number?): number
	return math.clamp(value or 0, 0, 1) * 360
end

local function hasVisibleArc(value: number?): boolean
	return (value or 0) > 0
end

local function ArcCap(props)
	local tokens = useTokens()

	return React.createElement(View, {
		Size = UDim2.fromScale(1, 1),
		Rotation = props.angle,
		Visible = props.isVisible,
		ZIndex = 2,
		testId = props.testId,
	}, {
		Cap = React.createElement(View, {
			Position = UDim2.fromScale(0.5, 5 / 116),
			Size = UDim2.fromScale(5 / 58, 5 / 58),
			backgroundStyle = tokens.Color.Content.Emphasis,
			tag = "anchor-center-center radius-circle",
			ZIndex = 2,
		}),
	})
end

local function ArcCaps(props)
	local isVisible = mapBindable(props.progress, hasVisibleArc)

	return React.createElement(React.Fragment, {}, {
		StartCap = React.createElement(ArcCap, {
			angle = 0,
			isVisible = isVisible,
			testId = `{props.testId}--start-cap`,
		}),
		EndCap = React.createElement(ArcCap, {
			angle = mapBindable(props.progress, getCapAngleFromProgress),
			isVisible = isVisible,
			testId = `{props.testId}--end-cap`,
		}),
	})
end

local function ProgressGradient(props)
	local side = props.side
	local isIndeterminate = props.isIndeterminate
	local progress = props.progress
	local pulse = props.pulse

	local tokens = useTokens()
	local preferences = usePreferences()

	local numberSequence = React.useMemo(function(): NumberSequence
		local transparency = tokens.Color.Content.Emphasis.Transparency
		local transparency2 = if isIndeterminate then 1 else tokens.Color.Shift.Shift_200.Transparency

		return NumberSequence.new({
			NumberSequenceKeypoint.new(0, transparency),
			NumberSequenceKeypoint.new(0.4999, transparency),
			NumberSequenceKeypoint.new(0.5, transparency2),
			NumberSequenceKeypoint.new(1, transparency2),
		})
	end, { tokens, isIndeterminate })

	local colorSequence = React.useMemo(function()
		return ColorSequence.new({
			ColorSequenceKeypoint.new(0, tokens.Color.Content.Emphasis.Color3),
			ColorSequenceKeypoint.new(0.4999, tokens.Color.Content.Emphasis.Color3),
			ColorSequenceKeypoint.new(0.5, tokens.Color.Shift.Shift_200.Color3),
			ColorSequenceKeypoint.new(1, tokens.Color.Shift.Shift_200.Color3),
		})
	end, { tokens })

	if isIndeterminate and preferences.reducedMotion and pulse then
		return React.createElement("UIGradient", {
			Transparency = pulse:map(function(value: number)
				return NumberSequence.new(
					math.lerp(
						tokens.Color.Content.Emphasis.Transparency,
						tokens.Color.Shift.Shift_200.Transparency,
						value
					)
				)
			end),

			Color = pulse:map(function(alpha: number)
				return ColorSequence.new(
					tokens.Color.Content.Emphasis.Color3:Lerp(tokens.Color.Shift.Shift_200.Color3, alpha)
				)
			end),
			Rotation = if side == Enum.HorizontalAlignment.Left then 0 else 180,
		})
	end
	return (React.createElement("UIGradient", {
		Transparency = numberSequence,
		Color = colorSequence,
		Rotation = mapBindable(progress, function(p: number?)
			return getRotationFromProgress(p, side) -- inferred equivalent call
		end),
	}))
end

local function ProgressRing(props)
	return React.createElement(React.Fragment, {}, {
		LeftGradient = React.createElement(View, {
			Size = UDim2.fromScale(0.5, 1),
			tag = "position-top-left clip",
			testId = `{props.testId}--left-gradient`,
		}, {
			Image = React.createElement(Image, {
				Image = "rbxasset://textures/ui/Controls/RadialFill.png",
				Size = UDim2.fromScale(2, 1),
				tag = "position-top-left content-emphasis",
			}, {
				Gradient = React.createElement(ProgressGradient, {
					side = Enum.HorizontalAlignment.Left,
					isIndeterminate = props.isIndeterminate,
					progress = props.progress,
					pulse = props.pulse,
				}),
			}),
		}),
		RightGradient = React.createElement(View, {
			Size = UDim2.fromScale(0.5, 1),
			tag = "position-top-center clip",
			testId = `{props.testId}--right-gradient`,
		}, {
			Image = React.createElement(Image, {
				Image = "rbxasset://textures/ui/Controls/RadialFill.png",
				Size = UDim2.fromScale(2, 1),
				Position = UDim2.fromScale(-1, 0),
				tag = "content-emphasis",
			}, {
				Gradient = React.createElement(ProgressGradient, {
					side = Enum.HorizontalAlignment.Right,
					isIndeterminate = props.isIndeterminate,
					progress = props.progress,
					pulse = props.pulse,
				}),
			}),
		}),
		Caps = if props.hasCaps
			then React.createElement(ArcCaps, {
				progress = props.progress,
				testId = props.testId,
			})
			else nil,
	})
end

local function SpinningRing(props)
	return React.createElement(View, {
		Size = props.size,
		Rotation = props.rotation,
		testId = `{props.testId}--indeterminate-container`,
	}, {
		Ring = React.createElement(ProgressRing, {
			progress = 0.8,
			isIndeterminate = true,
			hasCaps = props.hasCaps,
			testId = props.testId,
		}),
	})
end

local function ProgressCircle(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local preferences = usePreferences()
	local progressVariants = useProgressVariants(tokens, result.size)
	local progress, isIndeterminate = useProgressBinding(result.value)
	local rotation = useRotation(1)
	local pulse = usePulseBinding(1 / constants.INDETERMINATE_SHIMMER_SPEED)

	local udim = UDim2.fromOffset(progressVariants.circle.size, progressVariants.circle.size)

	if isIndeterminate and not preferences.reducedMotion then
		return React.createElement(
			View,
			withCommonProps(result, {
				tag = "auto-xy",
				ref = result.ref,
			}),
			{
				IndeterminateContainer = React.createElement(SpinningRing, {
					size = udim,
					rotation = rotation,
					hasCaps = true,
					testId = result.testId,
				}),
			}
		)
	end
	return React.createElement(
		View,
		withCommonProps(result, {
			Size = udim,
			ref = result.ref,
		}),
		{
			Ring = React.createElement(ProgressRing, {
				progress = progress,
				isIndeterminate = isIndeterminate,
				pulse = pulse,
				hasCaps = not isIndeterminate,
				testId = result.testId,
			}),
			ProgressLabel = if progressVariants.circle.labelFont and not isIndeterminate
				then React.createElement(Text, {
					Text = mapBindable(progress, getLabelFromProgress),
					fontStyle = progressVariants.circle.labelFont,
					tag = "position-center-center anchor-center-center",
					testId = `{result.testId}--label`,
				})
				else nil,
		}
	)
end

return ProgressCircle