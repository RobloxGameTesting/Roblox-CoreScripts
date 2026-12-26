local RobloxAppHooks = script:FindFirstAncestor("RobloxAppHooks")
local parent = RobloxAppHooks.Parent
local useCurrentCamera = require(RobloxAppHooks.useCurrentCamera)
local useProperty = require(parent.GuiObjectUtils).useProperty
local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceOrientationMode = RobloxAppEnums.DeviceOrientationMode

local function useDeviceOrientation()
	local currentCamera = useCurrentCamera()
	local property = useProperty(currentCamera, "ViewportSize")
	if property and property.X > 1 and property.Y > 1 then
		return property.X > property.Y and DeviceOrientationMode.Landscape or DeviceOrientationMode.Portrait
	end

	return nil
end

return useDeviceOrientation