local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local UIBlox = require(CorePackages.Packages.UIBlox)
local Tokens = UIBlox.App.Style.Tokens
local Constants = UIBlox.App.Style.Constants
local DeviceType = Constants.DeviceType
local TenFootInterface = require(RobloxGui.Modules.TenFootInterface)

return function(a, b)
	local v
	if TenFootInterface:IsEnabled() then
		v = DeviceType.Console
	else
		v = a or DeviceType.DefaultDeviceType
	end
	return Tokens.getFoundationTokens(v, b or Constants.DefaultThemeName)
end