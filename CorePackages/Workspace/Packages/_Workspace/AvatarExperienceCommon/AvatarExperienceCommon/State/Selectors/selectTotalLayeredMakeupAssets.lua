local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local isMakeupAssetType = require(AvatarExperienceCommon.Utils.isMakeupAssetType)
local selectTryOnItems = require(script.Parent.selectTryOnItems)
local selectEquippedLayeredMakeupAssets = require(script.Parent.selectEquippedLayeredMakeupAssets)

local function selectTotalLayeredMakeupAssets(p)
	local len = #selectEquippedLayeredMakeupAssets(p)

	local count = 0
	for _, tryOnItem in selectTryOnItems(p) do
		if tryOnItem.selectedInTryOnManager and tryOnItem.itemType and isMakeupAssetType(tryOnItem.itemSubType) then
			count += 1
		end
	end

	return len + count
end

return selectTotalLayeredMakeupAssets