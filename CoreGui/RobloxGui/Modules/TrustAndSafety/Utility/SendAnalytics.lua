local CorePackages = game:GetService("CorePackages")
local UserInputService = game:GetService("UserInputService")
local EventIngestService = game:GetService("EventIngestService")

local GetFFlagShareGetPlatformTargetImpl = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagShareGetPlatformTargetImpl

local getPlatformTarget = if GetFFlagShareGetPlatformTargetImpl()
	then require(CorePackages.Workspace.Packages.Analytics).getPlatformTarget
	else function(): string
		local text = "unknownLua"
		local platform = Enum.Platform.None

		pcall(function()
			platform = UserInputService:GetPlatform()
		end)

		local isWindows = platform == Enum.Platform.Windows or platform == Enum.Platform.OSX

		local isIOS = platform == Enum.Platform.IOS
			or platform == Enum.Platform.Android
			or platform == Enum.Platform.UWP

		local isXBox360 = platform == Enum.Platform.XBox360
			or platform == Enum.Platform.XBoxOne
			or platform == Enum.Platform.PS3
			or platform == Enum.Platform.PS4
		local v = isXBox360 or platform == Enum.Platform.WiiU

		return isWindows and "client" or isIOS and "mobile" or v and "console" or text .. tostring(platform)
	end

return function(value, value2, p)
	assert(type(value) == "string", "Expected eventContext to be a string")
	assert(type(value2) == "string", "Expected eventName to be a string")
	assert(type(p) == "table", "Expected eventTable to be a table")

	local platformTarget = getPlatformTarget()

	if not p then
		p = {}
	end
	p.universeId = tostring(game.GameId)

	EventIngestService:sendEventDeferred(platformTarget, value, value2, p)
end