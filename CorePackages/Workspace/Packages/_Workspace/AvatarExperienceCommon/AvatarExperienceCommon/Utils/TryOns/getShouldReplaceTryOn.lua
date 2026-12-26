local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local TryOnItemComparisonData = require(AvatarExperienceCommon.Types.TryOnItemComparisonData)
local Constants = require(AvatarExperienceCommon.Constants)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum

local FFlagAXCatalogMakeupSupport = AvatarExperienceFlags.FFlagAXCatalogMakeupSupport

function shouldReplaceTryOn(data, data2): boolean
	if data.isDynamicHead and data2.isClassicHeadOrFace then
		return true
	end

	if data.isClassicHeadOrFace and data2.isDynamicHead then
		return true
	end

	if data.itemType == ItemTypeEnum.Asset and data2.itemType == ItemTypeEnum.Asset then
		if
			data.itemSubType == data2.itemSubType
			and (
				not FFlagAXCatalogMakeupSupport
				or not Constants.ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE[data2.itemSubType]
			)
		then
			return true
		end

		for k, _ in data2.layeredClothingCategories do
			if data.layeredClothingCategories[k] then
				return true
			end
		end
	end

	if data.itemType == ItemTypeEnum.Bundle then
		if data2.itemType == ItemTypeEnum.Bundle and data.itemSubType == data2.itemSubType then
			return true
		end

		local flag = data2.itemType == ItemTypeEnum.Bundle
			and data2.itemSubType == tostring(Enum.BundleType.BodyParts.Value)

		for k, _ in data.assetTypes do
			if data2.assetTypes[k] and not flag then
				return true
			end
		end

		for k, _ in data.layeredClothingCategories do
			if data2.layeredClothingCategories[k] and not flag then
				return true
			end
		end
	end

	return false
end

return shouldReplaceTryOn