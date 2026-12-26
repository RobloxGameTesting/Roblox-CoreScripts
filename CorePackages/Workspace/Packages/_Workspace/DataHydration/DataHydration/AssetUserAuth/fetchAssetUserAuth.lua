local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local HttpClient = require(parent.HttpClient)
local UrlBase = require(parent.UrlBuilder).UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)
local AssetUserAuthStoreTypes = require(script.Parent.AssetUserAuthStoreTypes)

local fetch = HttpClient.fetch
local asPromise = HttpClient.asPromise

local function resolveBase(options) -- 7 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network, options2.baseUrl or UrlBase.APIS
end

local function resolveMutatingNetwork(options) -- 4 equivalent calls inferred from this helper
	local options2 = options or {}
	return options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
end

local function buildMultipartBody(json: string, p: string?, value: string?) -- 3 equivalent calls inferred from this helper
	local text = ""
	text ..= "--" .. "-------PublishServiceCreateAsset" .. "\r\n"
	text ..= 'Content-Disposition: form-data; name="request"' .. "\r\n"
	text ..= "Content-Type: application/json" .. "\r\n"
	text ..= "\r\n"
	text ..= json .. "\r\n"
	if p then
		text ..= "--" .. "-------PublishServiceCreateAsset" .. "\r\n"
		text ..= 'Content-Disposition: form-data; name="fileContent"; filename="contentToUpload"' .. "\r\n"
		text ..= "Content-Type: " .. (value or "application/octet-stream") .. "\r\n"
		text ..= "\r\n"
		text ..= p .. "\r\n"
	end
	return text .. "--" .. "-------PublishServiceCreateAsset" .. "--" .. "\r\n"
end

local createRequest = HttpClient.createRequest
local encodeRaw = HttpClient.encodeRaw
local decodeJson = HttpClient.decodeJson

local function multipartRequest(networkImpl, method: string, url: string, body: string, analyticsKey: string)
	local request = createRequest({
		networkImpl = networkImpl,
		method = method,
		url = url,
		body = body,
		headers = {},
		encode = encodeRaw("multipart/form-data; boundary=-------PublishServiceCreateAsset"),
		decode = decodeJson(function(p)
			return p
		end),
		analyticsKey = analyticsKey,
	})
	return asPromise(request)
end

local FetchAssetUserAuth = {}

function FetchAssetUserAuth.patchAssetIcon(p: string, body, options)
	local _, v = resolveBase(options) -- inferred equivalent call
	local url = ("%s/assets/user-auth/v1/assets/%s?updateMask=icon"):format(v, p)
	local fetched = fetch({
		network = resolveMutatingNetwork(options), -- inferred equivalent call
		method = "PATCH",
		url = url,
		body = body,
		analyticsKey = "asset-user-auth.patch-icon",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchAssetUserAuth.updateIcon(assetId: string, p: string, options)
	local _, v = resolveBase(options) -- inferred equivalent call
	local text = ("%s/assets/user-auth/v1/assets/%s?updateMask=icon"):format(v, assetId)
	local json = HttpService:JSONEncode({
		assetId = tonumber(assetId),
		icon = `assets/{p}`,
	})
	local multipartBody = buildMultipartBody(json) -- inferred equivalent call

	return multipartRequest(
		resolveMutatingNetwork(options), -- inferred equivalent call
		"PATCH",
		text,
		multipartBody,
		"asset-user-auth.update-icon"
	)
end

function FetchAssetUserAuth.getAsset(p: string, p2: string?, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local url = ("%s/assets/user-auth/v1/assets/%s"):format(v, p)
	if p2 then
		url = ("%s?readMask=%s"):format(url, HttpService:UrlEncode(p2))
	end
	local fetched = fetch({
		network = base,
		retry = if options then options.retry else nil,
		method = "GET",
		url = url,
		analyticsKey = "asset-user-auth.get-asset",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

function FetchAssetUserAuth.getPreviews(p: string, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local url = ("%s/assets/user-auth/v1/assets/%s?readMask=previews"):format(v, p)
	local fetched = fetch({
		network = base,
		method = "GET",
		url = url,
		analyticsKey = "asset-user-auth.get-previews",
		decode = function(p)
			return p.previews or {}
		end,
	})
	return asPromise(fetched)
end

function FetchAssetUserAuth.updatePreviews(assetId: string, previews, options)
	local _, v = resolveBase(options) -- inferred equivalent call
	local text = ("%s/assets/user-auth/v1/assets/%s?updateMask=previews"):format(v, assetId)
	local json = HttpService:JSONEncode({
		assetId = tonumber(assetId),
		previews = previews,
	})
	local multipartBody = buildMultipartBody(json) -- inferred equivalent call

	return multipartRequest(
		resolveMutatingNetwork(options), -- inferred equivalent call
		"PATCH",
		text,
		multipartBody,
		"asset-user-auth.update-previews"
	)
end

function FetchAssetUserAuth.createImageAsset(p: string, value: string, options, options2)
	local _, v = resolveBase(options2) -- inferred equivalent call
	local text = ("%s/assets/user-auth/v1/assets"):format(v)
	local creator = if options.groupId then { groupId = options.groupId } else { userId = options.userId or "" }
	local json = HttpService:JSONEncode({
		assetType = "Image",
		displayName = options.displayName or "Game Thumbnail",
		description = options.description or "Game thumbnail from capture",
		creationContext = { creator = creator },
	})

	local multipartBody = buildMultipartBody(json, p, value) -- inferred equivalent call

	return multipartRequest(
		resolveMutatingNetwork(options2), -- inferred equivalent call
		"POST",
		text,
		multipartBody,
		"asset-user-auth.create-image-asset"
	)
end

function FetchAssetUserAuth.fetchOperation(p: string, options)
	local base, v = resolveBase(options) -- inferred equivalent call
	local url = ("%s/assets/user-auth/v1/operations/%s"):format(v, p)
	local fetched = fetch({
		network = base,
		method = "GET",
		url = url,
		analyticsKey = "asset-user-auth.get-operation",
		decode = function(text)
			return text
		end,
	})
	return asPromise(fetched)
end

return FetchAssetUserAuth