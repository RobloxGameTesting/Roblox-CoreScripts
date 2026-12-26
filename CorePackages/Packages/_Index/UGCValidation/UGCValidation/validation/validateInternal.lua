local Package = script.Parent.Parent

local Types = require(Package.util.Types)
local Constants = require(Package.Constants)
local ConstantsInterface = require(Package.ConstantsInterface)

local isMeshPartAccessory = require(Package.util.isMeshPartAccessory)
local isLayeredClothing = require(Package.util.isLayeredClothing)

local validateLayeredClothingAccessory = require(Package.validation.validateLayeredClothingAccessory)
local validateLegacyAccessory = require(Package.validation.validateLegacyAccessory)
local validateMeshPartAccessory = require(Package.validation.validateMeshPartAccessory)
local validateMakeupAsset = require(Package.validation.validateMakeupAsset)
local validateLimbsAndTorso = require(Package.validation.validateLimbsAndTorso)
local validateDynamicHeadMeshPartFormat = require(Package.validation.validateDynamicHeadMeshPartFormat)
local validatePackage = require(Package.validation.validatePackage)
local ValidateEmoteAnimation = require(Package.validation.ValidateEmoteAnimation)

local function validateBodyPartInternal(data)
	local assetTypeEnum = data.assetTypeEnum
	assert(assetTypeEnum ~= nil, "assetTypeEnum is required in validateBodyPartInternal")
	assert(ConstantsInterface.isBodyPart(assetTypeEnum))

	if Enum.AssetType.DynamicHead == assetTypeEnum then
		return validateDynamicHeadMeshPartFormat(data)
	end
	return validateLimbsAndTorso(data)
end

local function validateInternal(data)
	assert(data.instances ~= nil, "instances required in validationContext for validateInternal")
	assert(data.assetTypeEnum ~= nil, "assetTypeEnum required in validationContext for validateInternal")
	local instances = data.instances
	local assetTypeEnum = data.assetTypeEnum
	local validateMeshPartAccessories = data.validateMeshPartAccessories

	if Constants.ANIMATION_ASSET_INFO and Constants.ANIMATION_ASSET_INFO[assetTypeEnum] then
		return true
	end

	if assetTypeEnum == Enum.AssetType.EmoteAnimation then
		return ValidateEmoteAnimation.validate(data)
	end

	if ConstantsInterface.isMakeupAsset(assetTypeEnum) then
		return validateMakeupAsset(data)
	end

	if ConstantsInterface.isBodyPart(assetTypeEnum) then
		return validateBodyPartInternal(data)
	end

	if assetTypeEnum == Enum.AssetType.Model then
		return validatePackage(data)
	end

	if validateMeshPartAccessories then
		local instance = instances[1]
		if isMeshPartAccessory(instance) then
			if isLayeredClothing(instance) then
				return validateLayeredClothingAccessory(data)
			end
			return validateMeshPartAccessory(data)
		end

		return validateLegacyAccessory(data)
	end

	if isLayeredClothing(instances[1]) then
		return validateLayeredClothingAccessory(data)
	end
	return validateLegacyAccessory(data)
end

return validateInternal