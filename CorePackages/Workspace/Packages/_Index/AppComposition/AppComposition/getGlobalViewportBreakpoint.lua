local AppComposition = script:FindFirstAncestor("AppComposition")
local parent = AppComposition.Parent
local Display = require(parent.Display)
local Signals = require(parent.Signals)
local Foundation = require(parent.Foundation)
local FFlagAppCompositionContainerWidth = require(parent.SharedFlags).FFlagAppCompositionContainerWidth

local createBreakpointComputed = require(AppComposition.createBreakpointComputed)
local resolveBreakpoint = require(AppComposition.resolveBreakpoint)

if FFlagAppCompositionContainerWidth then
	return (createBreakpointComputed(function(p)
		return Display.GetDisplayStore(p).getDesignSpaceViewportWidth(p)
	end))
end
local computed = Signals.createComputed(function(p)
	local displayStore = Display.GetDisplayStore(p)
	local designSpaceViewportWidth = displayStore.getDesignSpaceViewportWidth(p)
	return resolveBreakpoint(designSpaceViewportWidth)
end)

return computed