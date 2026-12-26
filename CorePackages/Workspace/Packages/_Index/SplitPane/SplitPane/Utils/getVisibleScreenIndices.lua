local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local AppSplitView = require(parent.AppSplitView)
local Navigation = require(parent.Navigation)

local isSupportPaneScreen = require(script.Parent.isSupportPaneScreen)
local stackScreenRules = require(script.Parent.stackScreenRules)
local useSplitLayoutStatus = require(script.Parent.Parent.Hooks.useSplitLayoutStatus)

local SupportPaneMode = AppSplitView.Enums.SupportPaneMode

local function isOpaqueScreen(descriptor): boolean -- 1 equivalent call inferred from this helper
	local options = descriptor.options
	return options == nil or not options.transparent and not options.overlayEnabled
end

local function getVisibleScreenIndices(list, data)
	local visibleScreenIndices = {}
	local isSplitEnabled = data ~= nil and data.isSplitLayoutEnabled and data.isSplitEnabled
	local isRouteActiveOnPane = isSplitEnabled and data.isRouteActiveOnPane
	local paneIndices = if isRouteActiveOnPane then data.paneIndices else {}
	local supportPaneMode = if isSplitEnabled then data.supportPaneMode else nil

	if isRouteActiveOnPane and supportPaneMode ~= SupportPaneMode.Collapsed and #paneIndices > 0 then
		visibleScreenIndices[paneIndices[#paneIndices]] = true
	end

	local isExpanded = isRouteActiveOnPane and supportPaneMode == SupportPaneMode.Expanded
	local topEligibleIndex = stackScreenRules.getTopEligibleIndex(list)

	for i = #list, 1, -1 do
		local item = list[i]
		if table.find(paneIndices, i) ~= nil or stackScreenRules.isScreenSkippedByStack(item, data) then
			continue
		end

		if isSplitEnabled and stackScreenRules.isLiftableOverlayScreen(item) then
			if i > topEligibleIndex then
				visibleScreenIndices[i] = true
			end
		elseif not isExpanded then
			visibleScreenIndices[i] = true
			if isOpaqueScreen(item.descriptor) or isSplitEnabled and isSupportPaneScreen(item) then -- inferred equivalent call
				isExpanded = true
			end
		elseif i <= topEligibleIndex or not isSplitEnabled then
			break
		end
	end

	return visibleScreenIndices
end

return getVisibleScreenIndices