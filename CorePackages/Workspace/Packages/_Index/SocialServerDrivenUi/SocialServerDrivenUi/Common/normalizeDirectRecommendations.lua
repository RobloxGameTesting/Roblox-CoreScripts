local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local PYMKCarousel = require(parent.PYMKCarousel)
local FriendsRecommendations = require(parent.DataHydration.FriendsRecommendations)
local ContextType = FriendsRecommendations.Enums.ContextType
local FFlagShowClassmatesOnPYMK = require(parent.SharedFlags.FFlagShowClassmatesOnPYMK)
local FFlagProfilePlatformSeededPymk = require(parent.SharedFlags).FFlagProfilePlatformSeededPymk

local RecommendationType = FriendsRecommendations.FriendRecommendations.RecommendationType

local function normalizeDirectRecommendations(items, byId)
	local directRecommendations = {}

	for _, item in items do
		local entry = byId[item.id]
		if entry == nil then
			continue
		end

		if entry.recommendationType == RecommendationType.User then
			local mutualFriendsCount = entry.mutualFriendsCount or 0
			local contextType
			if entry.contextType == ContextType.MutualFriends and mutualFriendsCount > 0 then
				contextType = ContextType.MutualFriends
			elseif entry.contextType == ContextType.Frequents then
				contextType = ContextType.Frequents
			elseif FFlagShowClassmatesOnPYMK and entry.contextType == ContextType.Classmates then
				contextType = ContextType.Classmates
			elseif FFlagProfilePlatformSeededPymk and entry.contextType == ContextType.FriendOfSeed then
				contextType = ContextType.FriendOfSeed
			else
				contextType = ContextType.None
			end

			table.insert(directRecommendations, {
				id = item.id,
				rank = item.rank,
				contextType = contextType,
				mutualFriendsCount = mutualFriendsCount,
				hasIncomingFriendRequest = item.hasPendingFriendRequest,
			})
		elseif entry.recommendationType == RecommendationType.Contact then
			table.insert(directRecommendations, {
				id = item.id,
				rank = item.rank,
				contextType = ContextType.Contacts,
				mutualFriendsCount = 0,
				hasIncomingFriendRequest = item.hasPendingFriendRequest,
				entityDisplayName = entry.contactName,
				thumbnailEntities = {
					avatarImageUrl = entry.avatarThumbnailUrl,
					headshotImageUrl = entry.headshotThumbnailUrl,
				},
			})
		end
	end

	return directRecommendations
end

return normalizeDirectRecommendations