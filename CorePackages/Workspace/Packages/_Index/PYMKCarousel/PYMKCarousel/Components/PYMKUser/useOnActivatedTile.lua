local HttpService = game:GetService("HttpService")
local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)
local parent = Package.Parent

local React = dependencies.React
local Constants = require(Package.Common.Constants)
local SocialCommon = require(parent.SocialCommon)
local UserList = require(parent.UserList)
local recommendationContextType = dependencies.RoduxFriends.Enums.RecommendationContextType
local getRecommendationContextualInfoType = SocialCommon.Utils.getRecommendationContextualInfoType
local Analytics = require(Package.Analytics)
local getFriendStatus = require(Package.Analytics.getFriendStatus)
local EventNames = Analytics.EventNames
local AnalyticsTypes = require(Package.Analytics.AnalyticsTypes)
local FFlagPymkCarouselExtendProps = require(parent.SharedFlags).FFlagPymkCarouselExtendProps
local FFlagPYMKViewProfileAfterAccept = require(Package.Flags.FFlagPYMKViewProfileAfterAccept)
local useGetFriendshipStatus = require(parent.FriendsHydrationReact).useGetFriendshipStatus

local v = { skipFetch = true }

local function useOnActivatedTile(data)
	local friendshipStatus = data.friendshipStatus
	if FFlagPYMKViewProfileAfterAccept then
		friendshipStatus = useGetFriendshipStatus(data.userId, v)
	end

	local mutualFriendsCount = React.useMemo(function()
		if data.recommendation.mutualFriendsCount then
			return data.recommendation.mutualFriendsCount
		end

		if data.recommendation.mutualFriendsList then
			return #data.recommendation.mutualFriendsList
		end

		return nil
	end, { data.recommendation.mutualFriendsCount, data.recommendation.mutualFriendsList })

	local callback = React.useCallback(
		function()
			local openProfilePeekView = data.openProfilePeekView
			local userId = data.userId
			local absolutePosition = data.absolutePosition

			local source
			if FFlagPymkCarouselExtendProps then
				source = if data.analyticsSurface
					then data.analyticsSurface.source
					else Constants.HomepagePYMKCarouselSourceName
			else
				source = Constants.HomepagePYMKCarouselSourceName
			end

			local recommendationSessionId = data.recommendationSessionId
			local rank = data.recommendation.rank
			local recommendationContextType2 = data.recommendation.contextType
				and data.recommendation.contextType.rawValue()
				or nil

			local recommendationContextualInfoType = getRecommendationContextualInfoType(data.recommendation)
			local contactProps

			if data.recommendation.contextType == recommendationContextType.Contacts then
				contactProps = {
					contactId = data.userId,
					avatarImageUrl = if data.recommendation.thumbnailEntities
						then data.recommendation.thumbnailEntities.avatarImageUrl
						else nil,

					contactName = data.recommendation.entityDisplayName,
				}
			else
				contactProps = nil
			end

			local v = {
				absolutePosition = absolutePosition,
				source = source,
				isRecommendation = true,

				mutualFriendsCount = mutualFriendsCount,
				recommendationSessionId = recommendationSessionId,
				recommendationRank = rank,
				recommendationContextType = recommendationContextType2,
				contextualInfoType = recommendationContextualInfoType,
				contactProps = contactProps,
				profileType = data.recommendation.contextType == recommendationContextType.Contacts and "FromContacts"
					or nil,
			}

			openProfilePeekView(userId, v)
		end,
		{
			data.openProfilePeekView,
			data.userId,
			data.absolutePosition,
			mutualFriendsCount,
			data.recommendationSessionId,
			data.recommendation,
			if FFlagPymkCarouselExtendProps then data.analyticsSurface else nil,
		}
	)

	local callback2 = React.useCallback(
		function()
			callback()
			data.fireAnalyticsEvent(EventNames.UserPressed, {
				recommendationId = data.userId,
				friendStatus = getFriendStatus(friendshipStatus, data.recommendation.hasIncomingFriendRequest),
				recommendationContextType = data.recommendation.contextType,
				recommendationRank = data.recommendation.rank,
				absolutePosition = data.absolutePosition,
				positionInRow = data.absolutePosition,
				contactId =
					if data.recommendation.contextType == recommendationContextType.Contacts then data.userId else nil,

				presence = data.userPresenceType,
				interactionUuid = HttpService:GenerateGUID(false),
			})
		end,
		{
			callback,
			data.fireAnalyticsEvent,
			data.userId,
			friendshipStatus,
			data.absolutePosition,
			data.userPresenceType,
			data.recommendation.hasIncomingFriendRequest,
			data.recommendation.contextType,
			data.recommendation.rank,
		}
	)

	return callback2
end

return useOnActivatedTile