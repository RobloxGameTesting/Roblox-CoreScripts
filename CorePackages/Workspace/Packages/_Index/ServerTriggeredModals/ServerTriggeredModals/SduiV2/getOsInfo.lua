local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local SystemInfoProtocol = require(parent.SystemInfoProtocol).SystemInfoProtocol

local osNames = {
	[Enum.Platform.IOS] = "iOS",
	[Enum.Platform.Android] = "Android",
}

local function getOsInfo()
	local osName = osNames[game:GetService("UserInputService"):GetPlatform()]
	if osName == nil then
		return nil
	end

	local success, result = pcall(function()
		return SystemInfoProtocol.default:getSystemInfo({ SystemInfoProtocol.InfoNames.SYSTEM_VERSION })
	end)
	if not success or typeof(result) ~= "table" then
		return nil
	end

	local systemVersion = result.systemVersion
	local osMajorVersion = if typeof(systemVersion) == "string" then string.match(systemVersion, "^%s*(%d+)") else nil
	if osMajorVersion == nil then
		return nil
	end

	return {
		osName = osName,
		osMajorVersion = osMajorVersion,
	}
end

return getOsInfo