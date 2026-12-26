local UserInputService = game:GetService("UserInputService")

local NotificationsCommon = script:FindFirstAncestor("NotificationsCommon")
local isTenFootInterface = require(NotificationsCommon.Parent.AppCommonLib).isTenFootInterface

local function isDesktopDevice(): boolean
	local platform = Enum.Platform.None
	pcall(function()
		platform = UserInputService:GetPlatform()
	end)
	return platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.UWP
end

local function isConsole()
	return isTenFootInterface()
end

return {
	isDesktopDevice = isDesktopDevice,
	isConsole = isConsole,
}