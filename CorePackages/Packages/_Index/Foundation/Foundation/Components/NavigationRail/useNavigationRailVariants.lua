local Foundation = script:FindFirstAncestor("Foundation")

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local function variantsFactory(p)
	local v = p.Size.Size_100 * 64
	local size_1800 = p.Size.Size_1800

	return {
		common = {
			block = { tag = "col size-full-0 auto-y" },
			body = { tag = "fill size-full-0" },

			column = { tag = "col flex-y-between auto-y" },
			container = { tag = "clip" },

			content = { tag = "col clip" },
			edge = {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
			},
			footerItems = {
				tag = "col gap-small size-full-0 auto-y padding-x-medium padding-bottom-small padding-top-xxsmall",
			},

			header = { tag = "col size-full-0 auto-y padding-x-medium padding-y-small" },

			items = {
				heldWidth = v - 2 * p.Size.Size_300,
				tag = "col gap-small size-full-0 auto-y padding-x-medium",
			},

			labeledFooterItems = { tag = "col gap-small size-full-0 auto-y padding-bottom-small" },
			labeledList = { tag = "col gap-small size-full-0 auto-y" },
			widths = {
				collapsed = size_1800,
				expanded = v,
			},
		},
		collapsed = {
			[false] = {
				container = { width = v },
			},
			[true] = {
				container = { width = size_1800 },
			},
		},
	}
end

return function(p, flag: boolean)
	local variants = VariantsContext.useVariants("NavigationRail", variantsFactory, p)
	return composeStyleVariant(variants.common, variants.collapsed[flag])
end