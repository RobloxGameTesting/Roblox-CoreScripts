local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Navigation = require(parent.Navigation)
local SharedFlags = require(parent.SharedFlags)

local isSupportPaneScreen = require(script.Parent.isSupportPaneScreen)
local useSplitLayoutStatus = require(script.Parent.Parent.Hooks.useSplitLayoutStatus)

local FFlagEnableSplitPaneStackFallbackFix = SharedFlags.FFlagEnableSplitPaneStackFallbackFix
local FFlagSplitPaneIneligibleStackFallback = SharedFlags.FFlagSplitPaneIneligibleStackFallback

local function isLiftableOverlayScreen(p): boolean
	local options = p.descriptor.options
	if options == nil or not options.transparent or options.overlayEnabled then
		return false
	end
	return options.splitPaneEligibility == nil
end

local function getTopEligibleIndex(list): number
	for i = #list, 1, -1 do
		local options = list[i].descriptor.options
		if options ~= nil and options.splitPaneEligibility ~= nil then
			return i
		end
	end
	return 0
end

local function isScreenSkippedByStack(p, data): boolean
	if data == nil or data.isSplitLayoutEnabled or not isSupportPaneScreen(p) then
		return false
	end
	if FFlagEnableSplitPaneStackFallbackFix and not data.wasSplitPaneAvailable then
		return false
	end
	return not (FFlagSplitPaneIneligibleStackFallback and not data.isSplitEnabled)
end

return {
	isLiftableOverlayScreen = isLiftableOverlayScreen,
	getTopEligibleIndex = getTopEligibleIndex,
	isScreenSkippedByStack = isScreenSkippedByStack,
}