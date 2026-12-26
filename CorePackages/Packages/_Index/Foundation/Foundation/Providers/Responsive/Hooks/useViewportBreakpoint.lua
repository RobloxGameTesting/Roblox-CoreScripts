local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Breakpoint = require(Foundation.Enums.Breakpoint)
local Flags = require(Foundation.Utility.Flags)
local ViewportBreakpointContext = require(Foundation.Providers.Overlay.ViewportBreakpointContext)
local useBreakpoint = require(Foundation.Providers.Responsive.Hooks.useBreakpoint)
local useResponsive = require(Foundation.Providers.Responsive.useResponsive)
local useScreen = require(Foundation.Providers.Overlay.useScreen)

local function useViewportBreakpoint()
	local screen = useScreen()

	if Flags.FoundationSharedViewportBreakpoint then
		local viewportBreakpoint = React.useContext(ViewportBreakpointContext)
		local breakpoint = useResponsive().config.breakpoint

		local viewportBreakpoint2
		if
			viewportBreakpoint
			and viewportBreakpoint.screen == screen
			and viewportBreakpoint.breakpointConfig == breakpoint
		then
			viewportBreakpoint2 = viewportBreakpoint
		end

		local register = if viewportBreakpoint2 then viewportBreakpoint2.register else nil

		React.useLayoutEffect(function()
			return if register then register() else nil
		end, { register })

		local breakpoint2 = useBreakpoint(if viewportBreakpoint2 then nil else screen)

		return if viewportBreakpoint2 then viewportBreakpoint2.breakpoint else breakpoint2
	end
	local breakpoint = useBreakpoint(screen)

	return breakpoint
end

return useViewportBreakpoint