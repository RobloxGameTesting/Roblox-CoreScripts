local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local AppSplitView = require(parent.AppSplitView)
local Responsive = require(parent.Responsive)

local SplitPaneStore = require(script.Parent.Parent.Stores.SplitPaneStore)

local SupportPaneMode = AppSplitView.Enums.SupportPaneMode

local function resolveOpenedMode(preferredInputType) -- 1 equivalent call inferred from this helper
	if preferredInputType == Responsive.Input.Directional then
		return SupportPaneMode.Expanded
	end

	return SupportPaneMode.Normal
end

local function resolveInputChangedMode(input)
	if input == Responsive.Input.Directional then
		return SupportPaneMode.Expanded
	end

	return SplitPaneStore.getStore().getSupportPaneMode()
end

local function expandSupportPaneIfCollapsed()
	local store = SplitPaneStore.getStore()
	if store.getSupportPaneModeIfActive(false) == SupportPaneMode.Collapsed then
		local preferredInputType = Responsive.GetInputModeStore(false).getPreferredInputType(false)
		store.setTemporarySupportPaneMode(resolveOpenedMode(preferredInputType)) -- inferred equivalent call
	end
end

return {
	resolveOpenedMode = resolveOpenedMode,
	resolveInputChangedMode = resolveInputChangedMode,
	expandSupportPaneIfCollapsed = expandSupportPaneIfCollapsed,
}