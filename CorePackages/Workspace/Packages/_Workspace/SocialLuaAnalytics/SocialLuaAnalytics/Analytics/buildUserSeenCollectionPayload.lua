local SocialLuaAnalytics = script:FindFirstAncestor("SocialLuaAnalytics")
local parent = SocialLuaAnalytics.Parent

local FFlagLuaAppUserSeenCollectionUnifiedFields = require(parent.SharedFlags).FFlagLuaAppUserSeenCollectionUnifiedFields

local function buildUserSeenCollectionPayload(items, sessionEventCount: number)
	local userIds = {}
	local texts = {}
	local presences = {}
	local recommendationRanks = {}
	local friendStatuses = {}
	local recommendationContextTypes = {}
	local list = {}
	local universeIds = {}

	for _, item in items do
		table.insert(userIds, tostring(item.userId))
		table.insert(texts, tostring(item.index))
		table.insert(presences, tostring(item.presence))
		table.insert(recommendationRanks, tostring(item.recommendationRank))
		table.insert(friendStatuses, tostring(item.friendStatus))
		table.insert(recommendationContextTypes, tostring(item.recommendationContextType))
		table.insert(list, tostring(item.isRecommendation))
		table.insert(universeIds, tostring(item.universeId))
	end

	return {
		userIds = table.concat(userIds, ","),
		absolutePositions = table.concat(texts, ","),
		presences = table.concat(presences, ","),
		recommendationRanks = table.concat(recommendationRanks, ","),
		friendStatuses = table.concat(friendStatuses, ","),
		recommendationContextTypes = table.concat(recommendationContextTypes, ","),
		isRecommendations = table.concat(list, ","),
		universeIds = table.concat(universeIds, ","),
		tileCount = #userIds,
		sessionEventCount = sessionEventCount,
		contentType = FFlagLuaAppUserSeenCollectionUnifiedFields and "User" or nil,
	}
end

return buildUserSeenCollectionPayload