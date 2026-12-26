local HttpService = game:GetService("HttpService")

local Promise = require(script.Parent.Parent.Utility.Promise)

local Extreme = Enum.ThrottlingPriority.Extreme
local ApplicationJson = Enum.HttpContentType.ApplicationJson

return function(object)
	local function doHttpPost(value, state) -- 1 equivalent call inferred from this helper
		assert(state.postBody, "Expected a postBody to be specified with this request")
		assert(type(state.postBody) == "string", "Expected postBody to be a string")

		if not state.contentType then
			state.contentType = ApplicationJson
		end

		if not state.throttlingPriority then
			state.throttlingPriority = Extreme
		end

		return function()
			return object:PostAsyncFullUrl(
				value,
				state.postBody,
				state.throttlingPriority,
				state.contentType
			)
		end
	end

	local function doHttpGet(value) -- 1 equivalent call inferred from this helper
		return function()
			return object:GetAsyncFullUrl(value, Extreme)
		end
	end

	return function(value, text, state)
		assert(type(value) == "string", "Expected url to be a string")
		assert(type(text) == "string", "Expected requestMethod to be a string")
		assert(not state or type(state) == "table", "Expected options to be a table")
		text = string.upper(text)

		local callback
		if text == "POST" then
			callback = doHttpPost(value, state) -- inferred equivalent call
		elseif text == "GET" then
			callback = doHttpGet(value) -- inferred equivalent call
		else
			error(string.format("Unsupported requestMethod : %s", text or "nil"))
		end

		return Promise.new(function(resolve, reject)
			if callback then
				coroutine.wrap(function()
					local success, result = pcall(callback)

					if success then
						local success2, result2 = pcall(function()
							return HttpService:JSONDecode(result)
						end)
						if success2 then
							resolve({ responseBody = result2 })
						else
							reject(result2)
						end
					else
						reject(result)
					end
				end)()
			else
				reject()
			end
		end)
	end
end