local parent = script.Parent
local Foundation = script:FindFirstAncestor("Foundation")
local foundationParent = Foundation.Parent
local React = require(foundationParent.React)

local BreakpointConfig = require(Foundation.Utility.Responsive.BreakpointConfig)
local GridConfig = require(Foundation.Utility.Responsive.GridConfig)
local ResponsiveContext = require(parent.ResponsiveContext)

local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	config = {
		breakpoint = BreakpointConfig,
		grid = GridConfig,
	},
}

local function ResponsiveProvider(props)
	local value = React.useMemo(function()
		return { config = withDefaults(props.config or {}, v.config) }
	end, { props.config })

	return React.createElement(ResponsiveContext.Provider, { value = value }, props.children)
end

return ResponsiveProvider