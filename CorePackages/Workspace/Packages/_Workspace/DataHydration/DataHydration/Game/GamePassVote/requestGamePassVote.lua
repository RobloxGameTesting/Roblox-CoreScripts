local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local Promise = require(parent.Promise)
local HttpService = game:GetService("HttpService")
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local Url = Http.Url

local urlBuilder = UrlBuilder.new({
	base = Url.APIS_URL,
	path = "voting-api/vote/game-pass/{gamePassId}",
})

local config = HttpRequest.config({
	requestFunction = function(p: string, p2: string, p3)
		return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
	end,
	maxRetryCount = 0,
})

local function requestGamePassVote(gamePassId: string, flag: boolean?)
	local result = urlBuilder({ gamePassId = gamePassId })
	if flag ~= nil then
		result = `{result}?vote={tostring(flag)}`
	end

	return config(result, "POST", { postBody = HttpService:JSONEncode({}) }):andThen(function(p)
		local responseBody = p and p.responseBody
		if type(responseBody) == "table" and responseBody.success == false then
			return Promise.reject({ refused = true, reasonForNotVoteable = responseBody.modalType })
		end
		local model = if type(responseBody) == "table" and responseBody.success == true then responseBody.model else nil
		local upVotes = if type(model) == "table" then tonumber(model.upVotes) else nil
		local downVotes = if type(model) == "table" then tonumber(model.downVotes) else nil
		if upVotes == nil or downVotes == nil then
			return Promise.reject({})
		end
		return { upVotes = upVotes, downVotes = downVotes }
	end)
end

return requestGamePassVote