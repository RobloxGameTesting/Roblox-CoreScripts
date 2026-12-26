local HttpService = game:GetService("HttpService")
local SocialCarousel = script:FindFirstAncestor("SocialCarousel")
local parent = SocialCarousel.Parent
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local UIBlox = require(parent.UIBlox)

local useSocialCarouselContext = require(SocialCarousel.Contexts.useSocialCarouselContext)
local initializeSocialCarouselAnalytics = require(SocialCarousel.Analytics.initializeSocialCarouselAnalytics)
local EventNames = require(SocialCarousel.Analytics.EventNames)
local getFriendStatusFromTileType = require(SocialCarousel.Analytics.getFriendStatusFromTileType)
local Types = require(SocialCarousel.Common.Types)

local RetrievalStatus = UIBlox.App.Loading.Enum.RetrievalStatus
local Flags = require(SocialCarousel.Flags)
local FFlagSocialCarouselEnableUserSeenEvents = Flags.FFlagSocialCarouselEnableUserSeenEvents

local FFlagSocialCarouselLogNewFriendRequestsBadge = require(SocialCarousel.Flags.FFlagSocialCarouselLogNewFriendRequestsBadge)
local FFlagSocialCarouselShareQREnabled = SharedFlags.FFlagSocialCarouselShareQREnabled
local FFlagLuaAppUserSeenCollectionUnifiedFields = SharedFlags.FFlagLuaAppUserSeenCollectionUnifiedFields
local FFlagSocialCarouselInGamePlayIcon = SharedFlags.FFlagSocialCarouselInGamePlayIcon

local repeatValue = SocialLuaAnalytics.Analytics.Formatters.repeatValue

