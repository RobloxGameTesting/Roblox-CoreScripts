local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local StatusCode = require(script.Parent.Parent.StatusCode)

local Extreme = Enum.ThrottlingPriority.Extreme
local ApplicationJson = Enum.HttpContentType.ApplicationJson

local function doHttpGet(p, data) -- 1 equivalent call inferred from this helper
	return pcall(function()
		return HttpRbxApiService:GetAsyncFullUrl(
			p,
			data.throttlingPriority or Extreme,
			data.httpRequestType or nil
		)
	end)
end

local function doHttpPost(p, data)
	local v
	assert(data.postBody, "Expected a postBody to be specified with this request")
	if type(data.postBody) == "table" then
		v = HttpService:JSONEncode(data.postBody)
	elseif type(data.postBody) == "string" then
		v = data.postBody
	else
		error("Expected postBody to be a string or table")
	end

	return pcall(function()
		return HttpRbxApiService:PostAsyncFullUrl(
			p,
			v,
			data.throttlingPriority or Extreme,
			data.contentType or ApplicationJson,
			data.httpRequestType or nil
		)
	end)
end

local function createResponse(body)
	local statusCode = StatusCode.OK

	local success = pcall(function()
		return HttpService:JSONDecode(body)
	end)

	if not success then
		statusCode = tonumber(body:sub(6, 8))
	end

	return {
		Body = body,
		StatusCode = statusCode,
		Headers = {},
	}
end

return function(p, kind, data)
	return {
		Start = function(_, callback)
			local v, v2
			if kind == "GET" then
				v, v2 = doHttpGet(p, data) -- inferred equivalent call
			elseif kind == "POST" then
				v, v2 = doHttpPost(p, data)
			else
				error("Unsupported method: " .. kind)
			end

			local response = createResponse(v2)

			callback(v, response)
		end,
		Cancel = function() end,
	}
end