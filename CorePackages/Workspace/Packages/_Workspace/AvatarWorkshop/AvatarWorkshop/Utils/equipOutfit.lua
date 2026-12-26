local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarInventory = require(parent.DataHydration.AvatarInventory)
local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local HumanoidDescriptionAssets = require(AvatarWorkshop.Utils.HumanoidDescriptionAssets)
local createAvatarStateFromOutfitDetail = require(AvatarWorkshop.Utils.createAvatarStateFromOutfitDetail)
local getOutfitKind = require(AvatarWorkshop.Utils.getOutfitKind)
local wearOutfitAssets = require(AvatarWorkshop.Utils.wearOutfitAssets)

local assetTypeFromId = AvatarAssetTypeMappings.assetTypeFromId

local list = {
	Enum.AvatarAssetType.Head,
	Enum.AvatarAssetType.DynamicHead,
	Enum.AvatarAssetType.EyebrowAccessory,
	Enum.AvatarAssetType.EyelashAccessory,
	Enum.AvatarAssetType.MoodAnimation,
}

local list2 = {
	Enum.AvatarAssetType.EyebrowAccessory,
	Enum.AvatarAssetType.EyelashAccessory,
	Enum.AvatarAssetType.FaceMakeup,
	Enum.AvatarAssetType.EyeMakeup,
	Enum.AvatarAssetType.LipMakeup,
}

local function equipWithFullReset(data, p, kind: string)
	local avatarStateFromOutfitDetail = createAvatarStateFromOutfitDetail(p)
	local humanoidDescription = avatarStateFromOutfitDetail.humanoidDescription
	local humanoidDescription2 = data.humanoidDescription
	humanoidDescription:SetEmotes(humanoidDescription2:GetEmotes())
	humanoidDescription:SetEquippedEmotes(humanoidDescription2:GetEquippedEmotes())
	local spawnEffect = HumanoidDescriptionAssets.getSpawnEffect(humanoidDescription2)
	if spawnEffect and HumanoidDescriptionAssets.getSpawnEffect(humanoidDescription) == nil then
		spawnEffect:Clone().Parent = humanoidDescription
	end
	if kind == "FullyQualifiedOutfit" then
		humanoidDescription.HeadColor = humanoidDescription2.HeadColor
		humanoidDescription.TorsoColor = humanoidDescription2.TorsoColor
		humanoidDescription.LeftArmColor = humanoidDescription2.LeftArmColor
		humanoidDescription.RightArmColor = humanoidDescription2.RightArmColor
		humanoidDescription.LeftLegColor = humanoidDescription2.LeftLegColor
		humanoidDescription.RightLegColor = humanoidDescription2.RightLegColor
	end
	return avatarStateFromOutfitDetail
end

local function mergeOutfit(data, p, kind: string)
	local list3 = {}
	local flag = false
	for _, asset in p.assets do
		local avatarAssetType = assetTypeFromId[asset.assetType.id]
		if avatarAssetType then
			table.insert(list3, avatarAssetType)
			if avatarAssetType == Enum.AvatarAssetType.Head or avatarAssetType == Enum.AvatarAssetType.DynamicHead then
				flag = true
			end
		end
	end
	if flag or kind == "DynamicHead" then
		table.move(list, 1, #list, #list3 + 1, list3)
	end
	if kind == "DynamicHead" then
		table.insert(list3, Enum.AvatarAssetType.Face)
	elseif kind == "Makeup" then
		table.move(list2, 1, #list2, #list3 + 1, list3)
	end

	local humanoidDescriptionClone = data.humanoidDescription:Clone()
	HumanoidDescriptionAssets.clearAssetTypes(humanoidDescriptionClone, list3)
	local gearId = wearOutfitAssets(humanoidDescriptionClone, p)
	return {
		humanoidDescription = humanoidDescriptionClone,
		rigType = data.rigType,
		gearId = gearId or data.gearId,
	}
end

local function equipOutfit(data, p, kind: string)
	if kind == "EditableAvatar" or kind == "FullyQualifiedOutfit" then
		return equipWithFullReset(data, p, kind)
	end
	return mergeOutfit(data, p, kind)
end

return equipOutfit