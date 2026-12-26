local Foundation = script:FindFirstAncestor("Foundation")

local IconSize = require(Foundation.Enums.IconSize)

local InputSize = require(Foundation.Enums.InputSize)

local OptionSelectorGroupSize = require(Foundation.Enums.OptionSelectorGroupSize)

local FillBehavior = require(Foundation.Enums.FillBehavior)

local Orientation = require(Foundation.Enums.Orientation)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local Types = require(Foundation.Components.Types)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function groupSizeVariantsFactory(data)
	local emphasis = data.Color.Content.Emphasis
	local default = data.Color.Content.Default

	local v = {
		container = {
			tag = "padding-xlarge radius-medium",
			radius = data.Radius.Medium,
		},
		icon = { size = IconSize.Medium, extent = data.Size.Size_500 },
		label = { tag = "text-title-medium" },
		metadata = { tag = "text-caption-medium" },
		description = { tag = "text-body-medium" },
	}
	local v2 = {
		container = {
			tag = "padding-large radius-medium",
			radius = data.Radius.Medium,
		},
		icon = { size = IconSize.Small, extent = data.Size.Size_400 },
		label = { tag = "text-title-small" },
		metadata = { tag = "text-caption-small" },
		description = { tag = "text-body-small" },
	}
	local v3 = {
		container = {
			tag = "padding-medium radius-small",
			radius = data.Radius.Small,
		},
		icon = { size = IconSize.XSmall, extent = data.Size.Size_300 },
		label = { tag = "text-title-small" },
		metadata = { tag = "text-caption-small" },
		description = { tag = "text-body-small" },
	}

	local options = {
		label = { tag = "size-full-0 auto-y" },
		metadata = { tag = "size-full-0 auto-y" },
		description = { tag = "size-full-0 auto-y" },
	}
	local options2 = {
		label = { tag = "auto-xy" },
		metadata = { tag = "auto-xy" },
		description = { tag = "auto-xy" },
	}

	return {
		common = {
			container = { tag = "col align-x-left align-y-center gap-xsmall" },
			content = emphasis,
			supportingContent = default,
			label = { tag = "content-emphasis" },
			metadata = { tag = "content-default" },
			description = { tag = "content-default" },
		},

		sizes = {
			[OptionSelectorGroupSize.XSmall] = v3,
			[OptionSelectorGroupSize.Small] = v2,
			[OptionSelectorGroupSize.Medium] = v,
		},

		layouts = {
			Inline = composeStyleVariant({
				container = { tag = "size-full-0 auto-y" },
				itemInner = { tag = "row align-y-center gap-small size-full-0 auto-y" },

				textContainer = { tag = "col fill gap-xsmall size-full-0 auto-y" },
			}, options),
			StackedFill = composeStyleVariant({
				container = { tag = "fill auto-y" },
				itemInner = { tag = "col gap-small size-full-0 auto-y" },
				textContainer = { tag = "col gap-xsmall size-full-0 auto-y" },
			}, options),
			StackedFit = composeStyleVariant({
				container = { tag = "auto-xy" },
				itemInner = { tag = "col gap-small auto-xy" },
				textContainer = { tag = "col gap-xsmall auto-xy" },
			}, options2),
		},

		selection = {
			[false] = {
				container = { stroke = data.Color.Stroke.Emphasis },
			},
			[true] = {
				container = { stroke = data.Color.System.Contrast },
			},
		},
	}
end

local function variantsFactory(data)
	return { groupSize = groupSizeVariantsFactory(data) }
end

return function(p, key, p2, p3, flag: boolean?)
	local variants = VariantsContext.useVariants("OptionSelectorGroupItem", variantsFactory, p)
	local groupSize = variants.groupSize
	local isFit = p2 == Orientation.Vertical and p3 == FillBehavior.Fit
	local v
	if p2 == Orientation.Horizontal then
		v = groupSize.layouts.Inline
	elseif isFit then
		v = groupSize.layouts.StackedFit
	else
		v = groupSize.layouts.StackedFill
	end

	return (composeStyleVariant(
		groupSize.common,
		groupSize.sizes[key],
		v,
		groupSize.selection[flag == true]
	))
end