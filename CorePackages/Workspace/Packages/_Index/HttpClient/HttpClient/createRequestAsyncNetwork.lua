local HttpService = game:GetService("HttpService")

local types = require(script.Parent.types)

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

local function createRequestAsyncNetwork()
	local function request(data, callback)
		assert(
			data.onMessage == nil,
			"createRequestAsyncNetwork does not support onMessage; use createRequestInternalNetwork"
		)

		local flag = false

		task.spawn(function()
			local success, result = pcall(function()
				return HttpService:RequestAsync({
					Url = data.url,
					Method = data.method,
					Headers = data.headers,
					Body = data.body,
				})
			end)
			if flag then
				return
			end
			flag = true

			if not success then
				callback(false, tostring(result))
				return
			end

			callback(true, {
				statusCode = tonumber(result.StatusCode) or 0,
				responseBody = result.Body,
				headers = toLowerKeyedHeaders(result.Headers),
			})
		end)

		return function()
			flag = true
		end
	end

	return { request = request }
end

return createRequestAsyncNetwork