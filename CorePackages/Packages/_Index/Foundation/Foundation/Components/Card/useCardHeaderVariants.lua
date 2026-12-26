local Foundation = script:FindFirstAncestor("Foundation")

local BadgeSize = require(Foundation.Enums.BadgeSize)
local CardHeaderSize = require(Foundation.Enums.CardHeaderSize)
local IconSize = require(Foundation.Enums.IconSize)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)
local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(p)
	local common = {
		header = { tag = "row gap-small size-full-0 auto-y" },
		headerText = { tag = "col fill auto-y" },
		badge = { tag = "auto-xy" },
		eyebrow = { tag = "size-full-0 auto-y text-wrap text-align-x-left content-default" },
		titleRow = { tag = "row align-y-center size-full-0 auto-y padding-y-xxsmall" },
		title = { tag = "shrink auto-xy text-wrap text-align-x-left content-emphasis" },
		description = { tag = "size-full-0 auto-y padding-bottom-xxsmall text-wrap text-align-x-left content-default" },
	}
	local lineHeight = p.Typography.BodySmall.FontSize * p.Typography.BodySmall.LineHeight
	local lineHeight2 = p.Typography.BodyMedium.FontSize * p.Typography.BodyMedium.LineHeight

	return {
		common = common,
		headerSizes = {
			[CardHeaderSize.XXSmall] = {
				badge = { tag = "padding-bottom-small", size = BadgeSize.XSmall },
				eyebrow = { tag = "text-body-small" },
				description = { tag = "text-body-small", lineHeight = lineHeight },
				title = { tag = "text-title-medium" },
				titleRow = { tag = "gap-xsmall" },
				icon = { size = IconSize.Medium },
			},
			[CardHeaderSize.XSmall] = {
				badge = { tag = "padding-bottom-small", size = BadgeSize.XSmall },
				eyebrow = { tag = "text-body-small" },
				description = { tag = "text-body-small", lineHeight = lineHeight },
				title = { tag = "text-title-large" },
				titleRow = { tag = "gap-xsmall" },
				icon = { size = IconSize.Medium },
			},
			[CardHeaderSize.Small] = {
				badge = { tag = "padding-bottom-medium", size = BadgeSize.Small },
				eyebrow = { tag = "text-body-medium" },
				description = { tag = "text-body-medium", lineHeight = lineHeight2 },
				title = { tag = "text-heading-small" },
				titleRow = { gap = p.Size.Size_150 },
				icon = { size = IconSize.Large },
			},
			[CardHeaderSize.Medium] = {
				badge = { tag = "padding-bottom-medium", size = BadgeSize.Small },
				eyebrow = { tag = "text-body-medium" },
				description = { tag = "text-body-medium", lineHeight = lineHeight2 },
				title = { tag = "text-heading-medium" },
				titleRow = { tag = "gap-small" },
				icon = { size = IconSize.Large },
			},
			[CardHeaderSize.Large] = {
				badge = { tag = "padding-bottom-medium", size = BadgeSize.Small },
				eyebrow = { tag = "text-body-medium" },
				description = { tag = "text-body-medium", lineHeight = lineHeight2 },
				title = { tag = "text-heading-large" },
				titleRow = { tag = "gap-small" },
				icon = { size = IconSize.Large },
			},
		},

		singleLine = {
			[true] = {
				header = { tag = "align-y-center" },
			},
			[false] = {
				header = { tag = "align-y-top" },
			},
		},
	}
end

local function useCardHeaderVariants(p, key, flag: boolean)
	local variants = VariantsContext.useVariants("CardHeader", variantsFactory, p)
	return composeStyleVariant(variants.common, variants.headerSizes[key], variants.singleLine[flag])
end

return useCardHeaderVariants