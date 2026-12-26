local VerifiedBadges = script:FindFirstAncestor("VerifiedBadges")

local Rodux = require(VerifiedBadges.Parent.Rodux)
local Cryo = require(VerifiedBadges.Parent.Cryo)
local dependencies = require(VerifiedBadges.dependencies)

local UsersNetworking = dependencies.UsersNetworking
local FriendsNetworking = dependencies.FriendsNetworking

local v = {}

local function fn(p, list)
	local nonesById = {}

	for _, item in ipairs(list) do
		nonesById[tostring(item.id)] = if item.hasVerifiedBadge then true else Cryo.None
	end

	return Cryo.Dictionary.join(p, nonesById)
end

return Rodux.createReducer(v, {
	[UsersNetworking.GetUserV2FromUserId.Succeeded.name] = function(p, p2)
		return fn(p, { p2.responseBody })
	end,

	[FriendsNetworking.GetFriendsFromUserId.Succeeded.name] = function(p, p2)
		return fn(p, p2.responseBody.data)
	end,

	AddGameDetails = function(p, p2)
		local nones = {}

		for _, gameDetail in pairs(p2.gameDetails) do
			local id = tostring(gameDetail.creator.id)
			local kind = gameDetail.creator.type
			local hasVerifiedBadge = gameDetail.creator.hasVerifiedBadge

			if kind == Enum.CreatorType.User.Name then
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

			if kind == Enum.CreatorType.User.Name then
				nones[id] = if hasVerifiedBadge then true else Cryo.None
			end
		end

		return Cryo.Dictionary.join(p, nones)
	end,

	SetAssetInfoFromCatalogItemAction = function(p, assetInfoFromCatalogItemAction)
		local creatorType = assetInfoFromCatalogItemAction.assetData.creatorType
		if creatorType ~= Enum.CreatorType.User.Name then
			return p
		end

		local creatorTargetId = tostring(assetInfoFromCatalogItemAction.assetData.creatorTargetId)
		local creatorHasVerifiedBadge = assetInfoFromCatalogItemAction.assetData.creatorHasVerifiedBadge
		return Cryo.Dictionary.join(p, {
			[creatorTargetId] = if creatorHasVerifiedBadge then true else Cryo.None,
		})
	end,
})