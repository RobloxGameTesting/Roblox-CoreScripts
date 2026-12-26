local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Foundation = require(parent.Foundation)
local AppComposition = require(parent.AppComposition)
local SharedFlags = require(parent.SharedFlags)

local Breakpoint = Foundation.Enums.Breakpoint
local resolveBreakpoint = AppComposition.resolveBreakpoint
local FFlagEnableSplitPane = SharedFlags.FFlagEnableSplitPane

local Large = Breakpoint.Large

local dict = {
	[Breakpoint.XSmall] = 1,
	[Breakpoint.Small] = 2,
	[Breakpoint.Medium] = 3,
	[Breakpoint.Large] = 4,
	[Breakpoint.XLarge] = 5,
	[Breakpoint.XXLarge] = 6,
}

local function isBreakpointAtLeast(breakpoint, large): boolean -- 1 equivalent call inferred from this helper
	return (dict[breakpoint] or 0) >= (dict[large] or 0)
end

local function isSplitEnabledForWidth(x: number): boolean
	return x >= 800
end

local function shouldDefaultToCollapsed(p: number): boolean
	if not FFlagEnableSplitPane then
		return false
	end
	return not isBreakpointAtLeast(resolveBreakpoint(p), Large) -- inferred equivalent call
end

return {
	isSplitEnabledForWidth = isSplitEnabledForWidth,
	shouldDefaultToCollapsed = shouldDefaultToCollapsed,
}