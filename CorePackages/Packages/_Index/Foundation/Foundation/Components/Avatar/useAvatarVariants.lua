local Foundation = script:FindFirstAncestor("Foundation")

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local AvatarSize = require(Foundation.Enums.AvatarSize)

local UserPresence = require(Foundation.Enums.UserPresence)

local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)

local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)

local StatusIndicatorShape = require(Foundation.Enums.StatusIndicatorShape)

local Types = require(Foundation.Components.Types)

local indexBindable = require(Foundation.Utility.indexBindable)

local function variantsFactory(data)
	local common = {
		container = { tag = "radius-circle" },
		avatar = { tag = "size-full radius-circle" },
		statusIndicatorMask = {
			ZIndex = 2,
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -data.Size.Size_150 / 2, 1, -data.Size.Size_150 / 2),
			mask = data.Color.Surface.Surface_0,
		},
	}

	local sizes = {
		[AvatarSize.XSmall] = { statusIndicator = { size = StatusIndicatorSize.XSmall } },
		[AvatarSize.Small] = { statusIndicator = { size = StatusIndicatorSize.XSmall } },
		[AvatarSize.Medium] = { statusIndicator = { size = StatusIndicatorSize.Small } },
		[AvatarSize.Large] = { statusIndicator = { size = StatusIndicatorSize.Small } },
		[AvatarSize.XLarge] = { statusIndicator = { size = StatusIndicatorSize.Medium } },
		[AvatarSize.Pictogram] = {
			statusIndicator = { size = StatusIndicatorSize.Large },
		},
	}

	local presence = {
		[UserPresence.InExperience] = {},
		[UserPresence.Away] = {
			statusIndicator = { shape = StatusIndicatorShape.Ring, variant = StatusIndicatorVariant.Neutral },
		},
		[UserPresence.Active] = {
			statusIndicator = { shape = StatusIndicatorShape.Circle, variant = StatusIndicatorVariant.Success },
		},
		[UserPresence.None] = {},
	}

	local sizeStrokes = {
		[AvatarSize.Small] = data.Stroke.Thicker,
		[AvatarSize.Medium] = data.Stroke.Thicker,
		[AvatarSize.Large] = data.Stroke.Thicker,
		[AvatarSize.XLarge] = data.Stroke.Thicker,
		[AvatarSize.Pictogram] = data.Stroke.Thicker + data.Stroke.Standard,
	}

	return {
		common = common,
		sizes = sizes,
		presence = presence,
		iconSizeStrokes = {
			[AvatarSize.XSmall] = data.Stroke.Standard,

			[AvatarSize.Small] = data.Stroke.Thick,
			[AvatarSize.Medium] = data.Stroke.Thick,
			[AvatarSize.Large] = data.Stroke.Thicker,
			[AvatarSize.XLarge] = data.Stroke.Thicker,
			[AvatarSize.Pictogram] = data.Stroke.Thicker,
		},

		sizeStrokes = sizeStrokes,
	}
end

return function(p, key, key2, backgroundStyle, flag: boolean)
	local variants = VariantsContext.useVariants("Avatar", variantsFactory, p)

	local isActive = not flag and (key2 == UserPresence.Active or key2 == UserPresence.Away)
	local v
	if not flag and key2 == UserPresence.InExperience then
		v = p.Color.System.Emphasis
	else
		v = backgroundStyle
	end

	local thickness = if flag then variants.iconSizeStrokes[key] else variants.sizeStrokes[key]
	return composeStyleVariant(variants.common, variants.sizes[key], variants.presence[key2], {
		container = {
			stroke = if v
				then {
					Color = indexBindable(v, "Color3"),
					Transparency = indexBindable(v, "Transparency"),
					Thickness = thickness,
				}
				else nil,

			backgroundStyle = backgroundStyle,
		},
		statusIndicator = { isVisible = isActive },
	})
end