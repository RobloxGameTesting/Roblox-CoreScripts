local Package = script.Parent.Parent

local LuauPolyfill = require(Package.LuauPolyfill)
local Error = LuauPolyfill.Error

local Promise = require(Package.Promise)

local Response = require(script.Parent.Response)
local response = Response.Response

local Request = require(script.Parent.Request)
local request = Request.Request

local function parseResponse(data) -- 1 equivalent call inferred from this helper
	local body = data.Body

	return response.new(body, {
		status = data.StatusCode,
		statusText = data.StatusMessage,
		headers = data.Headers,
	})
end

local function buildFetch(object)
	local function fetch(a, b)
		return Promise.new(function(resolve, reject)
			local success, result = pcall(function()
				return request.new(a, b)
			end)
			if not success then
				reject(Error.new(result))
				return
			end

			local internal = object:RequestInternal({
				Url = result.url,
				Method = result.method,
				Body = result.body,
				Headers = result.headers.headerList,
				CachePolicy = result.cache,
			})

			internal:Start(function(flag, data)
				if flag then
					local response = parseResponse(data) -- inferred equivalent call
					resolve(response)
				else
					result.signal:fire()
					reject(Error.new(data.ErrorMessage))
				end
			end)
		end)
	end

	return fetch
end

return buildFetch