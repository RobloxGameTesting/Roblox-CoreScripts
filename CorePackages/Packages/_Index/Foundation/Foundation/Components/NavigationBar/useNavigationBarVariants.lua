local Foundation = script:FindFirstAncestor("Foundation")

local Breakpoint = require(Foundation.Enums.Breakpoint)
local BreakpointConfig = require(Foundation.Utility.Responsive.BreakpointConfig)
local Orientation = require(Foundation.Enums.Orientation)

local composeStyleVariant = require(Foundation.Utility.composeStyleVariant)

local Tokens = require(Foundation.Providers.Style.Tokens)

local VariantsContext = require(Foundation.Providers.Style.VariantsContext)

local Types = require(Foundation.Components.Types)

local function variantsFactory(props)
	local v = {
		container = { tag = "auto-xy" },
		capsule = {
			tag = "auto-xy padding-y-xxsmall stroke-standard stroke-position-outer stroke-default radius-circle bg-over-media-100",
		},

		tabs = { tag = "col auto-xy padding-y-xxsmall" },
		tab = { tag = "size-1200-0 auto-y" },
		tabContent = { tag = "align-y-center" },

		indicator = {
			tag = "radius-circle",
			backgroundStyle = props.Color.Shift.Shift_200,
			overhang = props.Padding.XXSmall,
			inset = props.Padding.XXSmall,
		},
	}

	return {
		common = {
			tabContent = { tag = "col align-x-center" },
			media = { tag = "size-600" },
			label = {
				tag = "size-full-0 auto-y text-caption-small text-align-x-center text-truncate-end content-emphasis",
			},

			indicator = { overhang = 0, inset = 0 },
		},
		orientation = {
			[Orientation.Horizontal] = {
				tab = { tag = "fill auto-y" },
			},

			[Orientation.Vertical] = v,
		},
		docked = {
			[true] = {
				container = {
					tag = "size-full-0 auto-y",
					backgroundStyle = props.Color.Common.NavigationBar,
				},
				tabs = {
					tag = "row gap-small position-top-center anchor-top-center size-full-0 auto-y margin-x-small",
					sizeConstraint = { MaxSize = Vector2.new(BreakpointConfig.widths[Breakpoint.Small], math.huge) },
				},
				tabContent = {
					tag = "gap-xxsmall size-full-0 auto-y",
					padding = {
						top = UDim.new(0, props.Padding.XXSmall + props.Padding.Small),
						bottom = UDim.new(0, props.Padding.XXSmall + props.Padding.Small),
					},
				},
				indicator = {
					tag = "radius-circle bg-system-contrast",
					thickness = props.Size.Size_50,
					ZIndex = 3,
				},
			},
			[false] = {
				container = { tag = "size-full-0 auto-y margin-x-small" },
				capsule = {
					tag = "position-top-center anchor-top-center size-full-0 auto-y padding-x-medium padding-y-xsmall stroke-standard stroke-default radius-circle bg-over-media-100",
				},
				tabs = {
					tag = "size-full-0 auto-y",
					layout = {
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, props.Size.Size_150),
						SortOrder = Enum.SortOrder.LayoutOrder,
					},
				},
				tabContent = { tag = "align-y-center" },
				indicator = {
					tag = "radius-circle",
					backgroundStyle = props.Color.Shift.Shift_200,
					overhang = props.Size.Size_200,
				},
			},
		},
		labels = {
			[true] = {
				tabContent = { tag = "gap-xsmall size-full-1400" },
			},

			[false] = {
				tabContent = { tag = "size-full-1200" },
			},
		},
	}
end

return function(p, key, flag: boolean, flag2: boolean)
	local variants = VariantsContext.useVariants("NavigationBar", variantsFactory, p)
	local isVertical = key == Orientation.Vertical
	return composeStyleVariant(
		variants.common,
		variants.orientation[key],
		if isVertical then {} else variants.docked[flag],
		if isVertical or not flag then variants.labels[flag2 and not isVertical] else {}
	)
end