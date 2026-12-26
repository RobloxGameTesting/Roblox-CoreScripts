local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Motion = require(parent.Motion)
local useMotion = Motion.useMotion

local Components = Foundation.Components
local Icon = require(Components.Icon)
local Image = require(Components.Image)
local Text = require(Components.Text)
local Types = require(Components.Types)
local View = require(Components.View)

local Constants = require(Foundation.Constants)
local escapeRichText = require(Foundation.Utility.escapeRichText)
local iconMigrationUtils = require(Foundation.Utility.iconMigrationUtils)
local isBuilderOrMigratedIcon = iconMigrationUtils.isBuilderOrMigratedIcon
local normalizeIconName = iconMigrationUtils.normalizeIconName
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useOptionSelectorGroupItemMotionStates = require(script.Parent.useOptionSelectorGroupItemMotionStates)
local useOptionSelectorGroupItemVariants = require(script.Parent.useOptionSelectorGroupItemVariants)

local FillBehavior = require(Foundation.Enums.FillBehavior)

local IconSize = require(Foundation.Enums.IconSize)

local InputSize = require(Foundation.Enums.InputSize)

local OptionSelectorGroupSize = require(Foundation.Enums.OptionSelectorGroupSize)

local Orientation = require(Foundation.Enums.Orientation)

local useOptionSelectorGroup = require(script.Parent.Parent.useOptionSelectorGroup)

local function getTransparency(transparency: number?, transparency2) -- 1 equivalent call inferred from this helper
	return transparency2:map(function(value)
		if transparency ~= nil then
			return transparency + (1 - transparency) * value
		end
		return value
	end)
end

local function getTextStyle(textTransparency, transparency, color: Color3)
	return React.joinBindings({ textTransparency, transparency }):map(function(transparencies)
		return {
			Color3 = color,
			Transparency = transparencies[2],
		}
	end)
end

local function renderIcon(props)
	if not props.icon then
		return nil
	end
	if not isBuilderOrMigratedIcon(props.icon) then
		local iconExtent = props.iconExtent
		return React.createElement(Image, {
			Image = props.icon,
			Size = UDim2.fromOffset(iconExtent, iconExtent),
			imageStyle = props.transparency:map(function(transparency)
				return {
					Color3 = props.contentColor,
					Transparency = transparency,
				}
			end),
			LayoutOrder = props.layoutOrder,
			testId = `{props.testId}--icon`,
		})
	end

	local iconName = normalizeIconName(props.icon)

	local props2 = {
		name = iconName.name,
		size = props.iconSize,
		style = props.transparency:map(function(transparency)
			return {
				Color3 = props.contentColor,
				Transparency = transparency,
			}
		end),
		LayoutOrder = props.layoutOrder,
		testId = `{props.testId}--icon`,
	}
	if iconName.variant then
		props2.variant = iconName.variant
	end

	return React.createElement(Icon, props2)
end

local v = {
	isDisabled = false,
	size = InputSize.Medium,
	width = UDim.new(0, 0),
}

