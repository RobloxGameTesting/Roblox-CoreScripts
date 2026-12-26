local Foundation = script:FindFirstAncestor("Foundation")

local IconSize = require(Foundation.Enums.IconSize)

local IdentityIndicatorSize = require(Foundation.Enums.IdentityIndicatorSize)

local Types = require(Foundation.Components.Types)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(data)
	return {
		common = {
			container = { tag = "row align-y-center auto-xy" },
			icon = { style = data.Color.Content.Emphasis },
		},

		sizes = {
			[IdentityIndicatorSize.Small] = {
				container = { padding = { left = UDim.new(0, data.Stroke.Standard) } },
				icon = { size = IconSize.XSmall },
			},
			[IdentityIndicatorSize.Medium] = {
				container = { padding = { left = UDim.new(0, data.Stroke.Standard) } },
				icon = { size = IconSize.Small },
			},
			[IdentityIndicatorSize.Large] = {
				container = { padding = { left = UDim.new(0, data.Size.Size_50) } },
				icon = { size = IconSize.Medium },
			},
			[IdentityIndicatorSize.XLarge] = {
				container = { padding = { left = UDim.new(0, data.Size.Size_50) } },
				icon = { size = IconSize.Large },
			},
			[IdentityIndicatorSize.XXLarge] = {
				container = { padding = { left = UDim.new(0, data.Size.Size_50) } },
				icon = { size = IconSize.XLarge },
			},
		},
	}
end

return function(p, key)
	local variants = VariantsContext.useVariants("IdentityIndicator", variantsFactory, p)

	return composeStyleVariant(variants.common, variants.sizes[key])
end