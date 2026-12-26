local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)

local AlertVariant = require(Foundation.Enums.AlertVariant)

local AlertSeverity = require(Foundation.Enums.AlertSeverity)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function createStandardVariantStyles(p, style)
	return {
		container = {
			tag = "bg-shift-200",
			colorNamespace = ColorNamespace.Color,
		},
		title = { style = p.Color.Content.Emphasis },
		description = { style = p.Color.Content.Default },
		icon = { style = style },
	}
end

local function createEmphasisVariantStyles(dict, tag: string, colorNamespace)
	return {
		container = {
			tag = tag,
			colorNamespace = colorNamespace,
		},
		title = { style = dict[colorNamespace].Content.Emphasis },
		description = { style = dict[colorNamespace].Content.Default },
		icon = { style = dict[colorNamespace].Content.Emphasis },
	}
end

local function variantsFactory(p)
	return {
		common = {
			container = { tag = "row gap-medium size-full-0 auto-y padding-x-medium padding-y-large" },
			title = { tag = "auto-xy padding-y-xxsmall text-title-medium text-wrap text-align-x-left" },
			description = { tag = "auto-xy text-body-medium text-wrap text-align-x-left" },
		},
		severity = {
			[AlertVariant.Standard] = {
				[AlertSeverity.Info] = createStandardVariantStyles(p, p.Color.System.Emphasis),
				[AlertSeverity.Warning] = createStandardVariantStyles(p, p.Color.System.Warning),
				[AlertSeverity.Success] = createStandardVariantStyles(p, p.Color.System.Success),
				[AlertSeverity.Error] = createStandardVariantStyles(p, p.Color.System.Alert),
			},
			[AlertVariant.Emphasis] = {
				[AlertSeverity.Info] = createEmphasisVariantStyles(p, "bg-system-emphasis", ColorNamespace.DarkMode),
				[AlertSeverity.Warning] = createEmphasisVariantStyles(
					p,
					"bg-system-warning",
					ColorNamespace.LightMode
				),
				[AlertSeverity.Success] = createEmphasisVariantStyles(
					p,
					"bg-system-success",
					ColorNamespace.LightMode
				),
				[AlertSeverity.Error] = createEmphasisVariantStyles(p, "bg-system-alert", ColorNamespace.DarkMode),
			},
		},
	}
end

return function(p, key, key2)
	local variants = VariantsContext.useVariants("SystemBanner", variantsFactory, p)
	return composeStyleVariant(variants.common, variants.severity[key][key2])
end