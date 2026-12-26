local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Dash = require(parent.Dash)
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local Components = Foundation.Components
local Constants = require(Foundation.Constants)
local Icon = require(Components.Icon)
local Types = require(Components.Types)
local View = require(Components.View)

local blendTransparencies = require(Foundation.Utility.blendTransparencies)
local mapBindable = require(Foundation.Utility.mapBindable)
local useBindable = require(Foundation.Utility.useBindable)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useKnobVariants = require(script.Parent.useKnobVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local usePresentationContext = require(Foundation.Providers.Style.PresentationContext).usePresentationContext
local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local InputSize = require(Foundation.Enums.InputSize)

local v = {
	size = InputSize.Medium,
	hasShadow = true,
	isDisabled = false,
	testId = "--foundation-knob",
}

local function Knob(p)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local presentationContext = usePresentationContext()
	local knobVariants = useKnobVariants(
		tokens,
		result.size,
		presentationContext and presentationContext.colorNamespace == ColorNamespace.Inverse
	)
	local style = result.style or knobVariants.knob.style
	local groupTransparency = mapBindable(style, function(p)
		return p.Transparency or 0
	end)

	local bindable = useBindable(if result.stroke then result.stroke.Transparency else nil)
	local bindable2 = useBindable(style)
	local bindable3 = useBindable(knobVariants.knob.style)

	local size = React.useMemo(function()
		local size = knobVariants.knob.size
		if result.stroke and result.stroke.Thickness then
			if ReactIs.isBinding(result.stroke.Thickness) then
				return result.stroke.Thickness:map(function(value: number)
					return size - UDim2.fromOffset(value * 2, value * 2)
				end)
			end

			local thickness = result.stroke.Thickness
			size -= UDim2.fromOffset(thickness * 2, thickness * 2)
		end

		return size
	end, { knobVariants, result.stroke })

	return React.createElement(
		View,
		withCommonProps(result, {
			Size = knobVariants.knob.size,
			isDisabled = result.isDisabled,
		}),
		{
			Icon = if result.icon
				then React.createElement(
					View,
					{
						tag = knobVariants.knob.tag,
						Size = size,
						ZIndex = 4,
						backgroundStyle = knobVariants.iconContainer.backgroundStyle,
					},
					React.createElement(Icon, {
						name = result.icon.name,
						variant = result.icon.variant,
						style = if result.isDisabled
							then bindable3:map(function(value)
								return {
									Color3 = value.Color3,
									Transparency = blendTransparencies(
										value.Transparency,
										Constants.DISABLED_TRANSPARENCY
									),
								}
							end)
							else knobVariants.knob.style,
						size = knobVariants.knob.iconSize,
						testId = `{result.testId}--icon`,
					})
				)
				else React.createElement(View, {
					tag = knobVariants.knob.tag,
					backgroundStyle = if result.isDisabled
						then bindable2:map(function(value)
							return {
								Color3 = value.Color3,
								Transparency = blendTransparencies(value.Transparency, Constants.DISABLED_TRANSPARENCY),
							}
						end)
						else style,

					Size = size,
					stroke = bindable:map(function(value)
						local stroke = result.stroke

						if result.stroke and value ~= nil and result.isDisabled then
							stroke = Dash.join(stroke, {
								Transparency = blendTransparencies(
									value,
									Constants.DISABLED_TRANSPARENCY
								),
							})
						end

						return stroke
					end)
						:getValue(),
					ZIndex = 4,
					testId = `{result.testId}--circle`,
				}),
			Shadow = if result.hasShadow and not result.isDisabled
				then React.createElement(View, {
					tag = "position-center-center anchor-center-center radius-circle shadow-raised-100",

					GroupTransparency = groupTransparency,
					Size = size,
					Visible = mapBindable(groupTransparency, function(x: number)
						return x < 1
					end),
					ZIndex = 3,
					testId = `{result.testId}--shadow`,
				})
				else nil,
		}
	)
end

return React.memo(Knob)