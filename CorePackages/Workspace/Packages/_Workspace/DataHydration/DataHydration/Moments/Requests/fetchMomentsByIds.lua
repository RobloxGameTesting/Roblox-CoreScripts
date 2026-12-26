local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local MomentsTypes = require(parent.MomentsTypes)
local SharedFlags = require(parent.SharedFlags)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local convertApiMomentsToMomentItems = require(DataHydration.Moments.Util.convertApiMomentsToMomentItems)
local extractCommentsByFeedItemId = require(DataHydration.Moments.Util.extractCommentsByFeedItemId)
local extractReactionsByMomentId = require(DataHydration.Moments.Util.extractReactionsByMomentId)
local extractShareInfoByMomentId = require(DataHydration.Moments.Util.extractShareInfoByMomentId)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)

local defineFastFlag = game:DefineFastFlag("MomentsFixBatchedGetMomentsQueryParams", false)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local MomentGetIdType = MomentsTypes.Enums.MomentGetIdType
local ShareLinkTargetIdType = MomentsTypes.Enums.ShareLinkTargetIdType

local function fetchMomentsByIds(ids, network, p: string?)
	local v, headers = constructApiUrl("content-captures-api/v2/moments/get-moments")
	local v2 = { Ids = table.concat(ids, ",") }
	if defineFastFlag then
		v2.Ids = ids
	end

	if p == ShareLinkTargetIdType.FeedItemId then
		v2.type = MomentGetIdType.FeedItemId
	else
		v2.type = MomentGetIdType.MomentId
	end
	local queryString = Http.Url:makeQueryString(v2)
	local url = `{v}?{queryString}`

	return HttpClient.fetch({
		method = "GET",
		url = url,
		headers = headers,
		analyticsKey = "moments.get-moments",
		network = network,
		decode = function(p)
			return {
				moments = convertApiMomentsToMomentItems(p.items),
				reactionsByMomentId = extractReactionsByMomentId(p.items),
				shareInfoByMomentId = extractShareInfoByMomentId(p.items),
				commentsByFeedItemId = if FFlagMomentsComments then extractCommentsByFeedItemId(p.items) else nil,
			}
		end,
	})
end

return fetchMomentsByIds