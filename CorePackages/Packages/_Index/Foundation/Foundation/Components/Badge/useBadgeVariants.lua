local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BadgeVariant = require(Foundation.Enums.BadgeVariant)
local Dash = require(parent.Dash)

local BadgeShape = require(Foundation.Enums.BadgeShape)

local BadgeSize = require(Foundation.Enums.BadgeSize)

local IconPosition = require(Foundation.Enums.IconPosition)

local IconSize = require(Foundation.Enums.IconSize)

local Types = require(Foundation.Components.Types)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Flags = require(Foundation.Utility.Flags)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

function variantsFactory(data)
	local common = {
		container = { tag = "row align-x-center align-y-center auto-xy" },
		text = { tag = "auto-xy text-align-x-left text-truncate-split" },
	}

	local variants = {
		[BadgeVariant.Alert] = {
			container = {
				backgroundStyle = {
					Color3 = data.Color.System.Alert.Color3,
					Transparency = 0.8,
				},
			},
			content = { style = data.Color.Content.Emphasis },
			icon = { style = data.Color.System.Alert },
		},
		[BadgeVariant.Success] = {
			container = {
				backgroundStyle = {
					Color3 = data.Color.System.Success.Color3,
					Transparency = 0.8,
				},
			},
			content = { style = data.Color.Content.Emphasis },
			icon = { style = data.Color.System.Success },
		},
		[BadgeVariant.Warning] = {
			container = {
				backgroundStyle = {
					Color3 = data.Color.System.Warning.Color3,
					Transparency = 0.8,
				},
			},
			content = { style = data.Color.Content.Emphasis },
			icon = { style = data.Color.System.Warning },
		},
		[BadgeVariant.Contrast] = {
			container = { backgroundStyle = data.Color.System.Contrast },
			content = { style = data.Inverse.Content.Emphasis },
			icon = { style = data.Inverse.Content.Emphasis },
		},
		[BadgeVariant.Standard] = {
			container = { backgroundStyle = data.Color.ActionStandard.Background },
			content = { style = data.Color.ActionStandard.Foreground },
			icon = { style = data.Color.ActionStandard.Foreground },
		},
		[BadgeVariant.Neutral] = nil,
		[BadgeVariant.OverMedia] = {
			container = {
				backgroundStyle = if Flags.FoundationBadgeOverMediaAdaptive
					then data.Color.OverMedia.OverMedia_0
					else data.LightMode.Surface.Surface_100,
				stroke = if Flags.FoundationBadgeOverMediaAdaptive
					then nil
					else {
						Color = data.LightMode.Stroke.Default.Color3,
						Transparency = data.LightMode.Stroke.Default.Transparency,
					},
			},
			content = {
				style = if Flags.FoundationBadgeOverMediaAdaptive
					then data.Inverse.OverMedia.OverMedia_0
					else data.LightMode.Content.Emphasis,
			},
			icon = {
				style = if Flags.FoundationBadgeOverMediaAdaptive
					then data.Inverse.OverMedia.OverMedia_0
					else data.LightMode.Content.Emphasis,
			},
		},
		[BadgeVariant.OverMediaWhite] = {
			container = {
				backgroundStyle = data.LightMode.Surface.Surface_100,
				stroke = {
					Color = data.LightMode.Stroke.Default.Color3,
					Transparency = data.LightMode.Stroke.Default.Transparency,
				},
			},
			content = { style = data.LightMode.Content.Emphasis },
			icon = { style = data.LightMode.Content.Emphasis },
		},
		[BadgeVariant.Emphasis] = {
			container = { backgroundStyle = data.Color.System.Emphasis },
			content = { style = data.DarkMode.Content.Emphasis },
			icon = { style = data.DarkMode.Content.Emphasis },
		},
	}

	local sizes = {
		[BadgeSize.XSmall] = {
			container = { tag = "gap-xxsmall size-0-400 padding-x-xsmall" },
			text = { tag = "text-caption-small" },
			icon = { size = IconSize.XSmall },
		},
		[BadgeSize.Small] = {
			container = { tag = "gap-xsmall size-0-600 padding-x-small" },
			text = { tag = "text-caption-medium" },
			icon = { size = IconSize.XSmall },
		},

		[BadgeSize.Medium] = {
			container = { tag = "gap-xsmall size-0-600 padding-x-small" },
			text = { tag = "text-caption-medium" },
			icon = { size = IconSize.XSmall },
		},
	}

	return {
		common = common,
		variants = variants,
		shapes = {
			[BadgeShape.Pill] = { container = { tag = "radius-circle" } },
			[BadgeShape.Box] = { container = { tag = "radius-small" } },
		},

		sizes = sizes,
		iconPlacement = {
			[IconPosition.Left] = {
				text = { tag = "padding-right-xsmall" },
			},
			[IconPosition.Right] = {
				text = { tag = "padding-left-xsmall" },
			},
			[Dash.None] = {
				text = { tag = "padding-x-xsmall" },
			},
		},
	}
end

return function(p, key, key2, key3, p2)
	local variants = VariantsContext.useVariants("Badge", variantsFactory, p)
	return composeStyleVariant(
		variants.common,
		variants.variants[key],
		variants.shapes[key2],
		variants.sizes[key3],
		variants.iconPlacement[p2 or Dash.None]
	)
end