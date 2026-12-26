local Foundation = script:FindFirstAncestor("Foundation")

local Types = require(Foundation.Components.Types)

local InputSize = require(Foundation.Enums.InputSize)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(p)
	local standard = math.ceil(p.Stroke.Standard)
	return {
		common = {
			container = {
				tag = "row align-x-left align-y-top auto-xy",
				padding = UDim.new(0, standard),
			},
			input = { stroke = { thickness = standard } },
		},
		sizes = {
			[InputSize.XSmall] = { container = { tag = "gap-medium" } },
			[InputSize.Small] = { container = { tag = "gap-medium" } },
			[InputSize.Medium] = { container = { tag = "gap-medium" } },
			[InputSize.Large] = { container = { tag = "gap-medium" } },
		},
		labelPosition = {
			[Enum.HorizontalAlignment.Left] = { container = { tag = "flex-x-between size-full-0" } },
			[Enum.HorizontalAlignment.Right] = { container = { tag = "" } },
		},
	}
end

return function(p, key, key2)
	local variants = VariantsContext.useVariants("InternalInput", variantsFactory, p)
	return composeStyleVariant(variants.common, variants.sizes[key], variants.labelPosition[key2])
end