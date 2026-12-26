local ProfilePlatformCommon = script:FindFirstAncestor("ProfilePlatformCommon")
local parent = ProfilePlatformCommon.Parent

local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local FormFactor = require(parent.FormFactor)
local formFactor = FormFactor.Enums.FormFactor
local useSignalState = require(parent.SignalsReact).useSignalState

local useProfileCardWidth = require(script.Parent.useProfileCardWidth)

local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane
local SplitPane = if FFlagEnableSplitPane then require(parent.SplitPane) else nil

return function(flag: boolean?)
	local result = useSelector(function(p)
		return p.FormFactor
	end)

	local flag2 = false
	if FFlagEnableSplitPane then
		local store = SplitPane.SplitPaneStore.getStore()
		local signalState = useSignalState(store.getSupportPaneModeIfActive)
		flag2 = signalState ~= nil and SplitPane.SplitPaneVariant.getProfileSplitPaneEligibility(signalState) ~= nil
	end
	local profileCardWidth = useProfileCardWidth()

	if not flag or result ~= formFactor.WIDE or flag2 then
		return nil
	end

	return profileCardWidth
end