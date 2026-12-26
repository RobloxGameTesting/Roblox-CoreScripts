local Foundation = script:FindFirstAncestor("Foundation")

local BannerContextPresentation = require(Foundation.Enums.BannerContextPresentation)
local BannerContextVariant = require(Foundation.Enums.BannerContextVariant)
local IconSize = require(Foundation.Enums.IconSize)
local InputSize = require(Foundation.Enums.InputSize)
local InternalNotice = require(Foundation.Components.InternalNotice)
local Types = require(Foundation.Components.Types)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)
local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function firstLineTextPadding(data, fontSize: number) -- 2 equivalent calls inferred from this helper
	return { top = UDim.new(0, math.round((data.Size.Size_600 - fontSize) / 2)) }
end

local function affixedContentPadding(data, offset: number)
	return {
		top = UDim.new(0, offset),
		right = UDim.new(0, data.Margin.Medium),
		bottom = UDim.new(0, offset),
		left = UDim.new(0, data.Margin.Medium),
	}
end

local function variantsFactory(props)
	local padding = firstLineTextPadding(props, props.Typography.BodySmall.FontSize) -- inferred equivalent call
	local padding2 = firstLineTextPadding(props, props.Typography.BodyMedium.FontSize) -- inferred equivalent call

	return {
		common = {
			content = { gap = "gap-large" },
			stack = { gap = "gap-xxsmall" },
			icon = { style = props.Color.Content.Emphasis },
			message = { tag = "content-emphasis" },
			link = { tag = "content-emphasis" },
		},

		presentations = {
			[BannerContextPresentation.Inline] = {
				container = { tag = "radius-medium" },
				content = { tag = "padding-medium" },
				leading = { gap = "gap-small" },
				icon = { size = IconSize.Small },
				message = {
					tag = "text-body-small",
					padding = padding,
				},
				link = {
					tag = "text-body-small",
					padding = padding,
					size = InputSize.Small,
				},
			},
			[BannerContextPresentation.Affixed] = {
				leading = { gap = "gap-medium" },
				icon = { size = IconSize.Medium },
				message = {
					tag = "text-body-medium",
					padding = padding2,
				},
				link = {
					tag = "text-body-medium",
					padding = padding2,
					size = InputSize.Medium,
				},
			},
		},

		variants = {
			[BannerContextVariant.Standard] = {},
			[BannerContextVariant.Emphasis] = {
				container = { tag = "bg-shift-200" },
			},
		},

		presentationVariants = {
			[BannerContextPresentation.Inline] = {
				[BannerContextVariant.Standard] = {
					container = { tag = "stroke-standard stroke-default" },
				},
				[BannerContextVariant.Emphasis] = {},
			},
			[BannerContextPresentation.Affixed] = {
				[BannerContextVariant.Standard] = {
					content = {
						padding = affixedContentPadding(props, props.Padding.Large - props.Stroke.Standard),
					},
					border = {
						Size = UDim2.new(1, 0, 0, props.Stroke.Standard),
						backgroundStyle = props.Color.Stroke.Default,
					},
				},
				[BannerContextVariant.Emphasis] = {
					content = {
						padding = affixedContentPadding(props, props.Padding.Large),
					},
				},
			},
		},
	}
end

local function useBannerContextVariants(p, key, key2)
	local variants = VariantsContext.useVariants("BannerContext", variantsFactory, p)
	return composeStyleVariant(
		variants.common,
		variants.presentations[key],
		variants.variants[key2],
		variants.presentationVariants[key][key2]
	)
end

return useBannerContextVariants