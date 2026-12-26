local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Breakpoint = require(Foundation.Enums.Breakpoint)
local GridStyleSheet = require(script.Parent.GridStyleSheet)
local React = require(parent.React)
local ResponsiveContext = require(Foundation.Providers.Responsive.ResponsiveContext)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getGridMetrics = require(Foundation.Utility.getGridMetrics)
local useBreakpoint = require(Foundation.Providers.Responsive.Hooks.useBreakpoint)
local useResponsive = require(Foundation.Providers.Responsive.useResponsive)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local byAlign = {
	[Enum.ItemLineAlignment.Start] = "items-start",
	[Enum.ItemLineAlignment.Center] = "items-center",
	[Enum.ItemLineAlignment.End] = "items-end",
}

local options = {
	tag = "size-full-0 auto-y",
	align = Enum.ItemLineAlignment.Start,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Wraps = true,
	testId = "--foundation-grid",
}

local function Grid(p, ref)
	local result = withDefaults(p, options)
	local responsive = useResponsive()
	local state, ref2 = React.useState(nil)
	local breakpoint, v = useBreakpoint(state)
	local gridMetrics = getGridMetrics(responsive.config, breakpoint, v.X)
	local width = responsive.config.breakpoint.widths[Breakpoint.XLarge]
	local entry = byAlign[result.align]

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = result.tag,
			ref = ref,
		}),
		{
			GridMeasure = React.createElement(View, { ref = ref2, tag = "size-full-0" }, {
				GridMeasureSizeConstraint = React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(width, math.huge),
				}),
			}),
			GridAlignment = React.createElement(View, {
				tag = `col flex-x-fill size-full-0 auto-y {entry}`,
			}, {
				GridStyleSheet = React.createElement(GridStyleSheet, {
					breakpoint = breakpoint,
					containerWidth = v.X,
				}),
				Grid = React.createElement(View, {
					tag = "auto-y",
					Size = UDim2.fromOffset(v.X, 0),
					layout = {
						Padding = if not result.Wraps then UDim.new(0, gridMetrics.gutterWidth) else nil,
						SortOrder = result.SortOrder,
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalFlex = if result.Wraps then Enum.UIFlexAlignment.SpaceBetween else nil,
						Wraps = result.Wraps,
					},
				}, {
					GridSizeConstraint = React.createElement("UISizeConstraint", {
						MaxSize = Vector2.new(width, math.huge),
					}),
					GridMargin = React.createElement("UIPadding", {
						PaddingLeft = UDim.new(0, gridMetrics.margin),
						PaddingRight = UDim.new(0, gridMetrics.margin),
					}),
				}, result.children),
			}),
		}
	)
end

return React.memo(React.forwardRef(Grid))