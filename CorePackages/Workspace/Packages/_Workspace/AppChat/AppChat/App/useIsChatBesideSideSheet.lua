local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local useSignalState = require(parent.SignalsReact).useSignalState
local FFlagKeepSideSheetOpenBesideMenu = require(parent.SharedFlags).FFlagKeepSideSheetOpenBesideMenu

local function useIsChatBesideSideSheet(): boolean
	if not FFlagKeepSideSheetOpenBesideMenu then
		return false
	end

	local connectDropdown = require(parent.InExperienceSideSheetStore.Constants).IntegrationIds.ConnectDropdown

	local getWindowShownBesideSideSheet = require(parent.InExperienceSideSheetStore.windowShownBesideSideSheet).getWindowShownBesideSideSheet

	return useSignalState(getWindowShownBesideSideSheet) == connectDropdown
end

return useIsChatBesideSideSheet