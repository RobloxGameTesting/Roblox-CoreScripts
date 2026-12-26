local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local dependencies = require(PYMKCarousel.dependencies)

local OmniTypes = require(PYMKCarousel.Common.OmniTypes)
local transformOmniRecommendationsToActions = require(script.Parent.transformOmniRecommendationsToActions)
local RECOMMENDATION_SESSION_ID_KEY = require(PYMKCarousel.Common.Constants).RECOMMENDATION_SESSION_ID_KEY
local convertActions = dependencies.convertActions
local RoduxAnalytics = dependencies.RoduxAnalytics

local result = RoduxAnalytics.installReducer()

local function fn(p, _)
	local recommendationRequestId
	if
		p
		and p.recommendations
		and #p.recommendations > 0
		and p.recommendations[1]
		and p.recommendations[1].contentMetadata
	then
		local contentMetadata = p.recommendations[1].contentMetadata
		recommendationRequestId = if contentMetadata then contentMetadata.recommendationRequestId else nil
	end

	return RoduxAnalytics.Actions.SessionIdUpdated({
		sessionKey = RECOMMENDATION_SESSION_ID_KEY,
		sessionId = recommendationRequestId,
	})
end

local function fn2(p) -- 1 equivalent call inferred from this helper
	return {
		AddOmniRecommendations = function(p2)
			return transformOmniRecommendationsToActions(p2.recommendations or {}, p, nil, fn)
		end,
	}
end

return function(p)
	return convertActions(result, fn2(p), {}) -- inferred equivalent call
end