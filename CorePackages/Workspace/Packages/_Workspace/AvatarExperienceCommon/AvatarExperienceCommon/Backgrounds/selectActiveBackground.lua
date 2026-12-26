local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXOutfitSaveSkipUnownedTryOnBackground = AvatarExperienceFlags.FFlagAXOutfitSaveSkipUnownedTryOnBackground
local FFlagAXTryOnBackgroundRespectsSelection = AvatarExperienceFlags.FFlagAXTryOnBackgroundRespectsSelection

local Constants = require(AvatarExperienceCommon.Constants)

local AvatarBackground = Constants.ASSET_TYPE_NAME_TO_ID_STRING.AvatarBackground
local NO_BACKGROUND_ASSET_ID = require(script.Parent.constants).NO_BACKGROUND_ASSET_ID
local selectTryOnBackgroundId = require(script.Parent.selectTryOnBackgroundId)

local function scanTryOnForBackground(tryOnItems): number?
	if not tryOnItems then
		return nil
	end
	for _, tryOnItem in tryOnItems do
		if tryOnItem.isUnequipped then
			continue
		end
		if tryOnItem.itemType == "Asset" and tryOnItem.itemSubType == AvatarBackground then
			local itemId = tonumber(tryOnItem.itemId)
			if itemId then
				return itemId
			end
		end
	end
	return nil
end

local function firstEquippedBackgroundId(equippedAssets): number? -- 1 equivalent call inferred from this helper
	if not equippedAssets then
		return nil
	end
	local avatarBackground = equippedAssets[AvatarBackground]
	if not avatarBackground then
		return nil
	end
	for k in avatarBackground do
		local number = tonumber(k)
		if number then
			return number
		end
	end
	return nil
end

local function selectActiveBackground(p, p2)
	if not AvatarBackground then
		return nil
	end

	local avatarExperience = p and p.AvatarExperience or p

	local ignoreTryOn = FFlagAXOutfitSaveSkipUnownedTryOnBackground and p2 ~= nil and p2.ignoreTryOn == true
	if AvatarExperienceFlags.FFlagAXBackgroundsCustomizeHydration and not ignoreTryOn then
		local v

		if FFlagAXTryOnBackgroundRespectsSelection then
			v = selectTryOnBackgroundId(avatarExperience)
		else
			local outfitTryOn = avatarExperience
				and avatarExperience.AvatarScene
				and avatarExperience.AvatarScene.OutfitTryOn
			v = scanTryOnForBackground(outfitTryOn and outfitTryOn.TryOnItems)
		end
		if v then
			return v
		end
	end

	local profileConfiguration = avatarExperience
		and avatarExperience.AvatarScene
		and avatarExperience.AvatarScene.ProfileConfiguration
	if profileConfiguration and profileConfiguration.BackgroundAssetId ~= nil then
		local backgroundAssetId = profileConfiguration.BackgroundAssetId
		return if backgroundAssetId ~= NO_BACKGROUND_ASSET_ID then backgroundAssetId else nil
	end

	local character = avatarExperience and avatarExperience.AvatarEditor and avatarExperience.AvatarEditor.Character
	return firstEquippedBackgroundId(character and character.EquippedAssets) -- inferred equivalent call
end

return selectActiveBackground