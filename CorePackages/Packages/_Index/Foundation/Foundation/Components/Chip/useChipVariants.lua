local Foundation = script:FindFirstAncestor("Foundation")

local ChipSize = require(Foundation.Enums.ChipSize)

local ChipVariant = require(Foundation.Enums.ChipVariant)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(props)
	local textSpacing = {
		[ChipSize.Small] = UDim.new(0, props.Padding.Small),
		[ChipSize.Medium] = UDim.new(0, props.Padding.Medium),
		[ChipSize.Large] = UDim.new(0, props.Padding.Large),
	}

	return {
		common = {
			chip = { tag = "row align-x-center align-y-center auto-x radius-circle clip" },
			text = { tag = "shrink size-0-full auto-x text-truncate-end" },
		},

		sizes = {
			[ChipSize.Small] = {
				chip = { tag = "size-0-600" },
				text = { tag = "text-label-small" },
			},
			[ChipSize.Medium] = {
				chip = { tag = "size-0-800" },
				text = { tag = "text-label-medium" },
			},
			[ChipSize.Large] = {
				chip = { tag = "size-0-1000" },
				text = { tag = "text-label-medium" },
			},
		},

		types = {
			[ChipVariant.Utility] = {
				[true] = {
					chip = { backgroundStyle = props.Inverse.Surface.Surface_0 },
					text = { contentStyle = props.Inverse.Content.Emphasis },
				},
				[false] = {
					chip = { backgroundStyle = props.Color.ActionUtility.Background },
					text = { contentStyle = props.Color.ActionUtility.Foreground },
				},
			},
			[ChipVariant.Standard] = {
				[true] = {
					chip = { backgroundStyle = props.Inverse.Surface.Surface_0 },
					text = { contentStyle = props.Inverse.Content.Emphasis },
				},
				[false] = {
					chip = { backgroundStyle = props.Color.ActionStandard.Background },
					text = { contentStyle = props.Color.ActionStandard.Foreground },
				},
			},
		},

		textSpacing = textSpacing,
	}
end

return function(p, key, key2, flag: boolean, flag2: boolean, flag3: boolean)
	local variants = VariantsContext.useVariants("Chip", variantsFactory, p)
	return composeStyleVariant(variants.common, variants.sizes[key], variants.types[key2][flag], {
		text = {
			padding = {
				left = if flag2 then nil else variants.textSpacing[key],
				right = if flag3 then nil else variants.textSpacing[key],
			},
		},
	})
end