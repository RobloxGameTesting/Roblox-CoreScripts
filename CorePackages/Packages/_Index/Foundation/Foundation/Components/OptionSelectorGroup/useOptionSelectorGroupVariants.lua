local Foundation = script:FindFirstAncestor("Foundation")

local InputLabelSize = require(Foundation.Enums.InputLabelSize)

local OptionSelectorGroupSize = require(Foundation.Enums.OptionSelectorGroupSize)

local Orientation = require(Foundation.Enums.Orientation)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local Types = require(Foundation.Components.Types)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(_)
	return {
		common = {
			container = { tag = "col gap-small size-full-0 auto-y" },
			list = { tag = "gap-medium size-full-0 auto-y" },
		},

		sizes = {
			[OptionSelectorGroupSize.XSmall] = {
				legend = { size = InputLabelSize.Small },
			},
			[OptionSelectorGroupSize.Small] = {
				legend = { size = InputLabelSize.Small },
			},
			[OptionSelectorGroupSize.Medium] = {
				legend = { size = InputLabelSize.Medium },
			},
		},

		orientations = {
			[Orientation.Vertical] = {
				list = {
					tag = { col = true },
				},
			},
			[Orientation.Horizontal] = {
				list = {
					tag = { row = true },
				},
			},
		},
	}
end

return function(p, key, key2)
	local variants = VariantsContext.useVariants("OptionSelectorGroup", variantsFactory, p)
	return (composeStyleVariant(
		variants.common,
		variants.sizes[key],
		variants.orientations[key2]
	))
end