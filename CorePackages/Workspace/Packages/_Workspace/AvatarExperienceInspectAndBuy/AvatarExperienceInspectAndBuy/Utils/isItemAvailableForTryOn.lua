local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local Types = require(AvatarExperienceInspectAndBuy.Types)

local AXCommon = require(parent.AXCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local Constants = AXCommon.Constants
local ASSET_TYPE_TO_ACCESSORY_TYPE = Constants.ASSET_TYPE_TO_ACCESSORY_TYPE
local ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP = Constants.ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP
local LAYERED_ASSET_TYPES = Constants.LAYERED_ASSET_TYPES
local AVATAR_ANIMATIONS_BUNDLE_TYPE_ID = Constants.AVATAR_ANIMATIONS_BUNDLE_TYPE_ID
local SHOES_BUNDLE_TYPE_ID = Constants.SHOES_BUNDLE_TYPE_ID
local AvatarBackground = Constants.ASSET_TYPE_NAME_TO_ID_STRING.AvatarBackground
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local function isItemAvailableForTryOn(instance, fn)
	local itemSubType = fn.itemSubType

	local isHumanoidRigTypeR6 = instance and instance.Humanoid and instance.Humanoid.RigType == Enum.HumanoidRigType.R6

	if fn.itemType == ItemTypeEnum.Bundle and itemSubType == AVATAR_ANIMATIONS_BUNDLE_TYPE_ID then
		return false
	end

	if fn.itemType == ItemTypeEnum.Bundle and itemSubType == SHOES_BUNDLE_TYPE_ID and isHumanoidRigTypeR6 then
		return false
	end

	if fn.itemType == ItemTypeEnum.Asset then
		if not itemSubType then
			return false
		end

		if itemSubType == AvatarBackground then
			return AvatarExperienceFlags.FFlagAXBackgroundsTryOn
		end

		local flag = ASSET_TYPE_TO_ACCESSORY_TYPE[itemSubType] ~= nil
			or ASSET_TYPE_ID_STRING_TO_HUMANOID_DESCRIPTION_PROP[itemSubType] ~= nil

		local hasLayeredAssetType = isHumanoidRigTypeR6 and LAYERED_ASSET_TYPES[itemSubType] ~= nil

		return flag and not hasLayeredAssetType
	end

	return true
end

return isItemAvailableForTryOn