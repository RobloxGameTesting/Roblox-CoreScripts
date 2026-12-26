local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)

local getDefaultAuthHeaders = require(script.Parent.Parent.Acp.getDefaultAuthHeaders)
local resolveCasApiUrl = require(script.Parent.Parent.Env.resolveCasApiUrl)
local withCsrfRetry = require(DataHydration.withCsrfRetry)

local stateSet = { ready = true, applying = true, applied = true }

local function toEgsLocaleCode(localeCode: string) -- 1 equivalent call inferred from this helper
	local egsLocaleCode = string.gsub(string.lower(localeCode == "" and "en-us" or localeCode), "-", "_")
	return egsLocaleCode
end

local function decodeContentRating(data)
	if typeof(data) ~= "table" then
		error("content rating response is not an object")
	end

	local state = data.state
	if state ~= "none" and state ~= "rating" and (typeof(state) ~= "string" or not stateSet[state]) then
		error(`content rating response has an unknown state: {tostring(state)}`)
	end
	local viewed = data.viewed == true
	if stateSet[state] ~= true then
		return { state = state, viewed = viewed }
	end
	local runId = data.runId
	local rating = data.rating
	local displayName = if typeof(rating) == "table" then rating.displayName else nil
	if typeof(runId) ~= "string" or runId == "" or typeof(displayName) ~= "string" then
		error(`content rating response in state {state} is missing runId or rating`)
	end
	return {
		state = state,
		runId = runId,
		displayName = displayName,
		viewed = viewed,
	}
end

local function decodeApplyResult(_)
	return { state = "applying" }
end
local function post(data, p: string, body, analyticsKey: string, decode)
	local getAuthHeaders = data.getAuthHeaders or getDefaultAuthHeaders
	return HttpClient.fetch({
		method = "POST",
		url = data.url or resolveCasApiUrl(p),
		headers = getAuthHeaders(),
		body = body,
		network = data.network or withCsrfRetry(HttpClient.createRequestInternalNetwork()),
		analyticsKey = analyticsKey,
		decode = decode,
	})
end

local function requestGet(data)
	return post(data, "/creator-agents-service/v1/build/content-rating/get", {
		universeId = data.universeId,
		localeCode = toEgsLocaleCode(data.localeCode), -- inferred equivalent call
		markViewed = data.markViewed,
	}, "cas.content-rating.get", decodeContentRating)
end

local function requestApply(data)
	return post(data, "/creator-agents-service/v1/build/content-rating/apply", {
		universeId = data.universeId,
		runId = data.runId,
	}, "cas.content-rating.apply", decodeApplyResult)
end

return {
	requestGet = requestGet,
	requestApply = requestApply,
}