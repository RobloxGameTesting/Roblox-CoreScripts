local Constants = require(script.Parent.Parent.Constants)

local function computeFocusAngleAboveCenterRad(data): number
	local cameraFieldOfViewDeg = math.rad(data.cameraFieldOfViewDeg or Constants.CameraFieldOfViewDeg)
	local x = data.viewportHeightPix / 2 / math.tan(cameraFieldOfViewDeg / 2)
	local y = data.viewportHeightPix / 2 - (data.cutoutTopOffsetPix + data.cutoutDiameterPix / 2)
	return math.atan2(y, x)
end

return computeFocusAngleAboveCenterRad