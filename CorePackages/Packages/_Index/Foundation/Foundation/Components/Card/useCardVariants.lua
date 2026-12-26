local Foundation = script:FindFirstAncestor("Foundation")

local CardDensity = require(Foundation.Enums.CardDensity)
local CardHeaderSize = require(Foundation.Enums.CardHeaderSize)
local CardHeight = require(Foundation.Enums.CardHeight)
local CardMediaPlacement = require(Foundation.Enums.CardMediaPlacement)
local CardVariant = require(Foundation.Enums.CardVariant)

local cardMediaLayout = require(script.Parent.cardMediaLayout)
local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)
local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(_)
	local common = {
		container = { tag = "clip" },
		content = { tag = "col auto-y" },
		children = { tag = "col gap-large size-full-0 auto-y" },
		actions = { tag = "row gap-small auto-xy" },
	}
	local densities = {
		[CardDensity.Compact] = {
			container = { tag = "radius-medium" },
			content = { tag = "padding-medium" },
			actionsPadding = { tag = "padding-medium" },
		},
		[CardDensity.Default] = {
			container = { tag = "radius-large" },
			content = { tag = "padding-large" },
			actionsPadding = { tag = "padding-large" },
		},
		[CardDensity.Comfortable] = {
			container = { tag = "radius-large" },
			content = { tag = "padding-xlarge" },
			actionsPadding = { tag = "padding-xlarge" },
		},
	}

	local headerSizes = {
		[CardHeaderSize.XXSmall] = {
			content = { tag = "gap-medium" },
		},
		[CardHeaderSize.XSmall] = {
			content = { tag = "gap-medium" },
		},
		[CardHeaderSize.Small] = {
			content = { tag = "gap-medium" },
		},
		[CardHeaderSize.Medium] = {
			content = { tag = "gap-large" },
		},
		[CardHeaderSize.Large] = {
			content = { tag = "gap-large" },
		},
	}

	local variants = {
		[CardVariant.Standard] = {
			container = { tag = "stroke-standard stroke-default" },
		},
		[CardVariant.Emphasis] = {
			container = { tag = "bg-shift-200" },
		},
	}

	local heights = {
		[CardHeight.Fit] = {
			container = { tag = "size-full-0 auto-y" },
			body = { tag = "size-full-0 auto-y" },
		},
		[CardHeight.Fill] = {
			container = { tag = "fill self-stretch size-full-0" },
			body = { tag = "size-full" },
		},
	}

	local v = {
		body = { tag = "row" },
		content = { tag = "fill" },
	}
	local v2 = {
		body = { tag = "col" },
		content = { tag = "size-full-0" },
	}
	local bodyByPlacement = {
		[CardMediaPlacement.Start] = v,
		[CardMediaPlacement.End] = v,
		[CardMediaPlacement.Bottom] = v2,
		[CardMediaPlacement.Background] = v2,
	}

	local function buildMediaByPlacement(key, tag: string, tag2: string, tag3: string)
		return {
			[CardMediaPlacement.Start] = { media = { tag = tag } },
			[CardMediaPlacement.End] = { media = { tag = tag2 } },
			[CardMediaPlacement.Bottom] = { media = { tag = tag3 } },
			[CardMediaPlacement.Background] = { media = { tag = `size-full {densities[key].container.tag}` } },
		}
	end

	return {
		common = common,
		densities = densities,
		headerSizes = headerSizes,
		variants = variants,
		heights = heights,
		bodyByPlacement = bodyByPlacement,
		mediaByDensity = {
			[CardDensity.Compact] = buildMediaByPlacement(
				CardDensity.Compact,
				"radius-left-medium",
				"radius-right-medium",
				"radius-bottom-medium"
			),
			[CardDensity.Default] = buildMediaByPlacement(
				CardDensity.Default,
				"radius-left-large",
				"radius-right-large",
				"radius-bottom-large"
			),
			[CardDensity.Comfortable] = buildMediaByPlacement(
				CardDensity.Comfortable,
				"radius-left-large",
				"radius-right-large",
				"radius-bottom-large"
			),
		},
	}
end

local function useCardVariants(p, key, key2, key3, key4, p2, flag: boolean)
	local variants = VariantsContext.useVariants("Card", variantsFactory, p)
	local density = variants.densities[key2]

	local key5 = if p2 then p2.placement else CardMediaPlacement.Bottom
	local styleVariant = composeStyleVariant(
		variants.common,
		density,
		variants.headerSizes[key3],
		variants.variants[key],
		variants.heights[key4],
		variants.bodyByPlacement[key5],
		variants.mediaByDensity[key2][key5]
	)

	if not flag then
		styleVariant = composeStyleVariant(styleVariant, { actions = density.actionsPadding })
	end

	return styleVariant
end

return useCardVariants