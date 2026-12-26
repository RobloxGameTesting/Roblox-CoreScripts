local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local HttpService = game:GetService("HttpService")

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local SharedFlags = require(parent.SharedFlags)
local extractCommentsByFeedItemId = require(DataHydration.Moments.Util.extractCommentsByFeedItemId)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)
local convertApiMomentsToMomentItems = require(DataHydration.Moments.Util.convertApiMomentsToMomentItems)
local extractReactionsByMomentId = require(DataHydration.Moments.Util.extractReactionsByMomentId)
local extractShareInfoByMomentId = require(DataHydration.Moments.Util.extractShareInfoByMomentId)

local function fetchSearchMoments(p: string, p2: string?, network)
	local v, headers = constructApiUrl("content-captures-api/v2/moments/search-moments")

	local queryString = Http.Url:makeQueryString({
		q = HttpService:UrlEncode(p),
		paginationContext = if p2 then HttpService:UrlEncode(p2) else nil,
	})
	return HttpClient.fetch({
		method = "GET",
		url = `{v}?{queryString}`,
		headers = headers,
		analyticsKey = "moments.search-moments",
		network = network,
		decode = function(p)
			return {
				moments = convertApiMomentsToMomentItems(p.items),
				nextCursor = if p.paginationContext ~= "" then p.paginationContext else nil,
				reactionsByMomentId = extractReactionsByMomentId(p.items),
				shareInfoByMomentId = extractShareInfoByMomentId(p.items),
				commentsByFeedItemId =
					if SharedFlags.FFlagMomentsComments then extractCommentsByFeedItemId(p.items) else nil,
			}
		end,
	})
end

return fetchSearchMoments