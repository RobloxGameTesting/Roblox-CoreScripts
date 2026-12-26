local UserInputService = game:GetService("UserInputService")

local function isDesktopPlatform(): boolean
	local platform = UserInputService:GetPlatform()
	return platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.UWP
end

return isDesktopPlatform