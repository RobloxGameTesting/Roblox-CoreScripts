local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent
local React = require(parent.React)

local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceType = RobloxAppEnums.DeviceType
local UiMode = RobloxAppEnums.UiMode
local useDeviceType = require(script.Parent.useDeviceType)

local unknowns = {
	[DeviceType.Desktop] = UiMode.Unknown,
	[DeviceType.Tablet] = UiMode.Unknown,
	[DeviceType.Phone] = UiMode.Unknown,
	[DeviceType.Console] = UiMode.TenFoot,
	[DeviceType.VR] = UiMode.VR,
}

local function useUiModeInfo()
	local deviceType = useDeviceType()
	local unknown = unknowns[deviceType] or UiMode.Unknown

	local result = React.useMemo(function()
		return {
			deviceType = deviceType,
			uiMode = unknown,
		}
	end, { deviceType, unknown })

	return result
end

return useUiModeInfo