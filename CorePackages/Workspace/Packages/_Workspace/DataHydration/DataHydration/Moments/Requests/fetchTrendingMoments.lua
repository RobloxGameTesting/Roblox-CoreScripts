local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local SharedFlags = require(parent.SharedFlags)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local FFlagArgusUseMockFeedItems = require(DataHydration.Moments.FFlagArgusUseMockFeedItems)
local MockTrendingMoments = require(DataHydration.Moments.MockTrendingMoments)
local convertApiMomentsToMomentItems = require(DataHydration.Moments.Util.convertApiMomentsToMomentItems)
local extractCommentsByFeedItemId = require(DataHydration.Moments.Util.extractCommentsByFeedItemId)
local extractReactionsByMomentId = require(DataHydration.Moments.Util.extractReactionsByMomentId)
local extractShareInfoByMomentId = require(DataHydration.Moments.Util.extractShareInfoByMomentId)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)

local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local mockNetwork = HttpClient.createMockNetwork({
	fallback = function()
		return { statusCode = 200, responseBody = HttpService:JSONEncode({}) }
	end,
})

local function fetchTrendingMoments(momentsSessionId: string, paginationContext: string?, p, value)
	local v, headers = constructApiUrl("content-captures-api/v2/moments/get-moment-recommendations")
	local queryString = Http.Url:makeQueryString({
		momentsSessionId = momentsSessionId,
		paginationContext = paginationContext,
		signals = if value then HttpService:JSONEncode(value) else nil,
	})
	local url = `{v}?{queryString}`
	local fFlagArgusUseMockFeedItems = FFlagArgusUseMockFeedItems()

	return HttpClient.fetch({
		method = "GET",
		url = url,
		headers = headers,
		analyticsKey = "moments.get-moment-recommendations",
		network = if fFlagArgusUseMockFeedItems then mockNetwork else p,
		decode = function(p)
			local v

			if fFlagArgusUseMockFeedItems then
				v = {
					moments = MockTrendingMoments,
					nextCursor = nil,
					reactionsByMomentId = {},
					shareInfoByMomentId = {},
					commentsByFeedItemId = if FFlagMomentsComments then {} else nil,
				}
			else
				v = {
					moments = convertApiMomentsToMomentItems(p.items),
					nextCursor = p.paginationContext or paginationContext,
					reactionsByMomentId = extractReactionsByMomentId(p.items),
					shareInfoByMomentId = extractShareInfoByMomentId(p.items),
					commentsByFeedItemId = if FFlagMomentsComments then extractCommentsByFeedItemId(p.items) else nil,
				}
			end

			return v
		end,
	})
end

return fetchTrendingMoments