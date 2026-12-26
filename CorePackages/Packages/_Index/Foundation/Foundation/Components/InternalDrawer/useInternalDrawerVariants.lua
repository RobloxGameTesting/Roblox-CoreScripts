local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local InternalDrawerLayout = require(Foundation.Enums.InternalDrawerLayout)
local InternalDrawerSide = require(Foundation.Enums.InternalDrawerSide)
local Tokens = require(Foundation.Providers.Style.Tokens)
local Types = require(Foundation.Components.Types)
local VariantsContext = require(Foundation.Providers.Style.VariantsContext)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function variantsFactory(props)
	return {
		common = {
			innerEdge = {
				backgroundStyle = props.Color.Stroke.Default,
				thickness = props.Stroke.Standard,
			},
			shadow = { tag = "shadow-overlay-300" },
		},

		layout = {
			[InternalDrawerLayout.FullBleed] = {
				surface = { margin = 0 },
				innerEdge = { isVisible = true },
			},

			[InternalDrawerLayout.Inset] = {
				surface = {
					tag = "stroke-standard stroke-default radius-large",
					margin = props.Padding.Medium,
				},
				innerEdge = { isVisible = false },
				shadow = { tag = "radius-large" },
			},
		},

		side = {
			[InternalDrawerSide.Start] = {
				surface = {
					tag = "anchor-top-left",
					anchorScaleX = 0,
					openOffsetSign = 1,
					hiddenOffsetSign = -1,
				},
				innerEdge = { tag = "position-top-right anchor-top-right" },
				shadow = { tag = "anchor-top-left" },
			},

			[InternalDrawerSide.End] = {
				surface = {
					tag = "anchor-top-left",
					anchorScaleX = 1,
					openOffsetSign = -1,
					hiddenOffsetSign = 1,
				},
				innerEdge = { tag = "position-top-left anchor-top-left" },
				shadow = { tag = "anchor-top-left" },
			},
		},
	}
end

local function useInternalDrawerVariants(a, b)
	local tokens = useTokens()
	local variants = VariantsContext.useVariants("InternalDrawer", variantsFactory, tokens)

	return React.useMemo(function()
		return composeStyleVariant(variants.common, variants.layout[a], variants.side[b])
	end, { variants, a, b })
end

return useInternalDrawerVariants