local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local useStyleSheet = require(Foundation.Providers.Style.StyleSheetContext).useStyleSheet
local Breakpoint = require(Foundation.Enums.Breakpoint)
local createGridStyleRules = require(script.Parent.createGridStyleRules)
local getGridMetrics = require(Foundation.Utility.getGridMetrics)
local useResponsive = require(Foundation.Providers.Responsive.useResponsive)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = { containerWidth = 0 }

local function GridStyleSheet(p)
	local result = withDefaults(p, v)
	local ref = React.useRef(nil)
	local responsive = useResponsive()
	local styleSheet = useStyleSheet()
	local breakpoint = responsive.config.breakpoint
	local grid = responsive.config.grid

	local entry = breakpoint.order[#breakpoint.order]
	local column = grid.columns[entry]
	local breakpoint2 = result.breakpoint or entry

	local containerWidth = math.max(1, result.containerWidth)

	local gridStyleRules = React.useMemo(function()
		return createGridStyleRules(responsive.config)
	end, { responsive.config })

	local children = React.useMemo(function()
		return Dash.join(gridStyleRules.baseRules, gridStyleRules.rulesByBreakpoint[breakpoint2])
	end, { gridStyleRules, breakpoint2 })

	React.useLayoutEffect(function()
		if ref.current then
			local column2 = grid.columns[breakpoint2]

			for i = 0, column do
				local min = math.min(i, column2)
				local gridMetrics = getGridMetrics(responsive.config, breakpoint2, containerWidth, min)
				local vector2 = Vector2.new(gridMetrics.cellWidth, 0)
				local vector2_2 = Vector2.new(gridMetrics.cellWidth, math.huge)

				ref.current:SetAttribute("Col" .. i, gridMetrics.cellSize)
				ref.current:SetAttribute("ColMin" .. i, vector2)
				ref.current:SetAttribute("ColMax" .. i, vector2_2)
			end
		end
	end, { responsive.config, containerWidth, breakpoint2 })

	React.useLayoutEffect(function()
		if ref.current then
			ref.current:SetDerives({ styleSheet })
		end
	end, { styleSheet })

	return React.createElement(React.Fragment, nil, {
		GridStyleSheet = React.createElement("StyleSheet", { ref = ref }, children),
		GridStyleLink = React.createElement("StyleLink", { StyleSheet = ref.current }),
	})
end

return React.memo(GridStyleSheet)