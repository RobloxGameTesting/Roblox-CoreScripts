local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Icon = require(Foundation.Components.Icon)
local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local DataSliderAccessoryPlacement = require(Foundation.Enums.DataSliderAccessoryPlacement)

local getDataSliderAccessoryForm = require(script.Parent.getDataSliderAccessoryForm)

local useDataSliderAccessoryVariants = require(script.Parent.useDataSliderAccessoryVariants)

local function DataSliderAccessory(props)
	local tokens = useTokens()
	local dataSliderAccessoryVariants = useDataSliderAccessoryVariants(tokens, props.placement, props.position)
	local icon = if props.form == "Icon" or props.text == nil then props.icon else nil

	return React.createElement(View, {
		tag = dataSliderAccessoryVariants.container.tag,
		GroupTransparency = if props.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Icon = if icon
			then React.createElement(Icon, {
				name = icon,
				variant = props.iconVariant,
				LayoutOrder = 1,
				testId = `{props.testId}--icon`,
			})
			else nil,

		Text = if icon == nil and props.text
			then React.createElement(Text, {
				Text = props.text,
				tag = dataSliderAccessoryVariants.text.tag,
				LayoutOrder = 2,
				testId = `{props.testId}--text`,
			})
			else nil,
	})
end

return DataSliderAccessory