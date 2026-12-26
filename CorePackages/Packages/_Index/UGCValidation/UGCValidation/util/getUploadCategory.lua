local Package = script.Parent.Parent
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local Constants = require(Package.Constants)
local ConstantsInterface = require(Package.ConstantsInterface)
local getFStringUGCLCAllowedAssetTypeIds = require(Package.flags.getFStringUGCLCAllowedAssetTypeIds)
local getFFlagUGCValidationEyebrowEyelashCategory = require(Package.flags.getFFlagUGCValidationEyebrowEyelashCategory)
local parts = string.split(getFStringUGCLCAllowedAssetTypeIds(), ",")

local function getUploadCategory(p, assetType, bundleType)
	if bundleType ~= nil then
		if bundleType == Enum.BundleType.BodyParts then
			return ValidationEnums.UploadCategory.FULL_BODY
		elseif bundleType == Enum.BundleType.Animations then
			return ValidationEnums.UploadCategory.ANIMATION_PACK
		end
		return ValidationEnums.UploadCategory.BOTH_SHOES
	end

	assert(assetType)
	local v
	if assetType == Enum.AssetType.EmoteAnimation then
		v = ValidationEnums.UploadCategory.EMOTE_ANIMATION
	elseif Constants.ASSET_TYPE_INFO[assetType] and Constants.ASSET_TYPE_INFO[assetType].isBodyPart then
		v = assetType == Enum.AssetType.DynamicHead and ValidationEnums.UploadCategory.DYNAMIC_HEAD
			or ValidationEnums.UploadCategory.TORSO_AND_LIMBS
	elseif table.find(parts, tostring(assetType.Value)) then
		local isEyebrowAccessory = assetType == Enum.AssetType.EyebrowAccessory
			or assetType == Enum.AssetType.EyelashAccessory
		if getFFlagUGCValidationEyebrowEyelashCategory() and isEyebrowAccessory then
			v = ValidationEnums.UploadCategory.EYEBROW_EYELASH
		else
			v = ValidationEnums.UploadCategory.LAYERED_CLOTHING
		end
	elseif Constants.ASSET_TYPE_INFO[assetType] and Constants.ASSET_TYPE_INFO[assetType].rigidAllowed then
		v = ValidationEnums.UploadCategory.RIGID_ACCESSORY
	elseif ConstantsInterface.isMakeupAsset(assetType) then
		v = ValidationEnums.UploadCategory.MAKEUP
	elseif Constants.ANIMATION_ASSET_INFO and Constants.ANIMATION_ASSET_INFO[assetType] then
		v = ValidationEnums.UploadCategory.ANIMATION
	end

	if v == nil then
		error(`No assigned validation category for {p.Name}, {assetType}, {bundleType} `)
	end

	return v
end

return getUploadCategory