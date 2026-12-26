local DeviceOrientationRodux = script:FindFirstAncestor("DeviceOrientationRodux")
local parent = DeviceOrientationRodux.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

return makeActionCreator(script.Name, function(deviceOrientation)
	return { deviceOrientation = deviceOrientation }
end)