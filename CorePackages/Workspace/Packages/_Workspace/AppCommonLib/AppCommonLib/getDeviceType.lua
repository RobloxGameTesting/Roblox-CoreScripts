local UserInputService = game:GetService("UserInputService")

local AppCommonLib = script:FindFirstAncestor("AppCommonLib")
local parent = AppCommonLib.Parent

local IsVRAppBuild = require(script.Parent.IsVRAppBuild)
local isTenFootInterface = require(script.Parent.isTenFootInterface)

local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode
local DeviceType = RobloxAppEnums.DeviceType

local function getDeviceType(p)
	if IsVRAppBuild() then
		return DeviceType.VR
	end

	if isTenFootInterface() then
		return DeviceType.Console
	end

	local platform = Enum.Platform.None
	pcall(function()
		platform = UserInputService:GetPlatform()
	end)

	if platform == Enum.Platform.Windows or platform == Enum.Platform.OSX or platform == Enum.Platform.UWP then
		return DeviceType.Desktop
	elseif platform == Enum.Platform.IOS or platform == Enum.Platform.Android then
		if p == DeviceOrientationMode.Landscape then
			return DeviceType.Tablet
		elseif p == DeviceOrientationMode.Portrait then
			return DeviceType.Phone
		end
	end

	return DeviceType.Unknown
end

return getDeviceType