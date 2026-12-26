local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)
local SizeAnchor = require(script.Parent.SizeAnchor)
local View = require(Foundation.Components.View)
local calculateSliderValueFraction = require(script.Parent.calculateSliderValueFraction)

local useSliderVariants = require(script.Parent.useSliderVariants)

local useSliderThumbs = require(script.Parent.useSliderThumbs)

local function SliderTrack(props)
	return React.createElement(View, {
		tag = props.bar.tag,
		Size = if props.isVertical then UDim2.new(0, props.bar.height, 1, 0) else UDim2.new(1, 0, 0, props.bar.height),
		testId = `{props.testId}--bar`,
	}, {
		Fill = React.createElement(View, {
			tag = props.fill.tag,
			AnchorPoint = if not props.isRange and props.isVertical then Vector2.new(0, 1) else nil,
			Position = if props.isRange
				then props.thumbSpan:map(function(value)
					return value.Position
				end)
				elseif props.isVertical then UDim2.fromScale(0, 1)
				else nil,

			Size = if props.isRange
				then props.thumbSpan:map(function(value)
					return value.Size
				end)
				else props.singleValue:map(function(value: number): UDim2
					local sliderValueFraction = calculateSliderValueFraction(value, props.range)
					if props.isVertical then
						return UDim2.fromScale(1, sliderValueFraction)
					end
					return UDim2.fromScale(sliderValueFraction, 1)
				end),
			testId = `{props.testId}--fill`,
		}, {
			SizeAnchor = if Flags.FoundationSliderAutoSizeFix then React.createElement(SizeAnchor) else nil,
		}),
	})
end

return SliderTrack