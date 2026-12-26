local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)

local RoduxFriends = dependencies.RoduxFriends
local Players = dependencies.Players
local llama = dependencies.llama

local transformOmniRecommendationsToActions = require(script.Parent.transformOmniRecommendationsToActions)
local OmniTypes = require(PYMKCarousel.Common.OmniTypes)
local Constants = require(PYMKCarousel.Common.Constants)
local RecommendationContextType = RoduxFriends.Enums.RecommendationContextType
local SocialCommon = dependencies.SocialCommon
local RecommendationSourceEnum = SocialCommon.Enums.RecommendationSourceEnum
local ContextualInfoTypes = SocialCommon.Enums.ContextualInfoTypes

local function fn(contextType: string?) -- 1 equivalent call inferred from this helper
	local recommendationContextType = RecommendationContextType.fromRawValue(contextType)
	return recommendationContextType and recommendationContextType ~= RecommendationContextType.None
end

local function fn2(data, p: number, data2)
	local contextType = if fn(data.contextType) then data.contextType else data2.contextType -- inferred equivalent call

	local mutualFriendsCount = data2.mutualFriendsCount and tonumber(data2.mutualFriendsCount) or 0
	if contextType == RecommendationContextType.MutualFriends.rawValue() and mutualFriendsCount == 0 then
		contextType = RecommendationContextType.None.rawValue()
	end

	local thumbnailEntities
	if contextType == ContextualInfoTypes.Contacts then
		thumbnailEntities = {
			avatarImageUrl = data.AvatarThumbnailUrl,
			headshotImageUrl = data.HeadshotThumbnailUrl,
		}
	end

	return {
		id = if contextType == ContextualInfoTypes.Contacts then data.ContactId else tostring(data.userId),
		contextType = contextType,
		mutualFriendsList = data.mutualFriendDisplayName,
		rank = if data2.rank then tonumber(data2.rank) else p,
		mutualFriendsCount = mutualFriendsCount,
		hasIncomingFriendRequest = data2.hasPendingFriendRequest == Constants.BE_TRUE_VALUE,
		thumbnailEntities = thumbnailEntities,
		contactId = data.ContactId,
		displayName = data.ContactName,
	}
end

local function fn3(data, p: number, data2)
	local localPlayer = Players.LocalPlayer
	assert(localPlayer, "LocalPlayer must be non-nil")
	local userId = tostring(localPlayer.UserId)

	return RoduxFriends.Actions.RecommendationCreated({
		baseUserId = userId,
		recommendedUser = fn2(data, p, data2),
	})
end

local function fn4(_, options)
	local recommendationIds = llama.Dictionary.keys(options or {})

	return RoduxFriends.Actions.RecommendationSourceCreated({
		source = RecommendationSourceEnum.HomepagePYMKCarousel,
		recommendationIds = recommendationIds,
	})
end

return function(p)
	return {
		AddContentMetadata = function(path)
			return { path }
		end,
		AddOmniRecommendations = function(p2)
			return transformOmniRecommendationsToActions(
				p2.recommendations or {},
				p,
				fn3,
				fn4
			)
		end,
	}
end