local function useSocialCarouselAnalytics()
	local socialCarouselContext = useSocialCarouselContext()

	local result = React.useMemo(function()
		local sortAnalyticsData = socialCarouselContext.sortAnalyticsData

		return initializeSocialCarouselAnalytics({
			infoForAllEvents = {
				sortIndex = sortAnalyticsData and sortAnalyticsData.sortIndex or nil,
				sortId = sortAnalyticsData and sortAnalyticsData.sortId or nil,
				appPage = sortAnalyticsData and sortAnalyticsData.appPage or nil,
				rowNumber = 1,

				feedRowNumber = sortAnalyticsData and sortAnalyticsData.startRow or nil,
			},
		})
	end, { socialCarouselContext.sortAnalyticsData })

	local source = socialCarouselContext.source or ""

	local userPressed = React.useCallback(
		function(data, p)
			result.fireAnalyticsEvent(EventNames.UserPressed, {
				presence = if data.presence then data.presence.userPresenceType else "Offline",
				absolutePosition = p.absolutePosition,
				positionInRow = p.absolutePosition,
				friendId = data.id,
				friendStatus = getFriendStatusFromTileType(data.tileType),
				recommendationContextType = data.contextType,
				recommendationRank = data.rank,
				isRecommendation = if data.contextType then true else false,
				universeId = if data.presence then data.presence.universeId else nil,
				source = source,
				interactionUuid = HttpService:GenerateGUID(false),
				tileClickTarget = if FFlagSocialCarouselInGamePlayIcon then p.tileClickTarget else nil,
			})
		end,
		{
			source,
			result,
		}
	)

	local v = if FFlagSocialCarouselEnableUserSeenEvents
		then React.useCallback(function(data, p)
			result.fireAnalyticsEvent(EventNames.UserSeen, {
				userId = data.id,
				presence = if data.presence then data.presence.userPresenceType else "Offline",
				absolutePosition = p.absolutePosition,
				friendStatus = getFriendStatusFromTileType(data.tileType),
				recommendationContextType = data.contextType,
				recommendationRank = if data.contextType then data.rank else nil,
				isRecommendation = if data.contextType then true else false,
				source = source,
				universeId = if data.presence then data.presence.universeId else nil,
			})
		end, { source })
		else nil

	local tilesSeenCollection = React.useCallback(
		function(params)
			local sortAnalyticsData
			if FFlagLuaAppUserSeenCollectionUnifiedFields then
				sortAnalyticsData = socialCarouselContext.sortAnalyticsData
			end

			local startRow
			if FFlagLuaAppUserSeenCollectionUnifiedFields and sortAnalyticsData then
				startRow = sortAnalyticsData.startRow
			end

			result.fireAnalyticsEvent(EventNames.TilesSeenCollection, {
				userId = params.userIds,
				absolutePosition = params.absolutePositions,
				presence = params.presences,
				recommendationRank = params.recommendationRanks,
				friendStatus = params.friendStatuses,
				recommendationContextType = params.recommendationContextTypes,
				isRecommendation = params.isRecommendations,
				universeId = params.universeIds,
				tileCount = params.tileCount,
				source = source,
				sessionEventCount = params.sessionEventCount,
				contentType = if FFlagLuaAppUserSeenCollectionUnifiedFields then params.contentType else nil,
				interactionUuid =
					if FFlagLuaAppUserSeenCollectionUnifiedFields then HttpService:GenerateGUID(false) else nil,

				collectionId = if FFlagLuaAppUserSeenCollectionUnifiedFields and sortAnalyticsData
					then sortAnalyticsData.sortId
					else nil,

				collectionPosition = if FFlagLuaAppUserSeenCollectionUnifiedFields and sortAnalyticsData
					then sortAnalyticsData.sortIndex
					else nil,

				positionsInRow = if FFlagLuaAppUserSeenCollectionUnifiedFields then params.absolutePositions else nil,

				rowNumbers =
					if FFlagLuaAppUserSeenCollectionUnifiedFields then repeatValue(1, params.tileCount) else nil,

				feedRowNumbers = if FFlagLuaAppUserSeenCollectionUnifiedFields and startRow
					then repeatValue(startRow, params.tileCount)
					else nil,

				totalNumberOfItems =
					if FFlagLuaAppUserSeenCollectionUnifiedFields then #socialCarouselContext.tiles else nil,
			})
		end,
		{
			source,
			result,
			socialCarouselContext.sortAnalyticsData,
			socialCarouselContext.tiles,
		}
	)

	local startSquadPressed = React.useCallback(
		function(absolutePosition: number)
			result.fireAnalyticsEvent(EventNames.StartSquadPressed, {
				absolutePosition = absolutePosition,
				source = source,
			})
		end,
		{
			source,
			result,
		}
	)

	local v2 = if FFlagSocialCarouselShareQREnabled
		then React.useCallback(
			function(absolutePosition: number)
				result.fireAnalyticsEvent(EventNames.ShareQRPressed, {
					absolutePosition = absolutePosition,
					source = source,
				})
			end,
			{
				source,
				result,
			}
		)
		else nil

	local addFriendsPressed = React.useCallback(
		function(p: number)
			result.fireAnalyticsEvent(EventNames.ViewAddFriends, {
				friendCount = socialCarouselContext.friendCount,
				absolutePosition = p,
				positionInRow = p,
				recommendationCount = socialCarouselContext.recommendationCount,
				requestCount = socialCarouselContext.friendRequestCount,
				source = source,
				interactionUuid = HttpService:GenerateGUID(false),
			})
		end,
		{
			socialCarouselContext.friendCount,
			socialCarouselContext.recommendationCount,
			socialCarouselContext.friendRequestCount,
			source,
			result,
		}
	)

	local v3 = if FFlagSocialCarouselLogNewFriendRequestsBadge
		then React.useCallback(function(data)
			result.fireAnalyticsEvent(EventNames.AddFriendsTileSeen, {
				newRequestCount = data.newRequestCount,
				previousCount = data.previousCount,
				trigger = data.trigger,
				badgeEnabled = data.badgeEnabled,
				badgeShown = data.badgeShown,
				badgeCapped = data.badgeCapped,
				absolutePosition = data.absolutePosition,
				source = source,
			})
		end, { source, result })
		else nil

	local friendsHeaderPressed = React.useCallback(
		function()
			result.fireAnalyticsEvent(EventNames.ViewAllFriends, {
				friendCount = socialCarouselContext.friendCount,
				recommendationCount = socialCarouselContext.recommendationCount,
				source = source,
			})
		end,
		{
			socialCarouselContext.friendCount,
			socialCarouselContext.recommendationCount,
			source,
			result,
		}
	)

	local reportLoadingEvent = React.useCallback(
		function(fetch: string, value: number)
			local loadingTime
			if not value or typeof(value) ~= "number" or value < 0 then
				loadingTime = 0
			else
				loadingTime = value
			end

			result.fireAnalyticsEvent(EventNames.FriendsCarouselUILoadingTime, {
				loadingTime = loadingTime,
				fetch = fetch,
				status = RetrievalStatus.Done.rawValue(),
				source = source,
			})
		end,
		{
			source,
			result,
		}
	)

	return {
		userPressed = userPressed,
		userSeen = if FFlagSocialCarouselEnableUserSeenEvents then v else nil,
		tilesSeenCollection = tilesSeenCollection,
		addFriendsPressed = addFriendsPressed,
		addFriendsTileSeen = if FFlagSocialCarouselLogNewFriendRequestsBadge then v3 else nil,
		friendsHeaderPressed = friendsHeaderPressed,
		reportLoadingEvent = reportLoadingEvent,
		startSquadPressed = startSquadPressed,
		shareQRPressed = if FFlagSocialCarouselShareQREnabled then v2 else nil,
	}
end

return useSocialCarouselAnalytics