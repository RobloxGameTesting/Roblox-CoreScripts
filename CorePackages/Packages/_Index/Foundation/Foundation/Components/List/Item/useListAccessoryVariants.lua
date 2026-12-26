local Foundation = script:FindFirstAncestor("Foundation")

local AccessoryType = require(Foundation.Enums.AccessoryType)

local InputSize = require(Foundation.Enums.InputSize)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(p)
	return {
		accessorySize = {
			[AccessoryType.Icon] = {
				[InputSize.XSmall] = p.Size.Size_400,
				[InputSize.Small] = p.Size.Size_500,
				[InputSize.Medium] = p.Size.Size_600,
				[InputSize.Large] = p.Size.Size_600,
			},
			[AccessoryType.Media] = {
				[InputSize.XSmall] = p.Size.Size_600,
				[InputSize.Small] = p.Size.Size_800,
				[InputSize.Medium] = p.Size.Size_1000,
				[InputSize.Large] = p.Size.Size_1400,
			},
			[AccessoryType.Avatar] = {
				[InputSize.XSmall] = p.Size.Size_600,
				[InputSize.Small] = p.Size.Size_800,
				[InputSize.Medium] = p.Size.Size_1000,
				[InputSize.Large] = p.Size.Size_1400,
			},
		},

		containerSize = {
			[InputSize.XSmall] = p.Size.Size_600,
			[InputSize.Small] = p.Size.Size_800,
			[InputSize.Medium] = p.Size.Size_1000,
			[InputSize.Large] = p.Size.Size_1400,
		},

		cornerRadius = {
			[InputSize.XSmall] = p.Radius.Small,
			[InputSize.Small] = p.Radius.Medium,
			[InputSize.Medium] = p.Radius.Medium,
			[InputSize.Large] = p.Radius.Medium,
		},
	}
end

return function(p, key, key2)
	local variants = VariantsContext.useVariants("ListAccessory", variantsFactory, p)

	return composeStyleVariant({
		accessory = {
			Size = UDim2.fromOffset(variants.accessorySize[key2][key], variants.accessorySize[key2][key]),
			cornerRadius = UDim.new(0, variants.cornerRadius[key]),
		},
		container = {
			Size = UDim2.fromOffset(variants.containerSize[key], variants.containerSize[key]),
		},
	})
end