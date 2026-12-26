local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Knob = require(Foundation.Components.Knob)
local Types = require(Foundation.Components.Types)
local blendTransparencies = require(Foundation.Utility.blendTransparencies)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local InputSize = require(Foundation.Enums.InputSize)

local PresentationContext = require(Foundation.Providers.Style.PresentationContext)

local useSliderVariants = require(script.Parent.useSliderVariants)

local value = { colorNamespace = ColorNamespace.Inverse }

local function SliderKnob(props)
	local style = React.useMemo(function()
		if not props.isVisible then
			return { Color3 = props.variant.style.Color3, Transparency = 1 }
		elseif props.isDragging then
			return props.variant.dragStyle
		end
		return props.variant.style
	end, { props.variant.style, props.variant.dragStyle, props.isVisible, props.isDragging })

	local stroke = React.useMemo(function()
		if not props.variant.stroke then
			return nil
		end
		return {
			Color = props.variant.stroke.Color,
			Thickness = props.variant.stroke.Thickness,
			Transparency = blendTransparencies(
				if typeof(props.variant.stroke.Transparency) == "number" then props.variant.stroke.Transparency else nil,
				if props.isVisible then 0 else 1
			),
		}
	end, { props.variant.stroke, props.isVisible })

	return React.createElement(PresentationContext.Provider, { value = value }, {
		Knob = React.createElement(Knob, {
			size = props.size,
			style = style,
			stroke = stroke,
			hasShadow = props.variant.hasShadow,
			testId = props.testId,
		}),
	})
end

return SliderKnob