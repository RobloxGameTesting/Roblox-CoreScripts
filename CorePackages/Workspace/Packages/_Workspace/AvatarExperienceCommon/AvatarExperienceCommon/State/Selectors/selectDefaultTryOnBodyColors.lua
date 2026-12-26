local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local Constants = require(AvatarExperienceCommon.Constants)

local function selectDefaultTryOnBodyColors(p)
	local outfitTryOn = p.AvatarExperience.AvatarScene.OutfitTryOn
	local outfitInfos = p.AvatarExperience.AvatarEditor.OutfitInfos
	local outfitIdMap = outfitTryOn.OutfitIdMap
	for _, tryOnItem in outfitTryOn.TryOnItems do
		if
			outfitIdMap
			and tryOnItem.itemType == "Bundle"
			and tryOnItem.itemSubType == Constants.BODY_BUNDLE_TYPE_ID
			and tryOnItem.receivedBundleInfo
		then
			local outfitId = outfitIdMap[tryOnItem.itemId]
			local outfitInfo = if outfitId then outfitInfos[outfitId] else nil
			return if outfitInfo then outfitInfo.bodyColor3s else nil
		end
	end
	return nil
end

return selectDefaultTryOnBodyColors