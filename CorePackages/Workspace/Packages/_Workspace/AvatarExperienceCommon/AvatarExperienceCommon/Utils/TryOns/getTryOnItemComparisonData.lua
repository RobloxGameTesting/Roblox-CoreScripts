local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local AvatarExperienceModel = require(AvatarExperienceCommon.Parent.AvatarExperienceModel)

local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local TryOnItemComparisonData = require(AvatarExperienceCommon.Types.TryOnItemComparisonData)

local keys = {
	[tostring(Enum.AssetType.ShirtAccessory.Value)] = "LCTops",
	[tostring(Enum.AssetType.TShirtAccessory.Value)] = "LCTops",
	[tostring(Enum.AssetType.SweaterAccessory.Value)] = "LCTops",
	[tostring(Enum.AssetType.PantsAccessory.Value)] = "LCBottoms",
	[tostring(Enum.AssetType.ShortsAccessory.Value)] = "LCBottoms",
	[tostring(Enum.AssetType.DressSkirtAccessory.Value)] = "LCBottoms",
}

function getTryOnItemComparisonData(data)
	local assetTypes = {}
	local layeredClothingCategories = {}
	local isClassicHeadOrFace = false
	local isDynamicHead = false

	local function addAssetTypeAndLayeredClothingCategory(kind: string) -- 2 equivalent calls inferred from this helper
		assetTypes[kind] = true
		local key = keys[kind]
		if key then
			layeredClothingCategories[key] = true
		end
	end

	if data.itemType == ItemTypeEnum.Asset then
		addAssetTypeAndLayeredClothingCategory(data.itemSubType) -- inferred equivalent call

		if
			data.itemSubType == tostring(Enum.AssetType.Head.Value)
			or data.itemSubType == tostring(Enum.AssetType.Face.Value)
		then
			isClassicHeadOrFace = true
		end
	elseif data.itemType == ItemTypeEnum.Bundle and data.bundleInfo then
		if data.itemSubType == tostring(Enum.BundleType.DynamicHead.Value) then
			isDynamicHead = true
		end
		for _, v in data.bundleInfo do
			addAssetTypeAndLayeredClothingCategory(v.assetType) -- inferred equivalent call
		end
	end

	return {
		assetTypes = assetTypes,
		layeredClothingCategories = layeredClothingCategories,
		isClassicHeadOrFace = isClassicHeadOrFace,
		isDynamicHead = isDynamicHead,
		itemType = data.itemType,
		itemSubType = data.itemSubType,
	}
end

return getTryOnItemComparisonData