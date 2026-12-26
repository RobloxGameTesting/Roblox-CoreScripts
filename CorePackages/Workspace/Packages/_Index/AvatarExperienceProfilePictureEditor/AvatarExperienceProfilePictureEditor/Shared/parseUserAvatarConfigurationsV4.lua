local parseCloseupCameraConfig = require(script.Parent.parseCloseupCameraConfig)
local parseProfileFrameAssetId = require(script.Parent.parseProfileFrameAssetId)

local function parseProfileFrameAssetIdFromV4(profileFrame)
	if profileFrame == nil then
		return nil
	end

	local frameAsset = profileFrame.frameAsset or profileFrame.profileFrameAsset or profileFrame
	if typeof(frameAsset) ~= "table" then
		return nil
	end

	local id = frameAsset.id or frameAsset.assetId or frameAsset.FrameAssetId
	if typeof(id) == "number" and id ~= 0 then
		return tostring(id)
	end

	return parseProfileFrameAssetId({ FrameAssetId = id })
end

local function parseUserAvatarConfigurationsV4(p)
	local avatarConfigurations = if typeof(p) == "table" then p.avatarConfigurations else nil
	local thumbnailCustomizations = if avatarConfigurations then avatarConfigurations.thumbnailCustomizations else nil

	return {
		closeupCameraConfig = parseCloseupCameraConfig({
			avatarThumbnailCustomizations = thumbnailCustomizations,
		}),
		profileFrameAssetId = parseProfileFrameAssetIdFromV4(
			if avatarConfigurations then avatarConfigurations.profileFrame else nil
		),
	}
end

return {
	parseProfileFrameAssetIdFromV4 = parseProfileFrameAssetIdFromV4,
	parseUserAvatarConfigurationsV4 = parseUserAvatarConfigurationsV4,
}