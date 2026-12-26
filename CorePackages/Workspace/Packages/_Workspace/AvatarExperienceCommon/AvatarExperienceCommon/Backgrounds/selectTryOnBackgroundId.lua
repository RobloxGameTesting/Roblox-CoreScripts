local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local AvatarExperienceModel = require(AvatarExperienceCommon.Parent.AvatarExperienceModel)

local FFlagAXTryOnBackgroundRespectsSelection = require(AvatarExperienceCommon.Parent.AvatarExperienceFlags).FFlagAXTryOnBackgroundRespectsSelection

local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local Constants = require(AvatarExperienceCommon.Constants)
local AvatarBackground = Constants.ASSET_TYPE_NAME_TO_ID_STRING.AvatarBackground

local function selectTryOnBackgroundId(p): number?
	local avatarExperience = p and p.AvatarExperience or p
	local avatarScene = avatarExperience and avatarExperience.AvatarScene
	local tryOnItems = avatarScene and avatarScene.OutfitTryOn and avatarScene.OutfitTryOn.TryOnItems
	if not tryOnItems then
		return nil
	end

	for _, tryOnItem in tryOnItems do
		if tryOnItem.isUnequipped then
			continue
		end
		if
			FFlagAXTryOnBackgroundRespectsSelection
			and tryOnItem.selectedInTryOnManager == false
			and tryOnItem.lookId ~= nil
		then
			continue
		elseif tryOnItem.itemType == ItemTypeEnum.Asset and tryOnItem.itemSubType == AvatarBackground then
			local itemId = tonumber(tryOnItem.itemId)
			if itemId then
				return itemId
			end
		end
	end
	return nil
end

return selectTryOnBackgroundId