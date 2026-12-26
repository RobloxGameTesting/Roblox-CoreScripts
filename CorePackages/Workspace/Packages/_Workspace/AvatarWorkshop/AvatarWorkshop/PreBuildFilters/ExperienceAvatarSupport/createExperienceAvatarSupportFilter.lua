local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)
local createExperienceAvatarSupportStore = require(AvatarWorkshop.Stores.Creators.createExperienceAvatarSupportStore)
local HumanoidDescriptionAssets = require(AvatarWorkshop.Utils.HumanoidDescriptionAssets)
local PreBuildFilterTypes = require(AvatarWorkshop.PreBuildFilters.PreBuildFilterTypes)

local function supportsStaticFacialAnimation() -- 1 equivalent call inferred from this helper
	return game:GetEngineFeature("EnableFacsDisableOverride2")
end

local set = {
	[Enum.AccessoryType.TShirt] = true,
	[Enum.AccessoryType.Shirt] = true,
	[Enum.AccessoryType.Pants] = true,
	[Enum.AccessoryType.Shorts] = true,
	[Enum.AccessoryType.DressSkirt] = true,
	[Enum.AccessoryType.Jacket] = true,
	[Enum.AccessoryType.Sweater] = true,
	[Enum.AccessoryType.LeftShoe] = true,
	[Enum.AccessoryType.RightShoe] = true,
}

local function withoutAmbiguousHeads(unobservedAssetTypes)
	if table.find(unobservedAssetTypes, Enum.AvatarAssetType.DynamicHead) ~= nil then
		return unobservedAssetTypes
	end

	local avatarAssetTypes = {}
	for _, unobservedAssetType in unobservedAssetTypes do
		if unobservedAssetType ~= Enum.AvatarAssetType.Head then
			table.insert(avatarAssetTypes, unobservedAssetType)
		end
	end
	return avatarAssetTypes
end

local function removeUnobserved(humanoidDescription, data)
	if data.unobservedAssetTypes and #data.unobservedAssetTypes > 0 then
		HumanoidDescriptionAssets.clearAssetTypes(humanoidDescription, withoutAmbiguousHeads(data.unobservedAssetTypes))
	end

	if data.isLayeredClothingObserved == false then
		local accessories = {}
		for _, accessory in HumanoidDescriptionAssets.getAccessories(humanoidDescription) do
			if not accessory.IsLayered or not set[accessory.AccessoryType] then
				table.insert(accessories, accessory)
			end
		end
		humanoidDescription:SetAccessories(accessories, true)
	end

	if data.isFacialAnimationObserved == false and supportsStaticFacialAnimation() then -- inferred equivalent call
		humanoidDescription.StaticFacialAnimation = true
	end
end

local function createExperienceAvatarSupportFilter(data)
	return function(data2)
		if data then
			removeUnobserved(data2.humanoidDescription, data)
		end

		return {
			humanoidDescription = data2.humanoidDescription,
			rigType = if data and data.forcedRigType then data.forcedRigType else data2.rigType,
			gearId = data2.gearId,
		}
	end
end

return createExperienceAvatarSupportFilter