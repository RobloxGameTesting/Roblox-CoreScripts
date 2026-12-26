local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local UniverseCreateStoreTypes = require(script.Parent.UniverseCreateStoreTypes)

local function tryJsonDecode(responseBody) -- 1 equivalent call inferred from this helper
	if responseBody == nil or responseBody == "" then
		return nil
	end
	local v = if typeof(responseBody) == "buffer" then buffer.tostring(responseBody) else responseBody
	local success, result = pcall(HttpService.JSONDecode, HttpService, v)
	return if success then result else nil
end

local function decode(p)
	local result = tryJsonDecode(p.responseBody) -- inferred equivalent call
	if typeof(result) == "table" and typeof(result.code) == "string" and typeof(result.message) == "string" then
		return nil, ("%s: %s"):format(result.code, result.message), p.statusCode
	end
	if p.statusCode < 200 or p.statusCode >= 300 then
		local v
		if typeof(p.responseBody) == "buffer" then
			v = buffer.tostring(p.responseBody)
		else
			v = p.responseBody or ""
		end
		return nil, ("http %d: %s"):format(p.statusCode, v), p.statusCode
	end
	return result, nil, nil
end

local function fetchUniverseCreate(body, options)
	local options2 = options or {}

	local network = options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
	local baseUrl = options2.baseUrl or UrlBase.APIS

	local request = HttpClient.createRequest({
		networkImpl = network,
		method = "POST",
		url = baseUrl .. "/universes/v1/universes/create",
		body = body,
		analyticsKey = "universes-create.create",
		decode = decode,
	})
	return HttpClient.asPromise(request)
end

return fetchUniverseCreate