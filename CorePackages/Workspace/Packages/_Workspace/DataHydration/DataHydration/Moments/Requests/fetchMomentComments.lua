local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)
local convertApiCommentToComment = require(DataHydration.Moments.Util.convertApiCommentToComment)
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableMomentsCommentReporting = SharedFlags.FFlagEnableMomentsCommentReporting
local FFlagMomentsCommentsListCountRefresh = SharedFlags.FFlagMomentsCommentsListCountRefresh

local function commentsPath(feedItemId: string): string -- 1 equivalent call inferred from this helper
	return `moment-comments-api/v1/moments/{feedItemId}/comments`
end

local function decodeCommentsPage(data)
	local comments = {}
	if type(data) == "table" and type(data.comments) == "table" then
		for _, comment in data.comments do
			local apiCommentToComment = convertApiCommentToComment(comment)
			if apiCommentToComment ~= nil then
				table.insert(comments, apiCommentToComment)
			end
		end
	end

	local isBoolean = FFlagMomentsCommentsListCountRefresh
		and type(data) == "table"
		and type(data.commentCount) == "number"
		and data.commentCount >= 0
		and type(data.commentCountIsCapped) == "boolean"

	return {
		comments = comments,
		channelId = if FFlagEnableMomentsCommentReporting and type(data) == "table" and type(data.channelId) == "string" and data.channelId ~= ""
			then data.channelId
			else nil,

		nextCursor = if type(data) == "table" and type(data.nextCursor) == "string" then data.nextCursor else nil,
		hasMore = type(data) == "table" and data.hasMore == true,
		commentCount = if isBoolean then data.commentCount else nil,
		commentCountIsCapped = if isBoolean then data.commentCountIsCapped else nil,
	}
end

local function fetchMomentComments(data, network)
	local v, headers = constructApiUrl(commentsPath(data.feedItemId)) -- inferred equivalent call
	local queryString = Http.Url:makeQueryString({
		cursor = data.cursor,
		limit = data.limit,
		sort = data.sort,
	})
	local url = if queryString ~= "" then `{v}?{queryString}` else v

	return HttpClient.fetch({
		method = "GET",
		url = url,
		headers = headers,
		analyticsKey = "moments.get-comments",
		network = network,
		decode = decodeCommentsPage,
	})
end

return fetchMomentComments