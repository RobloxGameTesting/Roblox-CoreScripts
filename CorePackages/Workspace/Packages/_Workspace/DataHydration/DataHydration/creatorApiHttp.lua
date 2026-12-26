local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpService = game:GetService("HttpService")

local HttpClient = require(parent.HttpClient)
local UrlBuilder = require(parent.UrlBuilder)
local UrlBase = UrlBuilder.UrlBase

local withCsrfRetry = require(DataHydration.withCsrfRetry)

local CreatorApiHttp = {}

function CreatorApiHttp.baseUrl(options)
	local options2 = options or {}
	return options2.baseUrl or UrlBase.APIS
end

function CreatorApiHttp.withoutRestrictedAcceptHeader(p)
	return {
		request = function(p2, callback)
			local headers
			if p2.headers ~= nil then
				local headers2 = {}
				for text, header in p2.headers do
					if string.lower(text) ~= "accept" then
						headers2[text] = header
					end
				end
				headers = headers2
			end
			local clone = table.clone(p2)
			clone.headers = headers
			return p.request(clone, callback)
		end,
	}
end

function CreatorApiHttp.readNetwork(options)
	local options2 = options or {}
	local readNetwork = options2.readNetwork or options2.network
	if readNetwork ~= nil then
		return CreatorApiHttp.withoutRestrictedAcceptHeader(readNetwork)
	end
	local requestInternalNetwork = HttpClient.createRequestInternalNetwork()
	return CreatorApiHttp.withoutRestrictedAcceptHeader(
		if options2.retryReads == false then requestInternalNetwork else HttpClient.withRetry(requestInternalNetwork)
	)
end

function CreatorApiHttp.mutatingNetwork(options)
	local options2 = options or {}
	return CreatorApiHttp.withoutRestrictedAcceptHeader(
		options2.mutatingNetwork or options2.network or withCsrfRetry(HttpClient.createRequestInternalNetwork())
	)
end

function CreatorApiHttp.imagePart(data)
	return {
		name = "imageFile",
		value = data.content,
		fileName = data.fileName,
		contentType = data.contentType,
	}
end

function CreatorApiHttp.buildMultipartBody(items): string
	local list = {}
	for _, item in items do
		local text
		if item.fileName ~= nil then
			text = ('Content-Disposition: form-data; name="%s"; filename="%s"'):format(item.name, item.fileName)
		else
			text = ('Content-Disposition: form-data; name="%s"'):format(item.name)
		end
		local text2 = if item.contentType ~= nil then "Content-Type: " .. item.contentType .. "\r\n" else ""
		table.insert(
			list,
			"--"
				.. "-------CreatorMonetizationFormBoundary"
				.. "\r\n" .. text .. "\r\n" .. text2 .. "\r\n" .. item.value .. "\r\n"
		)
	end

	table.insert(list, "---------CreatorMonetizationFormBoundary--\r\n")
	return table.concat(list)
end

local function tryJsonDecode(responseBody) -- 2 equivalent calls inferred from this helper
	if responseBody == nil or responseBody == "" then
		return nil
	end
	local v = if typeof(responseBody) == "buffer" then buffer.tostring(responseBody) else responseBody
	local success, result = pcall(HttpService.JSONDecode, HttpService, v)
	return if success then result else nil
end

local function isOk(statusCode: number): boolean -- 2 equivalent calls inferred from this helper
	return statusCode >= 200 and statusCode < 300
end

function CreatorApiHttp.errorFrom(p)
	local result = tryJsonDecode(p.responseBody) -- inferred equivalent call
	if typeof(result) == "table" then
		local errorMessage = result.errorMessage or result.message
		if typeof(errorMessage) == "string" then
			return
				if typeof(result.errorCode) == "string" then `{result.errorCode}: {errorMessage}` else errorMessage,
				p.statusCode
		end
	end
	local v
	if typeof(p.responseBody) == "buffer" then
		v = buffer.tostring(p.responseBody)
	else
		v = p.responseBody or ""
	end
	return ("http %d: %s"):format(p.statusCode, v), p.statusCode
end

function CreatorApiHttp.jsonDecoder(callback)
	return function(p)
		if not isOk(p.statusCode) then -- inferred equivalent call
			local v, statusCode = CreatorApiHttp.errorFrom(p)
			return nil, v, statusCode
		end
		return callback(tryJsonDecode(p.responseBody)), nil, nil -- inferred equivalent call
	end
end

function CreatorApiHttp.noContentDecoder(callback)
	return function(p)
		if not isOk(p.statusCode) then -- inferred equivalent call
			local v, statusCode = CreatorApiHttp.errorFrom(p)
			return nil, v, statusCode
		end
		return callback(), nil, nil
	end
end

function CreatorApiHttp.multipart(networkImpl, method: string, url: string, items, analyticsKey: string, decode)
	return HttpClient.asPromise(HttpClient.createRequest({
		networkImpl = networkImpl,
		method = method,
		url = url,
		body = CreatorApiHttp.buildMultipartBody(items),
		headers = {},
		encode = HttpClient.encodeRaw("multipart/form-data; boundary=-------CreatorMonetizationFormBoundary"),
		decode = decode,
		analyticsKey = analyticsKey,
	}))
end

function CreatorApiHttp.json(networkImpl, method: string, url: string, body, analyticsKey: string, decode)
	return HttpClient.asPromise(HttpClient.createRequest({
		networkImpl = networkImpl,
		method = method,
		url = url,
		body = body,
		headers = {},
		decode = decode,
		analyticsKey = analyticsKey,
	}))
end

function CreatorApiHttp.get(options, url: string, analyticsKey: string, callback)
	return HttpClient.asPromise(HttpClient.createRequest({
		networkImpl = CreatorApiHttp.readNetwork(options),
		method = "GET",
		url = url,
		body = nil,
		headers = {},
		analyticsKey = analyticsKey,
		decode = CreatorApiHttp.jsonDecoder(callback),
	}))
end

function CreatorApiHttp.withQuery(p: string, items)
	local dict = {}
	for k, item in items do
		if item ~= nil and item ~= "" then
			dict[k] = item
		end
	end
	if next(dict) == nil then
		return p
	end
	return UrlBuilder.UrlBuilder.addQueryString(p, dict)
end

return CreatorApiHttp