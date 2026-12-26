local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local VoiceStateContext = require(RobloxGui.Modules.VoiceChat.VoiceStateContext)
local ChatSelector = require(RobloxGui.Modules.ChatSelector)
local TopBar = require(RobloxGui.Modules.TopBar)

local FFlagMoveTraversalButtonToSideSheet = InExperienceSideSheet.Flags.FFlagMoveTraversalButtonToSideSheet

local SideSheetTraversalButtonContainer =
	if FFlagMoveTraversalButtonToSideSheet then require(script.SideSheetTraversalButtonContainer) else nil

local FIntSideSheetLoadBehavior = InExperienceSideSheet.Flags.FIntSideSheetLoadBehavior

local function createSideSheet()
	return InExperienceSideSheet.createSideSheet({ VoiceStateContext.Provider }, {
		ChatSelector = ChatSelector,
		TraversalButton = SideSheetTraversalButtonContainer,
	}, TopBar.store)
end

local sideSheet
if FIntSideSheetLoadBehavior == InExperienceSideSheet.Constants.SideSheetLoadBehavior.Startup then
	sideSheet = createSideSheet()
else
	InExperienceSideSheet.scheduleSideSheetCreation(createSideSheet)
end

return sideSheet