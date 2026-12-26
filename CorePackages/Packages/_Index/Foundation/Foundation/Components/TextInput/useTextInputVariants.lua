local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)

local Types = require(Foundation.Components.Types)

local InputSize = require(Foundation.Enums.InputSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local IconSize = require(Foundation.Enums.IconSize)

local Radius = require(Foundation.Enums.Radius)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)
local getInputVariantsFactory = require(Foundation.Components.InputField.getInputVariantsFactory)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function computeProps(data)
	return {
		container = {
			minHeight = data.minContainerHeight,
			horizontalPadding = UDim.new(0, data.horizontalPadding),
			radius = data.radius,
			tag = data.containerTag,
		},
		textBox = { fontStyle = data.typography },
		icon = { size = data.iconSize },
		clearButton = {
			icon = data.clearButtonIcon,
			padding = data.clearButtonPadding,
		},
	}
end

local function variantsFactory(props)
	return {
		common = {
			container = {
				fgStyle = props.Color.Shift.Shift_200,
				strokeStyle = props.Color.Stroke.Emphasis,
				strokeThickness = props.Stroke.Standard,
				tag = "row",
			},
			textBox = { tag = "text-align-x-left text-align-y-center clip content-emphasis gui-object-defaults" },
			icon = { style = props.Color.Content.Muted },
			clearButton = { tag = "auto-xy" },
		},

		sizes = {
			[InputSize.XSmall] = computeProps({
				radius = props.Radius.Small,
				containerTag = "size-full-600 gap-small",
				horizontalPadding = props.Padding.XSmall,
				typography = props.Typography.BodySmall,
				iconSize = IconSize.XSmall,
				minContainerHeight = props.Size.Size_600,
				clearButtonIcon = BuilderIcons.Icon.XSmall,
				clearButtonPadding = props.Padding.XSmall,
			}),
			[InputSize.Small] = computeProps({
				radius = props.Radius.Medium,
				containerTag = "size-full-800 gap-medium",
				horizontalPadding = props.Padding.Small,
				typography = props.Typography.BodyMedium,
				iconSize = IconSize.XSmall,
				minContainerHeight = props.Size.Size_800,
				clearButtonIcon = BuilderIcons.Icon.XSmall,
				clearButtonPadding = props.Size.Size_150,
			}),
			[InputSize.Medium] = computeProps({
				radius = props.Radius.Medium,
				containerTag = "size-full-1000 gap-large",
				horizontalPadding = props.Padding.Medium,
				typography = props.Typography.BodyMedium,
				iconSize = IconSize.Small,
				minContainerHeight = props.Size.Size_1000,
				clearButtonIcon = BuilderIcons.Icon.X,
				clearButtonPadding = props.Padding.Small,
			}),
			[InputSize.Large] = computeProps({
				radius = props.Radius.Medium,
				containerTag = "size-full-1200 gap-large",
				horizontalPadding = props.Padding.Medium,
				typography = props.Typography.BodyLarge,
				iconSize = IconSize.Small,
				minContainerHeight = props.Size.Size_1200,
				clearButtonIcon = BuilderIcons.Icon.X,
				clearButtonPadding = props.Padding.Small,
			}),
		},
	}
end

return function(p, key, p2, key2, flag: boolean?, flag2: boolean?)
	local variants = VariantsContext.useVariants("TextInput", variantsFactory, p)
	local variants2 = VariantsContext.useVariants("InputField", getInputVariantsFactory, p)

	local variant = variants2.variants[p2 or InputVariant.Standard]

	return composeStyleVariant(
		variants.common,
		variants2.sizes[key],
		variants.sizes[key],
		if p2 ~= InputVariant.Utility then variant else {},
		if key2 then variants2.radius[key2] else variants2.defaultRadius[key],
		if flag ~= nil then variants2.focusedState[flag] else {},
		if flag2 ~= nil then variants2.errorState[flag2] else {},
		if p2 == InputVariant.Utility then variant else {}
	)
end