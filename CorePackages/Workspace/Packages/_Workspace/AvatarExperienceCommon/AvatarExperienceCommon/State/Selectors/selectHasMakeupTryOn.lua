local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local isMakeupAssetType = require(AvatarExperienceCommon.Utils.isMakeupAssetType)
local selectTryOnItems = require(script.Parent.selectTryOnItems)

local function selectHasMakeupTryOn(p): boolean
	for _, tryOnItem in selectTryOnItems(p) do
		if tryOnItem.selectedInTryOnManager and tryOnItem.itemType and isMakeupAssetType(tryOnItem.itemSubType) then
			return true
		end
	end
	return false
end

return selectHasMakeupTryOn