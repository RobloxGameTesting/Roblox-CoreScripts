local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local AvatarExperienceFlags = require(AvatarExperienceCommon.Parent.AvatarExperienceFlags)
local FFlagAXOutfitSaveSkipUnownedTryOnBackground = AvatarExperienceFlags.FFlagAXOutfitSaveSkipUnownedTryOnBackground

local selectActiveBackground = require(script.Parent.selectActiveBackground)
local selectTryOnBackgroundId = require(script.Parent.selectTryOnBackgroundId)
local NO_BACKGROUND_ASSET_ID = require(script.Parent.constants).NO_BACKGROUND_ASSET_ID

local function isAssetOwned(player, backgroundAssetId: number): boolean -- 1 equivalent call inferred from this helper
	local avatarExperience = player and player.AvatarExperience or player
	local assetInfos = avatarExperience and avatarExperience.Common and avatarExperience.Common.AssetInfos
	local assetInfo = assetInfos and assetInfos[tostring(backgroundAssetId)]
	return assetInfo ~= nil and assetInfo.isOwned == true
end

local function buildOutfitProfileConfiguration(p)
	local backgroundAssetId = selectActiveBackground(p)

	if
		FFlagAXOutfitSaveSkipUnownedTryOnBackground
		and backgroundAssetId ~= nil
		and backgroundAssetId == selectTryOnBackgroundId(p)
		and not isAssetOwned(p, backgroundAssetId) -- inferred equivalent call
	then
		backgroundAssetId = selectActiveBackground(p, { ignoreTryOn = true })
	end

	return {
		BackgroundAssetId = if backgroundAssetId ~= nil then backgroundAssetId else NO_BACKGROUND_ASSET_ID,
	}
end

return buildOutfitProfileConfiguration