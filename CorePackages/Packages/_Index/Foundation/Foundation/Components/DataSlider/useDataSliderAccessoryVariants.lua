local Foundation = script:FindFirstAncestor("Foundation")

local DataSliderAccessoryPlacement = require(Foundation.Enums.DataSliderAccessoryPlacement)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(_)
	local v = {
		container = { tag = "fill auto-y" },
		text = { tag = "size-full-0 auto-y text-truncate-end" },
	}

	return {
		common = {
			container = { tag = "row align-y-center" },
			text = { tag = "text-label-medium content-default" },
		},
		placements = {
			[DataSliderAccessoryPlacement.Bottom] = v,
			[DataSliderAccessoryPlacement.Top] = v,
			[DataSliderAccessoryPlacement.Sides] = {
				container = { tag = "auto-xy" },
				text = { tag = "auto-xy" },
			},
		},
		trackEnds = {
			Leading = {
				container = { tag = "align-x-left" },
				text = { tag = "text-align-x-left" },
			},
			Trailing = {
				container = { tag = "align-x-right" },
				text = { tag = "text-align-x-right" },
			},
		},
	}
end

return function(p, key, key2: string)
	local variants = VariantsContext.useVariants("DataSliderAccessory", variantsFactory, p)
	return composeStyleVariant(variants.common, variants.placements[key], variants.trackEnds[key2])
end