local function OptionSelectorGroupItem(p, ref)
	local result = withDefaults(p, v)
	local optionSelectorGroup = useOptionSelectorGroup()

	local flag = optionSelectorGroup.value == result.value

	local v2
	if optionSelectorGroup.size ~= nil then
		v2 = optionSelectorGroup.size
	elseif result.size == InputSize.Large then
		v2 = OptionSelectorGroupSize.Medium
	else
		v2 = result.size
	end

	local v3
	if optionSelectorGroup.orientation == Orientation.Vertical then
		v3 = Orientation.Horizontal
	else
		v3 = Orientation.Vertical
	end

	local fillBehavior
	if optionSelectorGroup.fillBehavior ~= nil then
		fillBehavior = optionSelectorGroup.fillBehavior
	else
		fillBehavior = result.fillBehavior
	end

	local v4
	if v3 == Orientation.Horizontal then
		v4 = FillBehavior.Fill
	else
		v4 = fillBehavior or FillBehavior.Fit
	end
	local isFit = v3 == Orientation.Vertical and v4 == FillBehavior.Fit
	local udim = if isFit then nil else UDim2.fromScale(1, 0)

	local tokens = useTokens()
	local optionSelectorGroupItemVariants = useOptionSelectorGroupItemVariants(tokens, v2, v3, v4, flag)

	local color3 = optionSelectorGroupItemVariants.content.Color3
	local color3_2
	if optionSelectorGroupItemVariants.supportingContent then
		color3_2 = optionSelectorGroupItemVariants.supportingContent.Color3
	else
		color3_2 = color3
	end

	local stroke = optionSelectorGroupItemVariants.container.stroke

	local optionSelectorGroupItemMotionStates = useOptionSelectorGroupItemMotionStates(
		0,
		Constants.DISABLED_TRANSPARENCY
	)
	local motion, fn = useMotion(optionSelectorGroupItemMotionStates.Default)
	local motion2 = useMotion(optionSelectorGroupItemMotionStates.Default)

	React.useEffect(function()
		if result.isDisabled then
			fn(optionSelectorGroupItemMotionStates.Disabled)
		else
			fn(optionSelectorGroupItemMotionStates.Default)
		end
	end, { result.isDisabled })

	local onActivated = React.useCallback(
		function()
			optionSelectorGroup.onValueChanged(
				if optionSelectorGroup.value ~= result.value then result.value else nil
			)
		end,
		{ result.isDisabled, result.value, optionSelectorGroup.onValueChanged, optionSelectorGroup.value }
	)

	result.testId = `{optionSelectorGroup.testId}--item-{result.value}`

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, optionSelectorGroupItemVariants.container.radius),
			offset = tokens.Size.Size_200,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens, optionSelectorGroupItemVariants.container.radius })
	local children = {
		Icon = renderIcon({
			icon = result.icon,
			iconExtent = optionSelectorGroupItemVariants.icon.extent,
			iconSize = optionSelectorGroupItemVariants.icon.size,
			contentColor = color3,
			transparency = motion.transparency,
			layoutOrder = 1,
			testId = result.testId,
		}),
		Text = React.createElement(View, {
			tag = optionSelectorGroupItemVariants.textContainer.tag,
			LayoutOrder = 2,
			testId = `{result.testId}--body`,
		}, {
			Label = React.createElement(Text, {
				Text = escapeRichText(result.label or result.value),
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				RichText = true,
				tag = optionSelectorGroupItemVariants.label.tag,
				textStyle = getTextStyle(motion2.textTransparency, motion.transparency, color3),
				LayoutOrder = 1,
				testId = `{result.testId}--label`,
			}),
			Metadata = if result.metadata
				then React.createElement(Text, {
					Text = escapeRichText(result.metadata),
					TextTruncate = Enum.TextTruncate.None,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					RichText = true,
					tag = optionSelectorGroupItemVariants.metadata.tag,
					textStyle = getTextStyle(
						motion2.textTransparency,
						motion.transparency,
						color3_2
					),
					LayoutOrder = 2,
					testId = `{result.testId}--metadata`,
				})
				else nil,

			Description = if result.description
				then React.createElement(Text, {
					Text = escapeRichText(result.description),
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					RichText = true,
					tag = optionSelectorGroupItemVariants.description.tag,
					textStyle = getTextStyle(
						motion2.textTransparency,
						motion.transparency,
						color3_2
					),
					LayoutOrder = 3,
					testId = `{result.testId}--description`,
				})
				else nil,
		}),
	}

	return React.createElement(
		View,
		withCommonProps(result, {
			stroke = {
				Color = stroke.Color3,
				Transparency = getTransparency(stroke.Transparency, motion.transparency), -- inferred equivalent call
			},
			Size = udim,
			padding = optionSelectorGroupItemVariants.container.padding,
			selection = {
				Selectable = not result.isDisabled and optionSelectorGroup.Selectable,
			},
			cursor = cursor,
			onActivated = onActivated,
			isDisabled = result.isDisabled,
			tag = optionSelectorGroupItemVariants.container.tag,
			ref = ref,
		}),
		{
			ItemInner = React.createElement(View, {
				tag = optionSelectorGroupItemVariants.itemInner.tag,
				Size = udim,
				testId = `{result.testId}--content`,
			}, children),
		}
	)
end

return React.memo(React.forwardRef(OptionSelectorGroupItem))