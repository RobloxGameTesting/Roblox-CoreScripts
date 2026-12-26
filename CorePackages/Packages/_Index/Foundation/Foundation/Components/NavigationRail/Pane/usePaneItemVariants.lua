local Foundation = script:FindFirstAncestor("Foundation")

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local Types = require(Foundation.Components.Types)
local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function depthIndents(p) -- 2 equivalent calls inferred from this helper
	return {
		p.Size.Size_300,
		p.Size.Size_800,
		p.Size.Size_1300,
	}
end

local function variantsFactory(p)
	local function indent(offset: number)
		return {
			container = {
				padding = {
					left = UDim.new(0, offset),
					right = UDim.new(0, p.Size.Size_300),
				},
			},
		}
	end

	local common = {
		container = { tag = "row align-y-center gap-small size-full-1000 radius-medium clip" },
		text = { tag = "fill auto-y text-body-medium text-align-x-left text-truncate-end" },
	}
	local offsets = depthIndents(p) -- inferred equivalent call
	local depths = {}
	for i, offset in offsets do
		depths[i - 1] = indent(offset)
	end

	return {
		common = common,
		depths = depths,
		active = {
			[false] = {
				text = { tag = "content-default" },
			},
			[true] = {
				container = { tag = "bg-shift-200" },
				text = { tag = "content-emphasis" },
			},
		},
	}
end

return function(p, value: number, flag: boolean)
	local variants = VariantsContext.useVariants("NavigationRailPaneItem", variantsFactory, p)
	local max = #depthIndents(p) - 1 -- inferred equivalent call
	return composeStyleVariant(variants.common, variants.depths[math.clamp(value, 0, max)], variants.active[flag])
end