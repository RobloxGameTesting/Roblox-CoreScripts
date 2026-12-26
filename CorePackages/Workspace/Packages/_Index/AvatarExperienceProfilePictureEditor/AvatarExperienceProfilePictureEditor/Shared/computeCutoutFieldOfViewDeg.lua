local Constants = require(script.Parent.Parent.Constants)

local function computeCutoutFieldOfViewDeg(data): number
	local cameraFieldOfViewDeg = data.cameraFieldOfViewDeg or Constants.CameraFieldOfViewDeg
	local viewportHeightPix = data.viewportHeightPix
	local cutoutTopOffsetPix = data.cutoutTopOffsetPix
	local cutoutDiameterPix = data.cutoutDiameterPix

	local v = math.rad(cameraFieldOfViewDeg)
	local x = viewportHeightPix / 2 / math.tan(v / 2)
	local y = viewportHeightPix / 2 - cutoutTopOffsetPix
	local y2 = y - cutoutDiameterPix
	local v2 = math.atan2(y, x)
	local v3 = math.atan2(y2, x)
	return math.deg(v2 - v3)
end

return computeCutoutFieldOfViewDeg