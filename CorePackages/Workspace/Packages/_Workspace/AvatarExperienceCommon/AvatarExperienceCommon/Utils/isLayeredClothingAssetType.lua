local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local Constants = require(AvatarExperienceCommon.Constants)

local function isLayeredClothingAssetType(key: string): boolean
	return Constants.LAYERED_ASSET_TYPES[key] ~= nil
end

return isLayeredClothingAssetType