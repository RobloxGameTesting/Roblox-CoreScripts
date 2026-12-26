local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)

local Image = require(Foundation.Components.Image)
local InternalSlider = require(Foundation.Components.InternalSlider)
local Knob = require(Foundation.Components.Knob)
local View = require(Foundation.Components.View)

local ColorSliderType = require(Foundation.Enums.ColorSliderType)
local InputSize = require(Foundation.Enums.InputSize)
local Visibility = require(Foundation.Enums.Visibility)

local useBindable = require(Foundation.Utility.useBindable)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.new(1, 0, 0)),
	ColorSequenceKeypoint.new(1 / 6, Color3.new(1, 1, 0)),
	ColorSequenceKeypoint.new(1 / 3, Color3.new(0, 1, 0)),
	ColorSequenceKeypoint.new(0.5, Color3.new(0, 1, 1)),
	ColorSequenceKeypoint.new(2 / 3, Color3.new(0, 0, 1)),
	ColorSequenceKeypoint.new(5 / 6, Color3.new(1, 0, 1)),
	ColorSequenceKeypoint.new(1, Color3.new(1, 0, 0)),
})

local numberSequence = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(1, 0),
})

local function createAlphaGradient(color: Color3): ColorSequence
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, color), ColorSequenceKeypoint.new(1, color) })
end

local v = {
	type = ColorSliderType.Hue,

	baseColor = React.createBinding(Color3.new(1, 1, 1)),
	isDisabled = false,
	testId = "--foundation-color-slider",
}

local function ColorSlider(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local bindable = useBindable(result.value)
	local kind = result.type
	local isAlpha = kind == ColorSliderType.Alpha

	local style = React.useMemo(function()
		if isAlpha then
			return (React.joinBindings({ baseColor = result.baseColor, value = bindable }):map(function(value)
				return {
					Color3 = value.baseColor,
					Transparency = 1 - value.value,
				}
			end))
		end
		return (bindable:map(function(hue: number)
			return {
				Color3 = Color3.fromHSV(hue, 1, 1),
				Transparency = 0,
			}
		end))
	end, { isAlpha, bindable, result.baseColor })

	local thumbs = React.useMemo(function()
		return {
			{
				value = bindable:map(function(value: number)
					return math.clamp(value, 0, 1)
				end),
				testId = `{result.testId}--thumb`,
			},
		}
	end, { bindable, result.testId })

	local onValueChanged = React.useCallback(function(_: number, p: number)
		if result.onValueChanged then
			result.onValueChanged(p)
		end
	end, { result.onValueChanged })

	local renderThumb = React.useCallback(
		function(_: number, _)
			return React.createElement(Knob, {
				size = InputSize.Medium,
				style = style,
				stroke = {
					Color = tokens.Color.System.Contrast.Color3,
					Thickness = tokens.Stroke.Thicker,
					Transparency = tokens.Color.System.Contrast.Transparency,
				},
				hasShadow = true,
				testId = `{result.testId}--knob`,
			})
		end,
		{ style, result.testId, tokens }
	)

	local track
	if isAlpha then
		track = React.createElement(View, {
			tag = "size-full-400 position-center-center anchor-center-center radius-circle",
			ClipsDescendants = true,
			testId = `{result.testId}--track`,
		}, {
			Checkerboard = React.createElement(Image, {
				Image = "component_assets/checkerboard_12",
				ScaleType = Enum.ScaleType.Tile,
				TileSize = UDim2.fromOffset(tokens.Size.Size_400, tokens.Size.Size_400),
				cornerRadius = UDim.new(1, 0),
				tag = "size-full",
				ZIndex = 1,
			}),

			GradientOverlay = React.createElement(View, {
				tag = "size-full",
				backgroundStyle = {
					Color3 = Color3.new(1, 1, 1),
					Transparency = 0,
				},
				cornerRadius = UDim.new(1, 0),
				ZIndex = 2,
			}, {
				Gradient = React.createElement("UIGradient", {
					Color = result.baseColor:map(createAlphaGradient),
					Transparency = numberSequence,
				}),
			}),
		})
	else
		track = React.createElement(View, {
			tag = "size-full-400 position-center-center anchor-center-center radius-circle",
			backgroundStyle = tokens.Color.Extended.White.White_100,
			testId = `{result.testId}--track`,
		}, {
			Gradient = React.createElement("UIGradient", { Color = colorSequence }),
		})
	end

	return React.createElement(
		InternalSlider,
		withCommonProps(result, {
			thumbs = thumbs,
			onValueChanged = onValueChanged,
			renderThumb = renderThumb,
			size = InputSize.Medium,
			isDisabled = result.isDisabled,
			isContained = true,
			knobVisibility = Visibility.Always,
			onDragStarted = result.onDragStarted,
			onDragEnded = result.onDragEnded,
		}),
		{ Track = track }
	)
end

return ColorSlider