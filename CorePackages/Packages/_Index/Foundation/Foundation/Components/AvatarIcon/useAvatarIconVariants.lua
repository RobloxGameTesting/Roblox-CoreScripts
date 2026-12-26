local Foundation = script:FindFirstAncestor("Foundation")

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local AvatarIconSize = require(Foundation.Enums.AvatarIconSize)

local Types = require(Foundation.Components.Types)

local indexBindable = require(Foundation.Utility.indexBindable)

local function composeStroke(p, thickness: number?)
	if not p or not thickness then
		return {}
	end

	return {
		container = {
			stroke = {
				Color = indexBindable(p, "Color3"),
				Transparency = indexBindable(p, "Transparency"),
				Thickness = thickness,
			},
		},
	}
end

local function variantsFactory(p)
	return {
		strokes = {
			[true] = {
				[AvatarIconSize.XSmall] = p.Stroke.Standard,
				[AvatarIconSize.Small] = p.Stroke.Standard,
				[AvatarIconSize.Medium] = p.Stroke.Thick,
				[AvatarIconSize.Large] = p.Stroke.Thicker,
				[AvatarIconSize.XLarge] = p.Stroke.Thicker,
			},
			[false] = {},
		},

		common = {
			container = { tag = "radius-circle" },
			avatar = { tag = "size-full radius-circle" },
		},

		sizes = {
			[AvatarIconSize.XSmall] = { container = { size = p.Size.Size_300 } },
			[AvatarIconSize.Small] = { container = { size = p.Size.Size_400 } },
			[AvatarIconSize.Medium] = { container = { size = p.Size.Size_500 } },
			[AvatarIconSize.Large] = { container = { size = p.Size.Size_600 } },
			[AvatarIconSize.XLarge] = { container = { size = p.Size.Size_700 } },
		},
	}
end

return function(p, key, p2)
	local variants = VariantsContext.useVariants("AvatarIcon", variantsFactory, p)

	return composeStyleVariant(
		variants.common,
		variants.sizes[key],
		composeStroke(p2, variants.strokes[p2 ~= nil][key])
	)
end