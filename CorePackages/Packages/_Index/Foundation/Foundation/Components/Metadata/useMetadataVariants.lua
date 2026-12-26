local Foundation = script:FindFirstAncestor("Foundation")

local AvatarIconSize = require(Foundation.Enums.AvatarIconSize)

local IconSize = require(Foundation.Enums.IconSize)

local MetadataSize = require(Foundation.Enums.MetadataSize)

local Types = require(Foundation.Components.Types)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local Tokens = require(Foundation.Providers.Style.Tokens)

local function variantsFactory(props)
	local common = {
		container = { tag = "row align-y-center auto-xy" },
		item = { tag = "row align-y-center auto-xy" },
		truncatedItem = { tag = "row align-y-center shrink auto-xy" },
		text = { tag = "auto-xy content-default", openTypeFeatures = "zero, ss03" },
		truncatedText = { tag = "shrink auto-xy text-truncate-split content-default" },
		wrappedText = {
			tag = "shrink auto-xy text-wrap text-align-x-left text-align-y-top text-truncate-split content-default",
		},
		accessory = {
			iconSize = IconSize.Small,
			avatarSize = AvatarIconSize.Small,
			avatarTag = "auto-xy padding-right-xxsmall",
			style = props.Color.Content.Default,
			width = props.Size.Size_400,
			avatarWidth = props.Size.Size_400 + props.Padding.XXSmall,
		},
	}

	local v = {
		Font = props.Typography.BodySmall.Font,
		FontSize = props.Typography.CaptionSmall.FontSize,
		LineHeight = props.Typography.CaptionSmall.LineHeight,
	}

	local v2 = {
		[true] = { container = { tag = "gap-small" } },
		[false] = { container = { tag = "gap-xsmall" } },
	}

	local v3 = {
		[true] = { container = { tag = "gap-xsmall" } },
		[false] = { container = { tag = "gap-xxsmall" } },
	}

	return {
		common = common,
		sizes = {
			[MetadataSize.Medium] = {
				text = { tag = "text-body-medium", fontStyle = props.Typography.BodyMedium },
				truncatedText = { tag = "text-body-medium" },
				wrappedText = { tag = "text-body-medium" },
				item = { tag = "gap-xsmall", gap = props.Gap.XSmall },
				truncatedItem = { tag = "gap-xsmall" },
			},
			[MetadataSize.Small] = {
				text = { tag = "text-body-small", fontStyle = props.Typography.BodySmall },
				truncatedText = { tag = "text-body-small" },
				wrappedText = { tag = "text-body-small" },
				item = { tag = "gap-xsmall", gap = props.Gap.XSmall },
				truncatedItem = { tag = "gap-xsmall" },
			},
			[MetadataSize.XSmall] = {
				text = {
					fontStyle = v,
					fontStyleOverride = v,
				},
				item = { tag = "gap-xxsmall", gap = props.Gap.XXSmall },
				truncatedItem = { tag = "gap-xxsmall" },
				accessory = {
					iconSize = IconSize.XSmall,
					avatarSize = AvatarIconSize.XSmall,
					width = props.Size.Size_300,
					avatarWidth = props.Size.Size_300 + props.Padding.XXSmall,
				},
			},
		},
		spacing = {
			[MetadataSize.Medium] = v2,
			[MetadataSize.Small] = v2,
			[MetadataSize.XSmall] = v3,
		},
	}
end

return function(p, key, flag: boolean)
	local variants = VariantsContext.useVariants("Metadata", variantsFactory, p)
	return composeStyleVariant(variants.common, variants.sizes[key], variants.spacing[key][flag])
end