local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local Constants = require(AvatarExperienceCommon.Constants)

local function getAssetIdToAssetTypeIdFromHumanoidDescription(object)
	local assetIdToAssetTypeId = {}

	for k, key in Constants.ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP do
		if Constants.ASSET_TYPE_TO_ACCESSORY_TYPE[tostring(k)] == nil then
			local entry = object[key]
			if typeof(entry) == "number" and entry > 0 then
				assetIdToAssetTypeId[tostring(entry)] = tostring(k)
			elseif typeof(entry) == "string" and entry ~= "" then
				for match in entry:gmatch("([%d]+),?") do
					assetIdToAssetTypeId[match] = tostring(k)
				end
			end
		end
	end

	local accessories = object:GetAccessories(true)
	for _, accessory in accessories do
		local accessoryType = accessory.AccessoryType
		assetIdToAssetTypeId[tostring(accessory.AssetId)] = Constants.ACCESSORY_TYPE_TO_ASSET_TYPE[accessoryType]
	end

	return assetIdToAssetTypeId
end

return getAssetIdToAssetTypeIdFromHumanoidDescription