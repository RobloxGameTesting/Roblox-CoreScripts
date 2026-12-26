local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)
local convertApiCommentToComment = require(DataHydration.Moments.Util.convertApiCommentToComment)

local function commentPath(a: string, b: string): string -- 1 equivalent call inferred from this helper
	return `moment-comments-api/v1/moments/{a}/comments/{b}`
end

local function fetchMomentComment(p: string, p2: string, network)
	local url, headers = constructApiUrl(commentPath(p, p2)) -- inferred equivalent call

	return HttpClient.fetch({
		method = "GET",
		url = url,
		headers = headers,
		analyticsKey = "moments.get-comment",
		network = network,
		decode = function(text)
			return convertApiCommentToComment(text)
		end,
	})
end

return fetchMomentComment