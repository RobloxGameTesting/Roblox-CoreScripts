local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)

local Image = require(Foundation.Components.Image)
local Knob = require(Foundation.Components.Knob)
local Slider = require(Foundation.Components.Slider)
local View = require(Foundation.Components.View)

local ColorSliderType = require(Foundation.Enums.ColorSliderType)
local InputSize = require(Foundation.Enums.InputSize)
local SliderVariant = require(Foundation.Enums.SliderVariant)
local Visibility = require(Foundation.Enums.Visibility)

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

local function createAlphaGradient(color): ColorSequence
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, color), ColorSequenceKeypoint.new(1, color) })
end

local v = {
	sliderType = ColorSliderType.Hue,

	baseColor = React.createBinding(Color3.new(1, 1, 1)),
}

local function ColorSlider(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local sliderType = result.sliderType
	local value = result.value
	local onValueChanged = result.onValueChanged

	local color
	if sliderType == ColorSliderType.Hue then
		color = colorSequence
	else
		color = result.baseColor:map(createAlphaGradient)
	end

	local style, numberSequence
	if sliderType == ColorSliderType.Hue then
		style = value:map(function(hue)
			return {
				Color3 = Color3.fromHSV(hue, 1, 1),
				Transparency = 0,
			}
		end)
	elseif sliderType == ColorSliderType.Alpha then
		numberSequence = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
		style = React.joinBindings({ baseColor = result.baseColor, value = value }):map(function(value)
			return {
				Color3 = value.baseColor,
				Transparency = 1 - value.value,
			}
		end)
	end

	local isAlpha = sliderType == ColorSliderType.Alpha

	local slider = React.createElement(Slider, {
		value = value,
		onValueChanged = onValueChanged,
		onDragStarted = result.onDragStarted,
		onDragEnded = result.onDragEnded,
		size = InputSize.Medium,
		variant = SliderVariant.Utility,
		isContained = true,
		width = UDim.new(1, 0),
		knobVisibility = Visibility.Always,
		knob = React.createElement(Knob, {
			size = InputSize.Small,
			style = style,
			stroke = {
				Color = tokens.Color.System.Contrast.Color3,
				Thickness = tokens.Stroke.Thicker,
				Transparency = tokens.Color.System.Contrast.Transparency,
			},
			hasShadow = true,
		}),
	})

	if isAlpha then
		return React.createElement(
			View,
			withCommonProps(result, { tag = "size-full-300" }),
			{
				Background = React.createElement(
					View,
					{
						tag = "size-full stroke-standard stroke-emphasis radius-circle",
						ClipsDescendants = true,
						ZIndex = 1,
					},
					{
						Checkerboard = React.createElement(Image, {
							Image = "component_assets/checkerboard_12",
							ScaleType = Enum.ScaleType.Tile,
							TileSize = UDim2.fromOffset(tokens.Size.Size_300, tokens.Size.Size_300),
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
								Color = color,
								Transparency = numberSequence,
							}),
						}),
					}
				),

				SliderContainer = React.createElement(
					View,
					{ tag = "row align-y-center size-full", ZIndex = 2 },
					{ Slider = slider }
				),
			}
		)
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = "row align-y-center size-full-300 stroke-standard stroke-emphasis radius-circle",
			backgroundStyle = tokens.Color.Extended.White.White_100,
		}),
		{
			Gradient = React.createElement("UIGradient", { Color = color }),

			Slider = slider,
		}
	)
end

return ColorSlider