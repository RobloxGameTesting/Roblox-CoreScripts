local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsTypes = require(parent.MomentsTypes)

local function getPostFeedItemId(p)
	if p == nil then
		return nil
	end

	local recommendationMetadata = p.recommendationMetadata
	local feedItemId = if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil
	if feedItemId == nil or feedItemId == "" then
		return nil
	end

	return if p.momentId == feedItemId then feedItemId else nil
end

return getPostFeedItemId