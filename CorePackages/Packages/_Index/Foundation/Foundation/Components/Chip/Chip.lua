local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local BuilderIcons = require(parent.BuilderIcons)
local IconVariant = BuilderIcons.IconVariant

local Constants = require(Foundation.Constants)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Accessory = require(script.Parent.Accessory)

local IconPosition = require(Foundation.Enums.IconPosition)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local StateLayerMode = require(Foundation.Enums.StateLayerMode)

local CursorType = require(Foundation.Enums.CursorType)

local ChipSize = require(Foundation.Enums.ChipSize)

local ChipVariant = require(Foundation.Enums.ChipVariant)

local useChipVariants = require(script.Parent.useChipVariants)

local v = {
	isChecked = false,
	Selectable = true,
	isDisabled = false,
	size = ChipSize.Medium,
	variant = ChipVariant.Standard,
	testId = "--foundation-chip",
}

local function Chip(p, ref)
	local result = withDefaults(p, v)

	local tokens = useTokens()
	local config, config2 = React.useMemo(function()
		local v = result.leading
		local trailing = result.trailing

		if result.icon ~= nil then
			if typeof(result.icon) == "string" then
				v = { iconName = result.icon }
			else
				local v2 = { iconName = result.icon.name }
				if result.icon.position == IconPosition.Left then
					v = v2
				else
					trailing = v2
				end
			end
		end

		if typeof(v) == "table" and v.isCircular then
			v.iconVariant = IconVariant.Filled
		end
		if typeof(trailing) == "table" and trailing.isCircular then
			trailing.iconVariant = IconVariant.Filled
		end

		return v, trailing
	end, { result.leading, result.icon, result.trailing })

	local flag = result.text ~= nil and result.text ~= ""
	local isIconOnly = not flag and (config == nil) ~= (config2 == nil)

	local chipVariants = useChipVariants(
		tokens,
		result.size,
		result.variant,
		result.isChecked,
		config ~= nil,
		config2 ~= nil
	)
	local thicker = math.floor(tokens.Stroke.Thicker)

	local value = React.useMemo(function()
		return {
			colorNamespace = if result.isChecked then ColorNamespace.Inverse else ColorNamespace.Color,
			isIconSize = true,
		}
	end, { result.isChecked })

	return React.createElement(
		View,
		withCommonProps(result, {
			isDisabled = result.isDisabled,
			selection = {
				Selectable = not result.isDisabled and result.Selectable,
				NextSelectionUp = result.NextSelectionUp,
				NextSelectionDown = result.NextSelectionDown,
				NextSelectionLeft = result.NextSelectionLeft,
				NextSelectionRight = result.NextSelectionRight,
			},
			onActivated = result.onActivated,
			stateLayer = if result.isChecked then { mode = StateLayerMode.Inverse } else nil,

			backgroundStyle = chipVariants.chip.backgroundStyle,
			padding = chipVariants.chip.padding,
			cursor = {
				radius = UDim.new(0, tokens.Radius.Circle),
				offset = thicker * 2,
				borderWidth = thicker,
			},
			tag = chipVariants.chip.tag,
			ref = ref,
			GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else 0,
		}),
		React.createElement(PresentationContext.Provider, { value = value }, {
			Leading = if config
				then React.createElement(Accessory, {
					isLeading = true,
					config = config,
					size = result.size,
					chipBackgroundStyle = chipVariants.chip.backgroundStyle,
					contentStyle = chipVariants.text.contentStyle,
					isDisabled = result.isDisabled,
					isIconOnly = isIconOnly,
					testId = `{result.testId}--leading-accessory`,
				})
				else nil,

			Text = if flag
				then React.createElement(Text, {
					Text = result.text,
					textStyle = chipVariants.text.contentStyle,
					LayoutOrder = 2,
					tag = chipVariants.text.tag,
					padding = chipVariants.text.padding,
					testId = `{result.testId}--text`,
				})
				else nil,

			Trailing = if config2
				then React.createElement(Accessory, {
					isLeading = false,
					config = config2,
					size = result.size,
					chipBackgroundStyle = chipVariants.chip.backgroundStyle,
					contentStyle = chipVariants.text.contentStyle,
					isDisabled = result.isDisabled,
					isIconOnly = isIconOnly,
					testId = `{result.testId}--trailing-accessory`,
				})
				else nil,
		})
	)
end

return React.memo(React.forwardRef(Chip))