local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local AvatarMomentContainer = require(script.AvatarMomentContainer)
local DeferredAvatarMomentContainer = require(script.DeferredAvatarMomentContainer)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local makeRecommendationAttribution = require(Moments.Analytics.makeRecommendationAttribution)
local FFlagMomentsDeferAvatarPostsHydration = require(parent.SharedFlags).FFlagMomentsDeferAvatarPostsHydration

local v = {
	kind = "avatarMoment",

	getKey = function(p)
		local recommendationMetadata = p.moment.recommendationMetadata
		local feedItemId = recommendationMetadata.feedItemId
		return if feedItemId ~= nil and feedItemId ~= "" then feedItemId else p.moment.momentId
	end,

	getAttribution = function(p)
		local moment = p.moment
		return makeRecommendationAttribution(moment.recommendationMetadata, moment, "Avatar")
	end,

	render = function(item, index: number)
		if FFlagMomentsDeferAvatarPostsHydration and item.deferred ~= nil then
			return React.createElement(DeferredAvatarMomentContainer, {
				index = index,
				item = item,
			})
		end
		return React.createElement(AvatarMomentContainer, {
			index = index,
			item = item,
		})
	end,
}

return { v }