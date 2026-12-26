local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")
local parent = AvatarExperienceSave.Parent
local FFlagSplitPaneAvatarInitialSnapshot = require(parent.SharedFlags).FFlagSplitPaneAvatarInitialSnapshot

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local getSubstateToTrackForChanges = require(script.Parent.getSubstateToTrackForChanges)
local assetOrderRelativelyEqual = require(script.Parent.assetOrderRelativelyEqual)

local tutils = require(parent.tutils)

local AvatarSaveContext = require(AvatarExperienceSave.Context.AvatarSaveContext)

local Constants = AvatarExperienceCommon.Constants

local function shouldReplaceLastHistoryEntry(a, b)
	if FFlagSplitPaneAvatarInitialSnapshot and a.lastEquippedOutfitId == nil and b.lastEquippedOutfitId ~= nil then
		return true
	end

	return not tutils.deepEqual(
		getSubstateToTrackForChanges(a, false),
		getSubstateToTrackForChanges(b, false)
	) and tutils.deepEqual(
		getSubstateToTrackForChanges(a, true),
		getSubstateToTrackForChanges(b, true)
	) and assetOrderRelativelyEqual(a, b, Constants.LAYERED_ASSET_TYPES) and assetOrderRelativelyEqual(
		a,
		b,
		Constants.ASSET_TYPE_ID_STRING_TO_MAKEUP_TYPE
	)
end

return shouldReplaceLastHistoryEntry