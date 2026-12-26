local FriendsCommon = script:FindFirstAncestor("FriendsCommon")
local parent = FriendsCommon.Parent

local ApolloLocalState = require(parent.ApolloLocalState)
local queries = ApolloLocalState.queries

local ApolloFriends = require(parent.ApolloFriends)
local ApolloPresence = require(parent.ApolloPresence)

local GraphQLServer = require(parent.GraphQLServer)

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local LoggingProtocol = require(parent.LoggingProtocol)

local function rtnPresenceToGraphQLPresence(updatedPresence)
	return {
		id = tostring(updatedPresence.userId),
		userPresenceType = ApolloPresence.Formatters.formatNumberToPresenceType(updatedPresence.userPresenceType),
		lastLocation = updatedPresence.lastLocation,
		lastOnline = updatedPresence.lastOnline or "",
		gameId = updatedPresence.gameId or "",
		placeId = updatedPresence.placeId and tostring(updatedPresence.placeId) or "",
		rootPlaceId = updatedPresence.rootPlaceId and tostring(updatedPresence.rootPlaceId) or "",
		universeId = updatedPresence.universeId and tostring(updatedPresence.universeId) or "",
		__typename = "UserPresence",
	}
end

local function toUserIdToFriendMap(onlineFriendsByUserId)
	local clonesById = {}
	for _, onlineFriend in onlineFriendsByUserId do
		clonesById[onlineFriend.id] = table.clone(onlineFriend)
	end

	return clonesById
end

local function userIdFriendMapToList(userIdToFriendMap) -- 1 equivalent call inferred from this helper
	local friendMaps = {}
	for _, friendMap in userIdToFriendMap do
		table.insert(friendMaps, friendMap)
	end

	return friendMaps
end

local emitter = SocialLuaAnalytics.Telemetry.createEmitter({
	telemetryImpl = LoggingProtocol.default,
	defaultTelemetryConfig = {
		throttlingThousandths = game:DefineFastInt("FriendsCommonAnalyticsThrottlingThousandths", 10000),
		links = "https://docs.google.com/document/d/1uRCdl8pEuiW9wDiOTL39JPMGLhgxtpvVgiXovE8Xof4",
	},
	getSharedInfo = function()
		return {}
	end,
})

local telemetry = SocialLuaAnalytics.Telemetry.new({
	name = "FriendsSortFeRtnMessage",
	description = "User received an rtn message v2",
	lastUpdated = { 2026, 3, 18 },
	backendsList = {
		{
			type = "EventIngest",
			format = function(value, _)
				return value
			end,
		},
	},
})

local function handlePresenceEventWithScores(data)
	local variables = {
		userId = data.localUserId,
		sort = ApolloFriends.Enums.Sort.FriendshipScore,
	}

	local query = data.apolloClient:readQuery({
		query = queries.onlineFriendsByUserId,
		variables = variables,
	})

	local userIdToFriendMap
	if query and query.onlineFriendsByUserId then
		userIdToFriendMap = toUserIdToFriendMap(query.onlineFriendsByUserId)
	else
		userIdToFriendMap = {}
	end

	local userIds = {}
	for _, updatedPresence in pairs(data.updatedPresences) do
		local userId = tostring(updatedPresence.userId)
		local sortScore = data.updatedSortScores[userId]

		table.insert(userIds, userId)

		if updatedPresence.userPresenceType == 0 then
			userIdToFriendMap[userId] = nil
		elseif userIdToFriendMap[userId] ~= nil then
			local friendMap = userIdToFriendMap[userId]
			friendMap.presence = rtnPresenceToGraphQLPresence(updatedPresence)
			friendMap.sortScore = sortScore
		else
			local v = {}
			v.__typename = "Friend"
			v.id = tostring(updatedPresence.userId)
			v.targetUserId = data.localUserId
			v.presence = rtnPresenceToGraphQLPresence(updatedPresence)
			v.sortScore = sortScore
			userIdToFriendMap[userId] = v
		end
	end

	local onlineFriendsByUserId = userIdFriendMapToList(userIdToFriendMap) -- inferred equivalent call
	data.apolloClient:writeQuery({
		query = queries.onlineFriendsByUserId,
		variables = variables,
		data = { onlineFriendsByUserId = onlineFriendsByUserId },
	})

	if data.rtnMessageId ~= nil then
		local v = {
			messageId = data.rtnMessageId,
			userId = tonumber(data.localUserId),
			friendIds = table.concat(userIds, ","),
			sortType = "Carousel",
		}
		emitter.emit(telemetry, v)
	end
end

return handlePresenceEventWithScores