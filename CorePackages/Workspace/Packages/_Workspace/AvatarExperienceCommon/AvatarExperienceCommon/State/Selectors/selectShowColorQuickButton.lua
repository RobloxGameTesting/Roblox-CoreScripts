local selectTryOnBodyIds = require(script.Parent.selectTryOnBodyIds)

local function selectShowColorQuickButton(props): boolean
	local tryOnBodyIds = selectTryOnBodyIds(props)

	local lastToggledItem = props.AvatarExperience.AvatarScene.OutfitTryOn.LastToggledItem

	for _, tryOnBodyId in tryOnBodyIds do
		local bundleInfo = props.AvatarExperience.Common.BundleInfos[tryOnBodyId]

		if bundleInfo and bundleInfo.isRecolorable and lastToggledItem and lastToggledItem.itemId == tryOnBodyId then
			return true
		end
	end
	return false
end

return selectShowColorQuickButton