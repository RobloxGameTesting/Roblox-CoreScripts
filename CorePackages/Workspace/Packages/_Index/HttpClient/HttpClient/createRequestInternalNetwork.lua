local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)
local FFlagHttpClientMrRouterHeaders = require(script.Parent.Flags.FFlagHttpClientMrRouterHeaders)

local MrRouterHeaders
if FFlagHttpClientMrRouterHeaders then
	local httpClient = script:FindFirstAncestor("HttpClient")
	local parent = httpClient.Parent
	MrRouterHeaders = require(parent.MrRouterHeaders)
end

local function toLowerKeyedHeaders(headers)
	if typeof(headers) ~= "table" then
		return nil
	end
	local texts = {}
	for k, header in headers do
		texts[tostring(k):lower()] = tostring(header)
	end
	return texts
end

local function createRequestInternalNetwork(p)
	local transportFailuresAsResponses = p ~= nil and p.transportFailuresAsResponses

	local function request(data, callback)
		local headers = data.headers
		if FFlagHttpClientMrRouterHeaders then
			headers = MrRouterHeaders.injectMrRouterHeaders(data.headers)
		end

		local internal = HttpService:RequestInternal({
			Url = data.url,
			Method = data.method,
			Headers = headers,
			Body = data.body,

			OnMessage = data.onMessage,
			Priority = data.priority,
		})

		local flag = false

		internal:Start(function(flag2: boolean, value)
			if flag then
				return
			end
			flag = true
			if typeof(value) == "table" and (flag2 or transportFailuresAsResponses) then
				local stats
				if typeof(value.Stats) == "table" then
					stats = {}
					for k, stat in value.Stats do
						if typeof(k) == "string" and typeof(stat) == "number" then
							stats[k] = stat
						elseif k == "WasRequestRetried" and typeof(stat) == "boolean" then
							stats[k] = if stat then 1 else 0
						end
					end
				end
				callback(true, {
					statusCode = tonumber(value.StatusCode) or 0,
					responseBody = value.Body,
					headers = toLowerKeyedHeaders(value.Headers),
					httpError = value.HttpError,
					stats = stats,
					wasTransportFailure = if transportFailuresAsResponses then not flag2 else nil,
				})
			elseif transportFailuresAsResponses then
				callback(false, tostring(value or "RequestInternal failed"))
			else
				callback(false, tostring(value and value.StatusMessage or "RequestInternal failed"))
			end
		end)

		return function()
			if flag then
				return
			end
			flag = true
			pcall(function()
				internal:Cancel()
			end)
		end
	end

	return { request = request }
end

return createRequestInternalNetwork