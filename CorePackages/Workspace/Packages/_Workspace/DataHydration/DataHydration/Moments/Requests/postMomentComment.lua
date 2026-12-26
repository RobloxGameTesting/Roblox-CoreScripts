local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)
local convertApiCommentToComment = require(DataHydration.Moments.Util.convertApiCommentToComment)

local function commentsPath(path: string): string -- 1 equivalent call inferred from this helper
	return `moment-comments-api/v1/moments/{path}/comments`
end

local function postMomentComment(p: string, body, network, statusCodeActions)
	local url, headers = constructApiUrl(commentsPath(p)) -- inferred equivalent call

	return HttpClient.fetch({
		method = "POST",
		url = url,
		headers = headers,
		body = body,
		analyticsKey = "moments.post-comment",
		network = network,
		statusCodeActions = statusCodeActions,
		decode = function(text)
			local apiCommentToComment = convertApiCommentToComment(text)
			assert(apiCommentToComment ~= nil, "postMomentComment: response was not a Comment")
			return apiCommentToComment
		end,
	})
end

return postMomentComment