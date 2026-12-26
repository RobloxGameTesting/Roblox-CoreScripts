local HttpService = game:GetService("HttpService")

local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local HttpClient = require(parent.HttpClient)
local Promise = require(parent.Promise)

local GiftErrorModel = require(Gifting.Models.GiftErrorModel)
local Types = require(Gifting.Types)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local keys = { 400, 403, 404, 503 }

local function decodeErrorBody(p)
	local responseBody = p.responseBody
	local v = if typeof(responseBody) == "buffer" then buffer.tostring(responseBody) else responseBody
	if v == nil or v == "" then
		return {}
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, v)
	return if success and type(result) == "table" then result else {}
end

local function fetchGifting(data)
	local formatted

	local function captureGiftError(p)
		formatted = GiftErrorModel.format(decodeErrorBody(p), p.statusCode)
	end

	local statusCodeActions = {}
	for _, key in keys do
		statusCodeActions[key] = { captureGiftError }
	end

	local function decode(text)
		local decoded, v = data.decode(text)
		if decoded == nil then
			error(v or "malformed response", 0)
		end
		return decoded
	end

	local fetched = fetch({
		network = data.network,
		retry = false,

		method = data.method,
		url = data.url,
		body = data.body,
		analyticsKey = data.analyticsKey,
		decode = decode,
		statusCodeActions = statusCodeActions,
	})

	return asPromise(fetched):catch(function(err)
		return Promise.reject(formatted or GiftErrorModel.format({}, err.responseCode, err.errorMessage))
	end)
end

return fetchGifting