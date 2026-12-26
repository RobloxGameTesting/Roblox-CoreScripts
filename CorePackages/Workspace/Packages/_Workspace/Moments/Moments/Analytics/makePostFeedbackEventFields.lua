local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)

local function makePostFeedbackEventFields(data)
	local publishedMoment = data.publishedMoment
	local feedItemId = if publishedMoment ~= nil then publishedMoment.recommendationMetadata.feedItemId else nil
	return {
		creationSessionId = data.creationSessionId,
		localId = data.localId,

		captureType = if data.captureType ~= nil then data.captureType.Name else nil,
		momentId = if publishedMoment ~= nil then publishedMoment.momentId else nil,

		feedItemId = if feedItemId ~= nil and feedItemId ~= "" then feedItemId else nil,
	}
end

return makePostFeedbackEventFields