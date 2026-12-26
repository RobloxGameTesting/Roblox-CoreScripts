local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local useForwardRef = require(parent.ReactUtils).useForwardRef
local StyleRule = require(Foundation.StyleSheet.StyleRule)
local useStyleSheet = require(Foundation.Providers.Style.StyleSheetContext).useStyleSheet
local Breakpoint = require(Foundation.Enums.Breakpoint)
local BreakpointShortName = require(Foundation.Enums.BreakpointShortName)
local useResponsive = require(Foundation.Providers.Responsive.useResponsive)

local function GridDebugStyleSheet(props, p)
	local responsive = useResponsive()
	local styleSheet = useStyleSheet()
	local styleSheet2, setStyleSheet = React.useState(nil)
	local ref = useForwardRef(p, setStyleSheet)

	local breakpoint = responsive.config.breakpoint
	local grid = responsive.config.grid

	local entry = breakpoint.order[#breakpoint.order]
	local propsBreakpoint = props.breakpoint or entry

	local children = React.useMemo(function()
		local shortName = breakpoint.shortNames[propsBreakpoint]
		local column = grid.columns[propsBreakpoint]
		local children = {}

		for i = 0, column do
			local selector = if shortName then `.{shortName}-col-{i}` else `.col-{i}`
			children[`DebugColColor${i}`] = React.createElement(StyleRule, {
				Selector = selector,
				properties = {
					BackgroundColor3 = Color3.fromRGB(
						math.floor(i / math.max(1, column) * 255),
						math.floor((1 - i / math.max(1, column)) * 255),
						math.floor(i % 3 / 2 * 255)
					),
				},
			})
		end

		return children
	end, { propsBreakpoint, breakpoint, grid })

	React.useLayoutEffect(function()
		if styleSheet2 then
			styleSheet2:SetDerives({ styleSheet })
		end
	end, { styleSheet2, styleSheet })

	return React.createElement(React.Fragment, nil, {
		GridDebugStyleSheet = React.createElement("StyleSheet", { ref = ref }, children),
		GridDebugStyleLink = React.createElement("StyleLink", { StyleSheet = styleSheet2 }),
	})
end

return React.memo(React.forwardRef(GridDebugStyleSheet))