local VRService = game:GetService("VRService")
local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local Utility = require(RobloxGui.Modules.Settings.Utility)

local PlayerList = require(CorePackages.Workspace.Packages.PlayerList)

local parent = script.Parent

local FFlagPlayerListPersistVisibility = require(parent.Flags.FFlagPlayerListPersistVisibility)
local FStringPlayerListOverrideType = require(parent.Flags.FStringPlayerListOverrideType)
local isReskinConsoleMobileRoute = PlayerList.Common.isReskinConsoleMobileRoute

local FFlagLuaSupportMicroGamepadPreferredInput = require(CorePackages.Workspace.Packages.SharedFlags).FFlagLuaSupportMicroGamepadPreferredInput

local function isTouchOrGamepad(preferredInput) -- 1 equivalent call inferred from this helper
	return preferredInput == Enum.PreferredInput.Touch
		or preferredInput == Enum.PreferredInput.Gamepad
		or FFlagLuaSupportMicroGamepadPreferredInput and preferredInput == Enum.PreferredInput.MicroGamepad
end

local function isCurrentReskinConsoleMobileRoute(preferredInput) -- 1 equivalent call inferred from this helper
	return isReskinConsoleMobileRoute({
		displaySize = GuiService.ViewportDisplaySize,
		preferredInput = preferredInput,
	})
end

local function isSmallTouchScreen(preferredInput)
	if isCurrentReskinConsoleMobileRoute(preferredInput) then -- inferred equivalent call
		return true
	end
	local isSmall = GuiService.ViewportDisplaySize == Enum.DisplaySize.Small
	local isLarge = GuiService.ViewportDisplaySize == Enum.DisplaySize.Large
	local touchOrGamepad = isTouchOrGamepad(preferredInput) -- inferred equivalent call

	return Utility:IsSmallTouchScreen()
		or isLarge and touchOrGamepad
		or isSmall and touchOrGamepad
		or FStringPlayerListOverrideType == "mobile"
end

return function(p)
	local preferredInput = if p ~= nil then p else UserInputService.PreferredInput
	return not isSmallTouchScreen(preferredInput)
		and not VRService.VREnabled
		and (not FFlagPlayerListPersistVisibility or UserSettings().GameSettings.PlayerListVisible)
end