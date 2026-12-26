local Constants = require(script.Parent.Parent.Constants)

local function parseCloseupCameraConfig(p)
	local distanceScale = Constants.DefaultDistanceScale
	local deg = Constants.DefaultYRotDeg
	local fieldOfViewDeg = Constants.DefaultFieldOfViewDeg
	local emoteAssetId

	local avatarThumbnailCustomizations = p and p.avatarThumbnailCustomizations
	if avatarThumbnailCustomizations then
		for _, avatarThumbnailCustomization in avatarThumbnailCustomizations do
			if avatarThumbnailCustomization.thumbnailType == Constants.CloseupThumbnailTypeApi then
				if avatarThumbnailCustomization.emoteAssetId and avatarThumbnailCustomization.emoteAssetId ~= 0 then
					emoteAssetId = tostring(avatarThumbnailCustomization.emoteAssetId)
				end
				local camera = avatarThumbnailCustomization.camera
				if not camera then
					break
				end
				local cameraDistanceScale = camera.distanceScale
				if typeof(cameraDistanceScale) == "number" and cameraDistanceScale ~= -1 then
					distanceScale = cameraDistanceScale
				end
				if typeof(camera.yRotDeg) == "number" then
					deg = camera.yRotDeg
				end
				if typeof(camera.fieldOfViewDeg) ~= "number" or not (camera.fieldOfViewDeg > 0) then
					break
				end
				fieldOfViewDeg = camera.fieldOfViewDeg
				break
			end
		end
	end

	return {
		distanceScale = distanceScale,
		yRotDeg = deg,
		fieldOfViewDeg = fieldOfViewDeg,
		emoteAssetId = emoteAssetId,
	}
end

return parseCloseupCameraConfig