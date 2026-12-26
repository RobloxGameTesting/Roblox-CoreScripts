local Foundation = script:FindFirstAncestor("Foundation")

local Breakpoint = require(Foundation.Enums.Breakpoint)
local constants = require(Foundation.Components.HeaderBar.constants)
local useTokens = require(Foundation.Providers.Style.useTokens)
local useViewportBreakpoint = require(Foundation.Providers.Responsive.Hooks.useViewportBreakpoint)

local function useHeaderBarHeight()
	local tokens = useTokens()
	local viewportBreakpoint = useViewportBreakpoint()

	return tokens.Size[`Size_{constants.SIZE_BY_BREAKPOINT[viewportBreakpoint]}`]
end

return useHeaderBarHeight