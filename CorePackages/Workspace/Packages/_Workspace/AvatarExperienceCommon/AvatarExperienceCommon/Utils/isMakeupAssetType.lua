local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local Constants = require(AvatarExperienceCommon.Constants)

local function isMakeupAssetType(key: string): boolean
	return Constants.ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE[key] ~= nil
end

return isMakeupAssetType