local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local ASSET_TYPE_NAME_TO_ID_STRING = require(AvatarExperienceCommon.Constants).ASSET_TYPE_NAME_TO_ID_STRING
local isMakeupAssetType = require(AvatarExperienceCommon.Utils.isMakeupAssetType)

local CategoryTypes = require(AvatarExperienceCommon.Types.CategoryTypes.CategoryTypes)
local OutfitTypes = require(AvatarExperienceCommon.Enums.OutfitTypes)

local function isValidAssetTypeForOutfitType(p: string, p2)
	if not p2 then
		return true
	end

	if p2 == OutfitTypes.Makeup then
		return isMakeupAssetType(p)
			or p == ASSET_TYPE_NAME_TO_ID_STRING.EyebrowAccessory
			or p == ASSET_TYPE_NAME_TO_ID_STRING.EyelashAccessory
	elseif p2 == OutfitTypes.Avatar or p2 == OutfitTypes.EditableAvatar then
		return true
	end

	return true
end

return isValidAssetTypeForOutfitType