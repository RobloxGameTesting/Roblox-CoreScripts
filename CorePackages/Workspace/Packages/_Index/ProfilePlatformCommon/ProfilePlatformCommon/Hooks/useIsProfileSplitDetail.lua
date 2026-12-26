local ProfilePlatformCommon = script:FindFirstAncestor("ProfilePlatformCommon")
local parent = ProfilePlatformCommon.Parent

local useSignalState = require(parent.SignalsReact).useSignalState

local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local SplitPane = if FFlagEnableSplitPane then require(parent.SplitPane) else nil

return function(): boolean
	if not FFlagEnableSplitPane then
		return false
	end

	local store = SplitPane.SplitPaneStore.getStore()
	local signalState = useSignalState(store.getSupportPaneModeIfActive)

	return signalState ~= nil and SplitPane.SplitPaneVariant.getProfileSplitPaneEligibility(signalState) ~= nil
end