local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local convertApiMomentComments = require(DataHydration.Moments.Util.convertApiMomentComments)

local function extractCommentsByFeedItemId(items)
	local apiMomentCommentsByFeedItemId = {}

	if items == nil then
		return apiMomentCommentsByFeedItemId
	end

	for _, item in items do
		local feedItemId = item.feedItemId
		if type(feedItemId) ~= "string" or feedItemId == "" then
			continue
		end

		local apiMomentComments = convertApiMomentComments(item.comments)
		if apiMomentComments ~= nil then
			apiMomentCommentsByFeedItemId[feedItemId] = apiMomentComments
		end
	end

	return apiMomentCommentsByFeedItemId
end

return extractCommentsByFeedItemId