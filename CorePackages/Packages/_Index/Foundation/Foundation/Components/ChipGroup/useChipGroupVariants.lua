local Foundation = script:FindFirstAncestor("Foundation")

local ChipSize = require(Foundation.Enums.ChipSize)

local ChipGroupVariant = require(Foundation.Enums.ChipGroupVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(p)
	return {
		gap = {
			[ChipSize.Small] = p.Padding.XSmall,
			[ChipSize.Medium] = p.Padding.Small,
		},

		variants = {
			[ChipGroupVariant.Row] = { isWrapped = false },
			[ChipGroupVariant.Wrap] = { isWrapped = true },
		},
	}
end

return function(p, key, key2)
	local variants = VariantsContext.useVariants("ChipGroup", variantsFactory, p)
	local variant = variants.variants[key]
	return {
		isWrapped = variant.isWrapped,
		gap = variants.gap[key2],
	}
end