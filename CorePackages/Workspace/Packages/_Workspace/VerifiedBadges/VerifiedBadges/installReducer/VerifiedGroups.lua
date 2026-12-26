local VerifiedBadges = script:FindFirstAncestor("VerifiedBadges")

local Rodux = require(VerifiedBadges.Parent.Rodux)
local Cryo = require(VerifiedBadges.Parent.Cryo)

local v = {}

return Rodux.createReducer(v, {
	AddGameDetails = function(p, p2)
		local nones = {}

		for _, gameDetail in pairs(p2.gameDetails) do
			local id = tostring(gameDetail.creator.id)
			local kind = gameDetail.creator.type
			local hasVerifiedBadge = gameDetail.creator.hasVerifiedBadge

			if kind == Enum.CreatorType.Group.Name then
				nones[id] = if hasVerifiedBadge then true else Cryo.None
			end
		end

		return Cryo.Dictionary.join(p, nones)
	end,

	AddGameDetailsV2 = function(p, p2)
		local nones = {}

		for _, gameDetail in pairs(p2.gameDetails) do
			local id = tostring(gameDetail.creator.id)
			local kind = gameDetail.creator.type
			local hasVerifiedBadge = gameDetail.creator.hasVerifiedBadge
			if kind == Enum.CreatorType.Group.Name then
				nones[id] = if hasVerifiedBadge then true else Cryo.None
			end
		end
		return Cryo.Dictionary.join(p, nones)
	end,

	SetAssetInfoFromCatalogItemAction = function(p, assetInfoFromCatalogItemAction)
		local creatorType = assetInfoFromCatalogItemAction.assetData.creatorType
		if creatorType ~= Enum.CreatorType.Group.Name then
			return p
		end

		local creatorTargetId = tostring(assetInfoFromCatalogItemAction.assetData.creatorTargetId)
		local creatorHasVerifiedBadge = assetInfoFromCatalogItemAction.assetData.creatorHasVerifiedBadge
		return Cryo.Dictionary.join(p, {
			[creatorTargetId] = if creatorHasVerifiedBadge then true else Cryo.None,
		})
	end,
})