local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local FFlagMomentsDeleteCommentDisableRetry = require(DataHydration.Moments.FFlagMomentsDeleteCommentDisableRetry)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local constructApiUrl = require(DataHydration.Moments.Util.constructApiUrl)

local function commentPath(a: string, b: string): string -- 1 equivalent call inferred from this helper
	return `moment-comments-api/v1/moments/{a}/comments/{b}`
end

local function deleteMomentComment(p: string, p2: string, network)
	local url, headers = constructApiUrl(commentPath(p, p2)) -- inferred equivalent call

	return HttpClient.fetch({
		method = "DELETE",
		url = url,
		headers = headers,
		analyticsKey = "moments.delete-comment",
		network = network,
		retry = if FFlagMomentsDeleteCommentDisableRetry then false else nil,
		decode = function(_)
			return nil
		end,
	})
end

return deleteMomentComment