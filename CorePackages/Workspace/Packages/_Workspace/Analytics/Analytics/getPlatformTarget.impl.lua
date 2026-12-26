return function(object)
	local function getPlatformTarget()
		local text = "unknownLua"
		local platform = Enum.Platform.None

		pcall(function()
			platform = object:GetPlatform()
		end)

		local isWindows = platform == Enum.Platform.Windows or platform == Enum.Platform.OSX

		local isIOS = platform == Enum.Platform.IOS
			or platform == Enum.Platform.Android
			or platform == Enum.Platform.UWP

		local isXBox360 = platform == Enum.Platform.XBox360
			or platform == Enum.Platform.XBoxOne
			or platform == Enum.Platform.PS3
			or platform == Enum.Platform.PS4
			or game:GetEngineFeature("PlatformEnumPS5") and platform == Enum.Platform.PS5
		local v = isXBox360 or platform == Enum.Platform.WiiU

		return isWindows and "client" or isIOS and "mobile" or v and "console" or text .. tostring(platform)
	end

	return getPlatformTarget
end