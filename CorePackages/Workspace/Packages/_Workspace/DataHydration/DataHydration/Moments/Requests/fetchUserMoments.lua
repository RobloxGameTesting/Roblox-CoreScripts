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
local FFlagMomentsResolvePublishedPostFeedItem = SharedFlags.FFlagMomentsResolvePublishedPostFeedItem

local function collectExcludedMomentIds(options)
	local clone = table.clone(options.moderatedMomentIds or {})
	local failedMomentIds = options.failedMomentIds or {}
	for _, failedMomentId in failedMomentIds do
		table.insert(clone, failedMomentId)
	end
	return clone
end

local function fetchUserMoments(targetUserId: number, paginationContext: string?, network)
	local v, headers = constructApiUrl("content-captures-api/v2/moments/get-users-moments")
	local queryString = Http.Url:makeQueryString({
		targetUserId = targetUserId,
		count = 18,
		paginationContext = paginationContext,
	})
	local url = `{v}?{queryString}`

	return HttpClient.fetch({
		method = "GET",
		url = url,
		headers = headers,
		analyticsKey = "moments.get-users-moments",
		network = network,
		decode = function(options)
			local items = options.items
			local flag = items ~= nil and #items >= 18
			return {
				moments = convertApiMomentsToMomentItems(items),
				nextCursor = if flag then options.paginationContext or paginationContext else nil,
				reactionsByMomentId = extractReactionsByMomentId(items),
				shareInfoByMomentId = extractShareInfoByMomentId(items),
				commentsByFeedItemId = if FFlagMomentsComments then extractCommentsByFeedItemId(items) else nil,
				excludedMomentIds =
					if FFlagMomentsResolvePublishedPostFeedItem then collectExcludedMomentIds(options) else nil,
			}
		end,
	})
end

return fetchUserMoments