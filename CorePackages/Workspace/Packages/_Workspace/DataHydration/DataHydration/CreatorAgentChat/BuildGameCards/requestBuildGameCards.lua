local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local decodeBuildGameCardsResponse = require(script.Parent.decodeBuildGameCardsResponse)
local getDefaultAuthHeaders = require(script.Parent.Parent.Acp.getDefaultAuthHeaders)
local resolveCasApiUrl = require(script.Parent.Parent.Env.resolveCasApiUrl)

local function buildRequestUrl(data)
	local url = data.url or resolveCasApiUrl("/creator-agents-service/v1/build/game-cards")
	local v = {}
	if data.limit ~= nil then
		v.limit = tostring(data.limit)
	end
	if data.seed ~= nil and data.seed ~= "" then
		v.seed = data.seed
	end
	if data.cursor ~= nil and data.cursor ~= "" then
		v.cursor = data.cursor
	end
	if next(v) == nil then
		return url
	end
	return UrlBuilder.addQueryString(url, v)
end

local function requestBuildGameCards(options)
	local options2 = options or {}
	local getAuthHeaders = options2.getAuthHeaders or getDefaultAuthHeaders

	local v = {
		method = "GET",
		url = buildRequestUrl(options2),
		headers = getAuthHeaders(),
		network = options2.network,
		analyticsKey = "cas.build-game-cards",
		decode = decodeBuildGameCardsResponse,
	}
	return HttpClient.fetch(v)
end

return requestBuildGameCards