local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Breakpoint = require(Foundation.Enums.Breakpoint)
local BreakpointShortName = require(Foundation.Enums.BreakpointShortName)
local React = require(parent.React)
local ResponsiveContext = require(Foundation.Providers.Responsive.ResponsiveContext)
local StyleRule = require(Foundation.StyleSheet.StyleRule)

local function createGridStyleRule(p: number, p2)
	local text = if p2 then `.{p2}-col-{p}` else `.col-{p}`
	return React.createElement(StyleRule, {
		Selector = `{text} ::UISizeConstraint`,
		properties = {
			MinSize = `$ColMin{p}`,
			MaxSize = `$ColMax{p}`,
		},
	})
end

local function createGridStyleRules(p)
	local breakpoint = p.breakpoint
	local grid = p.grid
	local key = breakpoint.order[#breakpoint.order]
	local column = grid.columns[key]
	local rulesByBreakpoint = {}

	local baseRules = {}
	for i = 0, column do
		baseRules[`Col{i}`] = createGridStyleRule(i)

		if i == 0 then
			baseRules.ColVisible0 = React.createElement(StyleRule, {
				Selector = ".col-0",
				properties = { Visible = false },
			})
		end
	end

	for _, v in breakpoint.order do
		local shortName = breakpoint.shortNames[v]
		local column2 = grid.columns[v]
		local children = {}

		for i = 0, column2 do
			children[`{v}Col{i}`] = createGridStyleRule(i, shortName)

			if i == 0 then
				children[`{v}ColVisible0`] = React.createElement(StyleRule, {
					Selector = `.{shortName}-col-0`,
					properties = { Visible = false },
				})
			end
		end

		rulesByBreakpoint[v] = children
	end

	return {
		baseRules = baseRules,
		rulesByBreakpoint = rulesByBreakpoint,
	}
end

return createGridStyleRules