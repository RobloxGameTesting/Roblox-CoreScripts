local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)

local function makeJoinImpressionFields(p, p2: string)
	local recommendationMetadata = p.recommendationMetadata
	local feedItemId = if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil
	if feedItemId == nil or feedItemId == "" then
		local text = feedItemId == nil and "nil" or "empty"
		MomentsCommon.Analytics.reportMomentSkip("join_impression", text, { entry = p2 })
		return nil
	end

	local state = {
		feedItemId = feedItemId,
		feedSessionId = recommendationMetadata.tracingId or "",
		source = p2,
		surface = "feed_cta",
	}

	local universeId = p.metadata.universeId
	if universeId ~= nil and universeId > 0 then
		state.destinationUniverseId = tostring(universeId)
	end

	return state
end

return makeJoinImpressionFields