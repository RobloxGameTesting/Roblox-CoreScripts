local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local Navigation = require(parent.Navigation)
local SharedFlags = require(parent.SharedFlags)

local isSupportPaneScreen = require(script.Parent.isSupportPaneScreen)

local FFlagEnableSplitPaneStackFallbackFix = SharedFlags.FFlagEnableSplitPaneStackFallbackFix

local function getTopOpaqueScreenIndex(list, flag: boolean, flag2: boolean): number
	local v = (not FFlagEnableSplitPaneStackFallbackFix or flag2) and not flag
	for i = #list, 1, -1 do
		local item = list[i]
		if v and isSupportPaneScreen(item) then
			continue
		end
		local options = item.descriptor.options
		if not options.transparent and not options.overlayEnabled then
			return i
		end
	end
	return 0
end

return getTopOpaqueScreenIndex