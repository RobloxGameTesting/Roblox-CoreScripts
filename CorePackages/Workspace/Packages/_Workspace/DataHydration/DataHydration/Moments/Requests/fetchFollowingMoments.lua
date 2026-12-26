local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local SharedFlags = require(parent.SharedFlags)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local convertApiMomentsToMomentItems = require(DataHydration.Moments.Util.convertApiMomentsToMomentItems)
local extractCommentsByFeedItemId = require(DataHydration.Moments.Util.extractCommentsByFeedItemId)
local extractReactionsByMomentId = require(DataHydration.Moments.Util.extractReactionsByMomentId)
local extractShareInfoByMomentId = require(DataHydration.Moments.Util.extractShareInfoByMomentId)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)

local FFlagMomentsComments = SharedFlags.FFlagMomentsComments

local function fetchFollowingMoments(paginationContext: string?, network)
	local v, headers = constructApiUrl("content-captures-api/v2/moments/get-following-moments")
	local queryString = Http.Url:makeQueryString({ paginationContext = paginationContext })
	local url = if queryString ~= "" then `{v}?{queryString}` else v

	return HttpClient.fetch({
		method = "GET",
		url = url,
		headers = headers,
		analyticsKey = "moments.get-following-moments",
		network = network,
		decode = function(p)
			local paginationContext = p.paginationContext
			return {
				moments = convertApiMomentsToMomentItems(p.items),

				nextCursor = if paginationContext ~= nil and paginationContext ~= "" then paginationContext else nil,
				reactionsByMomentId = extractReactionsByMomentId(p.items),
				shareInfoByMomentId = extractShareInfoByMomentId(p.items),
				commentsByFeedItemId = if FFlagMomentsComments then extractCommentsByFeedItemId(p.items) else nil,
			}
		end,
	})
end

return fetchFollowingMoments