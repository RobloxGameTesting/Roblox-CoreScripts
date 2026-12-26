local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local ASSET_TYPE_NAME_TO_ID_STRING = require(AvatarExperienceCommon.Constants).ASSET_TYPE_NAME_TO_ID_STRING
local getEquippedAssetIdsForType = require(script.Parent.getEquippedAssetIdsForType)

local function getGearAssetIdFromState(p): number
	local equippedAssets = p.AvatarEditor.Character.EquippedAssets
	if equippedAssets == nil then
		return 0
	end

	local equippedAssetIds = getEquippedAssetIdsForType(equippedAssets, ASSET_TYPE_NAME_TO_ID_STRING.Gear)
	local _, value = next(equippedAssetIds)
	if value then
		return tonumber(value) or 0
	end

	return 0
end

return getGearAssetIdFromState