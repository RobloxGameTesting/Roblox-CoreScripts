local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local HttpService = game:GetService("HttpService")

local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase
local Promise = require(parent.Promise)

local urlBuilder = UrlBuilder.new({
	base = UrlBase.APIS,
	path = "child-requests-api/v1/odp-requests/start-odp-session",
})

local challengeAwareRequest
local function getChallengeAwareRequest()
	if challengeAwareRequest == nil then
		local HttpRequest = require(parent.HttpRequest)
		local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
		challengeAwareRequest = challengeRequestWrapper(HttpRequest.config({
			requestFunction = function(p, p2, p3)
				return HttpRequest.requestFunctions.RequestInternal(p, p2, p3)
			end,
		}))
	end
	return challengeAwareRequest
end

local function serializeRequest(data) -- 1 equivalent call inferred from this helper
	return {
		requestType = data.requestType,
		requestDetails = data.requestDetails,
		isOdpInitiatedRequest = data.isOdpInitiatedRequest == true,
		odpProfileId = data.odpProfileId,
	}
end

local function postForSession(p: string, data)
	return getChallengeAwareRequest()(p, "POST", {
		postBody = HttpService:JSONEncode(serializeRequest(data)), -- inferred equivalent call
		headers = { ["Content-Type"] = "application/json" },
	}):andThen(function(p)
		local responseBody = p.responseBody
		if not responseBody or responseBody.odpSessionId == nil then
			return Promise.reject("Failed to decode ODP session response")
		end
		return { odpSessionId = responseBody.odpSessionId }
	end)
end

local function startOdpSession(data)
	return postForSession(urlBuilder(), data)
end

return { startOdpSession = startOdpSession }