local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local Impressions = require(parent.Impressions)
local SharedFlags = require(parent.SharedFlags)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local getFriendStatusFromTileType = require(SocialCarousel.Analytics.getFriendStatusFromTileType)
local useSocialCarouselAnalytics = require(SocialCarousel.Analytics.useSocialCarouselAnalytics)
local Tile = require(SocialCarousel.Common.Enums).Tile
local buildUserSeenCollectionPayload = SocialLuaAnalytics.Analytics.buildUserSeenCollectionPayload
local useBatchedImpressions = Impressions.useBatchedImpressions
local FIntUserSeenCollectionBatchTimeMs = SharedFlags.FIntUserSeenCollectionBatchTimeMs
local FFlagLuaAppPYMKSendUserSeenCollection = SharedFlags.FFlagLuaAppPYMKSendUserSeenCollection
local FFlagLuaAppUserSeenCollectionUnifiedFields = SharedFlags.FFlagLuaAppUserSeenCollectionUnifiedFields
local FFlagShowRequestsInCarouselForAllUsers = SharedFlags.FFlagShowRequestsInCarouselForAllUsers

local function useTilesSeenCollection()
	local socialCarouselAnalytics = useSocialCarouselAnalytics()

	if FFlagLuaAppPYMKSendUserSeenCollection then
		local mapItem = React.useCallback(
			function(userId: string, index: number, data)
				return {
					userId = userId,
					index = index,
					presence = if data and data.presence then data.presence.userPresenceType else "Offline",

					friendStatus = getFriendStatusFromTileType(data and data.tileType).Name,
					recommendationContextType =
						if data and data.recommendationContextType then data.recommendationContextType else "None",

					recommendationRank = if data and data.recommendationRank then data.recommendationRank else -1,

					isRecommendation = data and data.tileType == Tile.Recommendation,
					universeId = if data and data.presence and data.presence.universeId and data.presence.universeId ~= ""
						then data.presence.universeId
						else -1,
				}
			end,
			{}
		)

		local tilesSeenCollection = socialCarouselAnalytics.tilesSeenCollection
		local callback = React.useCallback(function(p, p2: number)
			if not tilesSeenCollection then
				return
			end

			tilesSeenCollection(buildUserSeenCollectionPayload(p, p2))
		end, { tilesSeenCollection })

		local batchedImpressions = useBatchedImpressions({
			batchTimeMs = FIntUserSeenCollectionBatchTimeMs,
			mapItem = mapItem,
			onFlush = if tilesSeenCollection then callback else nil,
		})
		local addTileToCollection = React.useCallback(function(p: string, p2: number, p3)
			if
				FFlagShowRequestsInCarouselForAllUsers
				and p3
				and p3.tileType == Tile.FriendRequest
				and not p3.presence
			then
				return
			end
			batchedImpressions.addImpression(p, p2, p3)
		end, { batchedImpressions.addImpression })

		return React.useMemo(function()
			return { addTileToCollection = addTileToCollection }
		end, { addTileToCollection })
	end

	local ref = React.useRef({})
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef({})
	local ref4 = React.useRef({})
	local ref5 = React.useRef(0)

	local callback = React.useCallback(
		function()
			local current = ref.current

			if #current == 0 then
				return
			end

			local userIds = {}
			local texts = {}
			local presences = {}
			local recommendationRanks = {}
			local friendStatuses = {}
			local recommendationContextTypes = {}
			local list = {}
			local universeIds = {}

			for _, v in current do
				if v and v.userId and v.index then
					ref3.current[v.userId] = true

					table.insert(userIds, tostring(v.userId))
					table.insert(texts, tostring(v.index))
					table.insert(friendStatuses, v.friendStatus)
					table.insert(list, tostring(v.isRecommendation))
					table.insert(presences, tostring(v.presence))
					table.insert(universeIds, tostring(v.universeId))
					table.insert(recommendationContextTypes, tostring(v.recommendationContextType))
					table.insert(recommendationRanks, tostring(v.recommendationRank))
				end
			end

			if socialCarouselAnalytics.tilesSeenCollection then
				ref5.current += 1

				local userSeenCollectionPayload
				if FFlagLuaAppUserSeenCollectionUnifiedFields then
					userSeenCollectionPayload = buildUserSeenCollectionPayload(current, ref5.current)
				else
					userSeenCollectionPayload = {
						userIds = table.concat(userIds, ","),
						absolutePositions = table.concat(texts, ","),
						presences = table.concat(presences, ","),
						recommendationRanks = table.concat(recommendationRanks, ","),
						friendStatuses = table.concat(friendStatuses, ","),
						recommendationContextTypes = table.concat(recommendationContextTypes, ","),
						isRecommendations = table.concat(list, ","),
						universeIds = table.concat(universeIds, ","),
						tileCount = #userIds,
						sessionEventCount = ref5.current,
					}
				end
				socialCarouselAnalytics.tilesSeenCollection(userSeenCollectionPayload)
			end

			ref.current = {}
			ref4.current = {}
		end,
		{ socialCarouselAnalytics }
	)

	local addTileToCollection = React.useCallback(
		function(userId: string, index: number, data)
			if not userId or not index or ref3.current[userId] or ref4.current[userId] then
				return
			end

			if
				FFlagShowRequestsInCarouselForAllUsers
				and data
				and data.tileType == Tile.FriendRequest
				and not data.presence
			then
				return
			end

			ref4.current[userId] = true
			table.insert(ref.current, {
				userId = userId,
				index = index,
				presence = if data and data.presence then data.presence.userPresenceType else "Offline",

				friendStatus = getFriendStatusFromTileType(data and data.tileType).Name,
				recommendationContextType =
					if data and data.recommendationContextType then data.recommendationContextType else "None",

				recommendationRank = if data and data.recommendationRank then data.recommendationRank else -1,

				isRecommendation = data and data.tileType == Tile.Recommendation,
				universeId = if data and data.presence and data.presence.universeId and data.presence.universeId ~= ""
					then data.presence.universeId
					else -1,
			})

			if ref2.current then
				pcall(task.cancel, ref2.current)
			end
			ref2.current = task.delay(FIntUserSeenCollectionBatchTimeMs * 0.001, callback)
		end,
		{ callback }
	)

	React.useEffect(function()
		return function()
			if ref2.current then
				pcall(task.cancel, ref2.current)
			end
			ref2.current = nil
			callback()
		end
	end, {})

	return { addTileToCollection = addTileToCollection }
end

return useTilesSeenCollection