local function isMacPlatform(): boolean
	return game:GetService("UserInputService"):GetPlatform() == Enum.Platform.OSX
end

return isMacPlatform