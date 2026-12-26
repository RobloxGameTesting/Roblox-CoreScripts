local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")
local parent = AvatarExperienceSave.Parent
local FFlagSplitPaneAvatarInitialSnapshot = require(parent.SharedFlags).FFlagSplitPaneAvatarInitialSnapshot

local tutils = require(parent.tutils)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local AvatarSaveContext = require(AvatarExperienceSave.Context.AvatarSaveContext)
local ItemTypeEnum = AvatarExperienceModel.Enums.ItemTypeEnum
local getSubstateToTrackForChanges = require(AvatarExperienceSave.Utils.getSubstateToTrackForChanges)
local assetOrderRelativelyEqual = require(AvatarExperienceSave.Utils.assetOrderRelativelyEqual)

local Constants = AvatarExperienceCommon.Constants

local AvatarExperienceRodux = require(parent.AvatarExperienceRodux)

local function shouldInsertNewHistoryEntry(a, b)
	if
		FFlagSplitPaneAvatarInitialSnapshot
		and a.lastEquippedOutfitId ~= nil
		and b.lastEquippedOutfitId ~= nil
		and a.lastEquippedOutfitId ~= b.lastEquippedOutfitId
	then
		return true
	end
	local substateToTrack = getSubstateToTrackForChanges(a, true)
	local substateToTrack2 = getSubstateToTrackForChanges(b, true)

	if
		tutils.deepEqual(substateToTrack, substateToTrack2)
		and assetOrderRelativelyEqual(a, b, Constants.LAYERED_ASSET_TYPES)
		and assetOrderRelativelyEqual(a, b, Constants.ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE)
	then
		return false
	end

	local flag = true
	for _, tryOnItem in substateToTrack2.OutfitTryOn.TryOnItems or {} do
		if tryOnItem.itemType == ItemTypeEnum.Bundle and tutils.fieldCount(tryOnItem.bundleInfo or {}) == 0 then
			flag = false
			break
		end
	end
	return flag
end

return shouldInsertNewHistoryEntry