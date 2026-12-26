local Foundation = script:FindFirstAncestor("Foundation")

local InputSize = require(Foundation.Enums.InputSize)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)
local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(Foundation.Components.Types)

local IconSize = require(Foundation.Enums.IconSize)

local function variantsMap(props)
	return {
		common = {
			container = { tag = "" },
			icon = {
				tag = "radius-small content-emphasis",
				style = props.Color.Content.Emphasis,
			},
			text = { tag = "fill auto-xy text-align-x-left text-truncate-end content-emphasis" },
			title = { tag = "fill auto-xy text-align-x-left text-truncate-end content-default" },
			check = { tag = "content-emphasis", style = props.Color.Content.Emphasis },
			slotAlign = { tag = "align-x-center align-y-center" },
			submenuContent = { tag = "stroke-standard stroke-default radius-medium" },
		},

		sizes = {
			[InputSize.XSmall] = {
				container = {
					tag = "size-full-600 radius-small",
					paddingLeftWithCheck = 0,
					paddingLeftWithoutCheck = props.Padding.Small,
					paddingRight = props.Padding.Small,
				},
				wrapper = { gap = props.Size.Size_150 },
				icon = { tag = "size-400", size = IconSize.XSmall },
				text = { tag = "text-body-small" },
				title = { tag = "text-caption-small", checkColumnWidth = props.Size.Size_500 },
				check = { tag = "size-500-400", size = props.Size.Size_400 },
				chevron = { size = IconSize.Small },
				groupPadding = { size = props.Padding.XSmall },
			},
			[InputSize.Small] = {
				container = {
					tag = "size-full-800 radius-small",
					paddingLeftWithCheck = 0,
					paddingLeftWithoutCheck = props.Padding.Small,
					paddingRight = props.Padding.Small,
				},
				wrapper = { gap = props.Size.Size_150 },
				icon = { tag = "size-500", size = IconSize.Small },
				text = { tag = "text-body-small" },
				title = { tag = "text-caption-small", checkColumnWidth = props.Size.Size_600 },
				check = { tag = "size-600-400", size = props.Size.Size_400 },
				chevron = { size = IconSize.Small },
				groupPadding = { size = props.Padding.Small },
			},
			[InputSize.Medium] = {
				container = {
					tag = "size-full-1000 radius-medium",
					paddingLeftWithCheck = 0,
					paddingLeftWithoutCheck = props.Size.Size_250,
					paddingRight = props.Size.Size_250,
				},
				wrapper = { gap = props.Size.Size_150 },
				icon = { tag = "size-500", size = IconSize.Medium },
				text = { tag = "text-body-medium" },
				title = { tag = "text-caption-medium", checkColumnWidth = props.Size.Size_700 },
				check = { tag = "size-700-500", size = props.Size.Size_500 },
				chevron = { size = IconSize.Medium },
				groupPadding = { size = props.Padding.Small },
			},
			[InputSize.Large] = {
				container = {
					tag = "size-full-1200 radius-medium",
					paddingLeftWithCheck = 0,
					paddingLeftWithoutCheck = props.Size.Size_350,
					paddingRight = props.Size.Size_350,
				},
				wrapper = { gap = props.Padding.Small },
				icon = { tag = "size-600", size = IconSize.Large },
				text = { tag = "text-body-large" },
				title = { tag = "text-caption-large", checkColumnWidth = props.Size.Size_800 },
				check = { tag = "size-800-600", size = props.Size.Size_600 },
				chevron = { size = IconSize.Large },
				groupPadding = { size = props.Padding.Small },
			},
		},

		isScrollable = {
			[false] = { submenuContent = { tag = "col auto-xy" } },
			[true] = { submenuContent = { tag = "" } },
		},

		defaultSize = { container = { tag = "auto-x" } },
	}
end

return function(p, key, flag: boolean)
	local variants = VariantsContext.useVariants("BaseMenuItem", variantsMap, p)

	return composeStyleVariant(
		variants.common,
		variants.sizes[key],
		variants.defaultSize,
		variants.isScrollable[flag]
	)
end