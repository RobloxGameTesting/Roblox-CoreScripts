local Foundation = script:FindFirstAncestor("Foundation")

local Breakpoint = require(Foundation.Enums.Breakpoint)
local ResponsiveContext = require(Foundation.Providers.Responsive.ResponsiveContext)
local Types = require(Foundation.Components.Types)
local useBreakpoint = require(script.Parent.useBreakpoint)
local useResponsive = require(Foundation.Providers.Responsive.useResponsive)

local function useResponsiveValue(p, byShortName)
	local breakpoint = useBreakpoint(p)
	local responsive = useResponsive()
	local configBreakpoint = responsive.config.breakpoint
	local shortName = configBreakpoint.shortNames[breakpoint]

	return byShortName[shortName]
end

return useResponsiveValue