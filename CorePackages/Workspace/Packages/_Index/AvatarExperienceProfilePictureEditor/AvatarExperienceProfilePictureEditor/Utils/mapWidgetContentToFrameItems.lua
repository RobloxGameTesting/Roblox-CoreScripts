local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local UserLib = require(parent.UserLib)

local profileFramesWidgetsApi = require(AvatarExperienceProfilePictureEditor.Api.profileFramesWidgetsApi)

local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions
local Constants = UserLib.Utils.Constants

local function getProfileFramePickerImage(id: string) -- 1 equivalent call inferred from this helper
	return getRbxthumbWithTypeSizeAndOptions(id, Constants.RbxthumbTypes.Asset, 150)
end

local function getProfileFramePreviewImage(id: string) -- 1 equivalent call inferred from this helper
	return getRbxthumbWithTypeSizeAndOptions(id, Constants.RbxthumbTypes.Asset, 420)
end

local function buildHydratedAssetLookup(p)
	local hydratedAssetLookup = {}
	if p == nil then
		return hydratedAssetLookup
	end

	local hydratedContent = p.hydratedContent
	if hydratedContent == nil then
		return hydratedAssetLookup
	end

	for _, v in hydratedContent do
		if v.type == "Asset" then
			hydratedAssetLookup[tostring(v.id)] = v
		end
	end

	return hydratedAssetLookup
end

local function mapWidgetContentToFrameItems(items, p)
	local result = {}
	local hydratedAssetLookup = buildHydratedAssetLookup(p)

	for _, item in items do
		if item.type ~= "Asset" then
			continue
		end

		local id = tostring(item.id)
		local hydratedAsset = hydratedAssetLookup[id]
		local name = if hydratedAsset and hydratedAsset.name then hydratedAsset.name else nil

		table.insert(result, {
			id = id,
			label = name,
			image = getProfileFramePickerImage(id), -- inferred equivalent call
			previewImage = getProfileFramePreviewImage(id), -- inferred equivalent call
		})
	end

	return result
end

return {
	FRAME_PICKER_THUMB_SIZE = 150,
	FRAME_PREVIEW_THUMB_SIZE = 420,
	getProfileFramePickerImage = getProfileFramePickerImage,
	getProfileFramePreviewImage = getProfileFramePreviewImage,
	mapWidgetContentToFrameItems = mapWidgetContentToFrameItems,
}