local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)

local InventoryOutfitType = AvatarExperienceModel.Enums.InventoryOutfitType
local InventoryTypeIdToInventoryOutfitType = AvatarExperienceModel.Constants.InventoryTypeIdToInventoryOutfitType
local assetTypeToAccessoryType = AvatarAssetTypeMappings.assetTypeToAccessoryType
local assetTypeFromId = AvatarAssetTypeMappings.assetTypeFromId

local keys = {
	Enum.AvatarAssetType.Torso,
	Enum.AvatarAssetType.LeftArm,
	Enum.AvatarAssetType.RightArm,
	Enum.AvatarAssetType.LeftLeg,
	Enum.AvatarAssetType.RightLeg,
}

local function isFullyQualifiedOutfit(p): boolean
	local set = {}
	for _, asset in p.assets do
		local key = assetTypeFromId[asset.assetType.id]
		if key then
			set[key] = true
		end
	end

	for _, key in keys do
		if not set[key] then
			return false
		end
	end
	for avatarAssetType in set do
		local accessoryType = assetTypeToAccessoryType[avatarAssetType]
		if
			accessoryType and accessoryType ~= Enum.AccessoryType.Hair
			or avatarAssetType == Enum.AvatarAssetType.Gear
		then
			return true
		end
	end
	return false
end

local function getOutfitKind(p: number, p2): string
	local inventoryOutfitType = InventoryTypeIdToInventoryOutfitType[tostring(p)]
	if inventoryOutfitType == InventoryOutfitType.Avatar then
		return "EditableAvatar"
	elseif isFullyQualifiedOutfit(p2) then
		return "FullyQualifiedOutfit"
	elseif inventoryOutfitType == InventoryOutfitType.DynamicHead then
		return "DynamicHead"
	elseif inventoryOutfitType == InventoryOutfitType.Shoes then
		return "Shoes"
	elseif inventoryOutfitType == InventoryOutfitType.Animations then
		return "Animations"
	elseif
		inventoryOutfitType == InventoryOutfitType.PurchasedMakeup
		or inventoryOutfitType == InventoryOutfitType.CreatedMakeup
	then
		return "Makeup"
	end
	return "Other"
end

return getOutfitKind