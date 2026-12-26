local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent
local AXCommon = require(parent.AXCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ASSET_TYPE_ID_STRING_TO_NAME = AXCommon.Constants.ASSET_TYPE_ID_STRING_TO_NAME
local ASSET_TYPE_NAME_TO_ID_STRING = AXCommon.Constants.ASSET_TYPE_NAME_TO_ID_STRING
local InventoryOutfitTypeToInventoryTypeId = AvatarExperienceModel.Constants.InventoryOutfitTypeToInventoryTypeId
local InventoryOutfitType = AvatarExperienceModel.Enums.InventoryOutfitType
local InventorySearchItemType = require(AvatarExperienceSlotBasedEditor.Enums.InventorySearchItemType)
local Types = require(AvatarExperienceSlotBasedEditor.Types)

local set = {
	[ASSET_TYPE_NAME_TO_ID_STRING.Head] = true,
	[ASSET_TYPE_NAME_TO_ID_STRING.Face] = true,
}

local assetSubtypes = {}
for k, assetSubtype in ASSET_TYPE_ID_STRING_TO_NAME do
	if not set[k] then
		assetSubtypes[tonumber(k)] = assetSubtype
	end
end

local outfitSubtypes = {}
for outfitSubtype, key in InventoryOutfitTypeToInventoryTypeId do
	outfitSubtypes[key] = outfitSubtype
end

local list = {
	Enum.AvatarAssetType.DynamicHead,
	Enum.AvatarAssetType.MoodAnimation,
	Enum.AvatarAssetType.EyebrowAccessory,
	Enum.AvatarAssetType.EyelashAccessory,

	Enum.AvatarAssetType.Torso,
	Enum.AvatarAssetType.LeftArm,
	Enum.AvatarAssetType.RightArm,
	Enum.AvatarAssetType.LeftLeg,
	Enum.AvatarAssetType.RightLeg,

	Enum.AvatarAssetType.ClimbAnimation,
	Enum.AvatarAssetType.FallAnimation,
	Enum.AvatarAssetType.IdleAnimation,
	Enum.AvatarAssetType.JumpAnimation,
	Enum.AvatarAssetType.RunAnimation,
	Enum.AvatarAssetType.SwimAnimation,
	Enum.AvatarAssetType.WalkAnimation,

	Enum.AvatarAssetType.LeftShoeAccessory,
	Enum.AvatarAssetType.RightShoeAccessory,

	Enum.AvatarAssetType.EmoteAnimation,
}
local set2 = {
	[InventoryOutfitType.Body] = true,
	[InventoryOutfitType.DynamicHead] = true,
	[InventoryOutfitType.Shoes] = true,
	[InventoryOutfitType.Animations] = true,
}

local set3 = {}
for _, item in list do
	set3[item.Value] = true
end

local itemSubTypes = {}
for itemSubType in assetSubtypes do
	if not set3[itemSubType] then
		table.insert(itemSubTypes, itemSubType)
	end
end
table.sort(itemSubTypes)

local itemSubTypes2 = {}
for k, itemSubType in InventoryOutfitTypeToInventoryTypeId do
	if set2[k] then
		table.insert(itemSubTypes2, itemSubType)
	end
end
table.sort(itemSubTypes2)

local allTabItemCategories = {}
for _, itemSubType in itemSubTypes do
	table.insert(allTabItemCategories, { itemType = InventorySearchItemType.Asset, itemSubType = itemSubType })
end
for _, itemSubType in itemSubTypes2 do
	table.insert(allTabItemCategories, { itemType = InventorySearchItemType.Outfit, itemSubType = itemSubType })
end

return {
	KeyPrefix = "InventorySearch:",
	MaxPageLimit = 500,

	AssetSubtypes = assetSubtypes,
	OutfitSubtypes = outfitSubtypes,
	SearchableSubtypesByItemType = {
		[InventorySearchItemType.Asset] = assetSubtypes,
		[InventorySearchItemType.Outfit] = outfitSubtypes,
	},

	AllTabItemCategories = allTabItemCategories,
}