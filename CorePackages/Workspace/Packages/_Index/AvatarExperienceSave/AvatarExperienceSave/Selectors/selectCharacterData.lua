local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")
local parent = AvatarExperienceSave.Parent

local AvatarSaveContext = require(AvatarExperienceSave.Context.AvatarSaveContext)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local FFlagSplitPaneAvatarInitialSnapshot = require(parent.SharedFlags).FFlagSplitPaneAvatarInitialSnapshot
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local FFlagAXBackgroundsPersistence = AvatarExperienceFlags.FFlagAXBackgroundsPersistence

local function selectCharacterData(p)
	return {
		tryOn = {
			TryOn = p.AvatarExperience.AvatarScene.TryOn,
			OutfitTryOn = p.AvatarExperience.AvatarScene.OutfitTryOn,
			LastSavedTriedOnOutfit = p.AvatarExperience.AvatarScene.LastSavedTriedOnOutfit,
		},
		equipped = {
			AvatarType = p.AvatarExperience.AvatarEditor.Character.AvatarType,
			AvatarScales = p.AvatarExperience.AvatarEditor.Character.AvatarScales,
			BodyColor3s = p.AvatarExperience.AvatarEditor.Character.BodyColor3s,
			BodyPartRangeIds = p.AvatarExperience.AvatarEditor.Character.BodyPartRangeIds,
			EquippedAssets = p.AvatarExperience.AvatarEditor.Character.EquippedAssets,
			EquippedEmotes = p.AvatarExperience.AvatarEditor.EquippedEmotes,
			BackgroundAssetId = if FFlagAXBackgroundsPersistence
				then p.AvatarExperience.AvatarScene.ProfileConfiguration.BackgroundAssetId
				else nil,
		},

		lastEquippedOutfitId = if FFlagSplitPaneAvatarInitialSnapshot
			then AvatarExperienceCommon.Stores.getEquippedAvatarOutfitIdStore(false).getLastEquippedAvatarOutfitId(false)
			else nil,
	}
end

return selectCharacterData