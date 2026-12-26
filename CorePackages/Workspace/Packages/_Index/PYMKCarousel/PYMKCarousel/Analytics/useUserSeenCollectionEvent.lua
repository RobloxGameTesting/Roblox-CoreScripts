local HttpService = game:GetService("HttpService")
local Package = script.Parent.Parent
local Constants = require(Package.Common.Constants)
local dependencies = require(Package.dependencies)
local parent = Package.Parent

local React = dependencies.React
local useSelector = dependencies.Hooks.useSelector
local getDeepValue = dependencies.SocialLibraries.Dictionary.getDeepValue

local formatRecommendationContextType = dependencies.SocialLuaAnalytics.Analytics.Formatters.formatRecommendationContextType
local buildUserSeenCollectionPayload = dependencies.SocialLuaAnalytics.Analytics.buildUserSeenCollectionPayload
local repeatValue = dependencies.SocialLuaAnalytics.Analytics.Formatters.repeatValue
local DataHydration = require(parent.DataHydration)
local Impressions = require(parent.Impressions)
local SharedFlags = require(parent.SharedFlags)

local EventNames = require(script.Parent.EventNames)
local getFriendStatus = require(script.Parent.getFriendStatus)
local useBatchedImpressions = Impressions.useBatchedImpressions

local FFlagMigrateFriendshipStatusesPYMK = require(Package.Flags.FFlagMigrateFriendshipStatusesPYMK)
local FIntUserSeenCollectionBatchTimeMs = SharedFlags.FIntUserSeenCollectionBatchTimeMs
local FFlagLuaAppUserSeenCollectionUnifiedFields = SharedFlags.FFlagLuaAppUserSeenCollectionUnifiedFields
local FFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagLuaAppEnableSduiHomePage
local FFlagPYMKCarouselStableSelectors = require(Package.Flags.FFlagPYMKCarouselStableSelectors)
local FFlagPymkCarouselExtendProps = SharedFlags.FFlagPymkCarouselExtendProps

local v = table.freeze({})

local presenceStore = DataHydration.Presence.PresenceStore.get()

local friendsStore = if FFlagMigrateFriendshipStatusesPYMK then DataHydration.Friends.FriendsStore.get() else nil

local function getHydratedFriendshipStatus(userId: string) -- 1 equivalent call inferred from this helper
	local friendshipStatus = friendsStore.GetFriendshipStatus(userId, { skipFetch = true })
	return if friendshipStatus then friendshipStatus.data(false) else nil
end

local function useUserSeenCollectionEvent(callback, data)
	local result
	if not FFlagMigrateFriendshipStatusesPYMK then
		result = useSelector(function(p)
			return getDeepValue(p, string.format("%s.Friends.friendshipStatus", Constants.RODUX_KEY))
				or (if FFlagPYMKCarouselStableSelectors then v else {})
		end)
	end
	local result2
	if not FFlagLuaAppEnableSduiHomePage then
		result2 = useSelector(function(p)
			return getDeepValue(
				p,
				string.format("%s.Friends.recommendations.hasIncomingFriendRequest", Constants.RODUX_KEY)
			) or (if FFlagPYMKCarouselStableSelectors then v else {})
		end)
	end

	local onFlush = React.useCallback(
		function(p, p2: number)
			local userSeenCollectionPayload = buildUserSeenCollectionPayload(p, p2)
			callback(EventNames.UserSeenCollection, {
				userId = userSeenCollectionPayload.userIds,
				absolutePosition = userSeenCollectionPayload.absolutePositions,
				presence = userSeenCollectionPayload.presences,
				recommendationRank = userSeenCollectionPayload.recommendationRanks,
				friendStatus = userSeenCollectionPayload.friendStatuses,
				recommendationContextType = userSeenCollectionPayload.recommendationContextTypes,
				isRecommendation = userSeenCollectionPayload.isRecommendations,
				universeId = userSeenCollectionPayload.universeIds,
				tileCount = userSeenCollectionPayload.tileCount,
				sessionEventCount = userSeenCollectionPayload.sessionEventCount,
				contentType =
					if FFlagLuaAppUserSeenCollectionUnifiedFields then userSeenCollectionPayload.contentType else nil,
				interactionUuid =
					if FFlagLuaAppUserSeenCollectionUnifiedFields then HttpService:GenerateGUID(false) else nil,

				collectionId = if FFlagLuaAppUserSeenCollectionUnifiedFields and data then data.collectionId else nil,

				collectionPosition =
					if FFlagLuaAppUserSeenCollectionUnifiedFields and data then data.collectionPosition else nil,

				positionsInRow = if FFlagLuaAppUserSeenCollectionUnifiedFields
					then userSeenCollectionPayload.absolutePositions
					else nil,
				rowNumbers = if FFlagLuaAppUserSeenCollectionUnifiedFields
					then repeatValue(1, userSeenCollectionPayload.tileCount)
					else nil,

				feedRowNumbers = if FFlagLuaAppUserSeenCollectionUnifiedFields and data and data.feedRowNumber
					then repeatValue(data.feedRowNumber, userSeenCollectionPayload.tileCount)
					else nil,

				totalNumberOfItems =
					if FFlagLuaAppUserSeenCollectionUnifiedFields and data then data.totalNumberOfItems else nil,
			})
		end,
		{
			callback,
			if FFlagLuaAppUserSeenCollectionUnifiedFields and data then data.collectionId else nil,
			if FFlagLuaAppUserSeenCollectionUnifiedFields and data then data.collectionPosition else nil,
			if FFlagLuaAppUserSeenCollectionUnifiedFields and data then data.feedRowNumber else nil,
			if FFlagLuaAppUserSeenCollectionUnifiedFields and data then data.totalNumberOfItems else nil,
		}
	)

	local mapItem = React.useCallback(
		function(userId: string, p: number, data)
			if not data or data.isButtonTile or data.isTooltip then
				return nil
			end

			local data2 = presenceStore.GetPresenceByUserId(tostring(userId), { skipFetch = true }).data(false) or {}
			local universeId
			if data2.universeId ~= nil and tostring(data2.universeId) ~= "" then
				universeId = data2.universeId
			else
				universeId = -1
			end

			return {
				userId = userId,
				index = data.absolutePosition or p,
				presence = data2.userPresenceType or "Offline",
				friendStatus = getFriendStatus(
					if FFlagMigrateFriendshipStatusesPYMK then getHydratedFriendshipStatus(userId) else result[userId], -- inferred equivalent call
					if FFlagPymkCarouselExtendProps then (if FFlagLuaAppEnableSduiHomePage or data.hasIncomingFriendRequest ~= nil then data.hasIncomingFriendRequest else result2[userId]) elseif FFlagLuaAppEnableSduiHomePage then data.hasIncomingFriendRequest else result2[userId]
				),
				recommendationContextType = if data.recommendationContextType
					then formatRecommendationContextType(data.recommendationContextType)
					else "None",

				recommendationRank = data.recommendationRank or -1,
				isRecommendation = true,
				universeId = universeId,
			}
		end,
		{
			if not FFlagMigrateFriendshipStatusesPYMK then result else nil,
			result2,
		}
	)

	local batchedImpressions = useBatchedImpressions({
		batchTimeMs = FIntUserSeenCollectionBatchTimeMs,
		mapItem = mapItem,
		onFlush = onFlush,
	})

	return React.useMemo(function()
		return { addTileToCollection = batchedImpressions.addImpression }
	end, { batchedImpressions.addImpression })
end

return useUserSeenCollectionEvent