local Foundation = script:FindFirstAncestor("Foundation")

local IconSize = require(Foundation.Enums.IconSize)

local ChipSize = require(Foundation.Enums.ChipSize)

local Types = require(Foundation.Components.Types)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(p)
	return {
		common = {
			container = {
				tag = "row align-y-center auto-xy radius-circle clip",
				backgroundStyle = p.Color.ActionStandard.Background,
			},
			thumbUpSegment = { tag = "row align-x-center align-y-center shrink-1 auto-x radius-circle" },
			thumbDownSegment = { tag = "row align-x-center align-y-center auto-x radius-circle" },
			text = { contentStyle = p.Color.ActionStandard.Foreground },
		},

		sizes = {
			[ChipSize.Small] = {
				thumbSegment = { tag = "size-0-600" },
				dividerContainer = { tag = "align-y-center size-0-600 auto-x padding-y-xsmall" },
				thumbUpIcon = { tag = "auto-xy padding-left-small padding-right-xsmall" },
				thumbDownIcon = { tag = "auto-xy padding-left-small padding-right-medium" },

				text = { tag = "shrink size-0-full auto-x text-label-small text-truncate-end padding-right-small" },
				iconSize = IconSize.XSmall,
			},
			[ChipSize.Medium] = {
				thumbSegment = { tag = "size-0-800" },
				dividerContainer = { tag = "align-y-center size-0-800 auto-x padding-y-small" },
				thumbUpIcon = { tag = "auto-xy padding-left-medium padding-right-xsmall" },
				thumbDownIcon = { tag = "auto-xy padding-left-medium padding-right-medium" },

				text = { tag = "shrink size-0-full auto-x text-label-medium text-truncate-end padding-right-medium" },
				iconSize = IconSize.Small,
			},
			[ChipSize.Large] = {
				thumbSegment = { tag = "size-0-1000" },
				dividerContainer = { tag = "align-y-center size-0-1000 auto-x padding-y-small" },
				thumbUpIcon = { tag = "auto-xy padding-left-medium padding-right-small" },
				thumbDownIcon = { tag = "auto-xy padding-left-medium padding-right-medium" },

				text = { tag = "shrink size-0-full auto-x text-label-medium text-truncate-end padding-right-large" },
				iconSize = IconSize.Medium,
			},
		},
	}
end

return function(p, key)
	local variants = VariantsContext.useVariants("Rating", variantsFactory, p)

	local size = variants.sizes[key]

	local styleVariant = composeStyleVariant(variants.common, {
		thumbUpSegment = size.thumbSegment,
		thumbDownSegment = size.thumbSegment,
		text = size.text,
	})

	return {
		container = styleVariant.container,
		thumbUpSegment = styleVariant.thumbUpSegment,
		thumbDownSegment = styleVariant.thumbDownSegment,
		dividerContainer = size.dividerContainer,
		thumbUpIcon = size.thumbUpIcon,
		thumbDownIcon = size.thumbDownIcon,
		text = {
			tag = styleVariant.text.tag,
			contentStyle = styleVariant.text.contentStyle,
		},
		iconSize = size.iconSize,
	}
end