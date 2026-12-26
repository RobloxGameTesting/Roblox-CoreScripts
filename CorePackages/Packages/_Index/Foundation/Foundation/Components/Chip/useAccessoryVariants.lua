local Foundation = script:FindFirstAncestor("Foundation")

local ChipSize = require(Foundation.Enums.ChipSize)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(p)
	local accessorySize = {
		Default = {
			[ChipSize.Small] = UDim2.fromOffset(p.Size.Size_300, p.Size.Size_300),
			[ChipSize.Medium] = UDim2.fromOffset(p.Size.Size_400, p.Size.Size_400),
			[ChipSize.Large] = UDim2.fromOffset(p.Size.Size_500, p.Size.Size_500),
		},
		Circular = {
			[ChipSize.Small] = UDim2.fromOffset(p.Size.Size_400, p.Size.Size_400),
			[ChipSize.Medium] = UDim2.fromOffset(p.Size.Size_500, p.Size.Size_500),
			[ChipSize.Large] = UDim2.fromOffset(p.Size.Size_600, p.Size.Size_600),
		},
	}

	local accessorySpacing = {
		Circular = {
			[ChipSize.Small] = UDim.new(0, p.Size.Size_150),
			[ChipSize.Medium] = UDim.new(0, p.Size.Size_200),
			[ChipSize.Large] = UDim.new(0, p.Size.Size_250),
		},
		Default = {
			[ChipSize.Small] = UDim.new(0, p.Padding.Small),
			[ChipSize.Medium] = UDim.new(0, p.Padding.Medium),
			[ChipSize.Large] = UDim.new(0, p.Padding.Medium),
		},
	}

	local iconOnlySpacing = {
		Default = {
			[ChipSize.Small] = UDim.new(0, p.Size.Size_150),
			[ChipSize.Medium] = UDim.new(0, p.Size.Size_200),
			[ChipSize.Large] = UDim.new(0, p.Size.Size_250),
		},
		Circular = {
			[ChipSize.Small] = UDim.new(0, p.Padding.XSmall),
			[ChipSize.Medium] = UDim.new(0, p.Size.Size_150),
			[ChipSize.Large] = UDim.new(0, p.Padding.Small),
		},
	}

	return {
		textSpacing = {
			Leading = {
				[ChipSize.Small] = UDim.new(0, p.Padding.XSmall),
				[ChipSize.Medium] = UDim.new(0, p.Size.Size_150),
				[ChipSize.Large] = UDim.new(0, p.Padding.Small),
			},
			Trailing = {
				[ChipSize.Small] = UDim.new(0, p.Size.Size_150),
				[ChipSize.Medium] = UDim.new(0, p.Padding.Small),
				[ChipSize.Large] = UDim.new(0, p.Size.Size_250),
			},
		},

		accessorySpacing = accessorySpacing,
		accessorySize = accessorySize,
		iconOnlySpacing = iconOnlySpacing,
		reactionGap = {
			[ChipSize.Small] = UDim.new(0, p.Size.Size_0),
			[ChipSize.Medium] = UDim.new(0, p.Size.Size_100),
			[ChipSize.Large] = UDim.new(0, p.Size.Size_100),
		},
	}
end

return function(p, key, flag: boolean, flag2: boolean, flag3: boolean?)
	local variants = VariantsContext.useVariants("ChipAccessory", variantsFactory, p)
	local key2 = flag2 and "Circular" or "Default"
	local key3 = flag and "Leading" or "Trailing"
	return composeStyleVariant({
		accessory = {
			Size = variants.accessorySize[key2][key],
			padding = if flag3 then {
					left = variants.iconOnlySpacing[key2][key],
					right = variants.iconOnlySpacing[key2][key],
				}
				elseif flag then {
					left = variants.accessorySpacing[key2][key],
					right = variants.textSpacing[key3][key],
				}
				else {
					left = variants.textSpacing[key3][key],
					right = variants.accessorySpacing[key2][key],
				},
		},
		reactions = { gap = variants.reactionGap[key] },
	})
end