local CorePackages = game:GetService("CorePackages")
local HttpService = game:GetService("HttpService")

local Promise = require(CorePackages.Packages.Promise)

local Extreme = Enum.ThrottlingPriority.Extreme
local ApplicationJson = Enum.HttpContentType.ApplicationJson

return function(object)
	local function doHttpPost(value, state)
		local v
		assert(state.postBody, "Expected a postBody to be specified with this request")
		if type(state.postBody) == "table" then
			v = HttpService:JSONEncode(state.postBody)
		elseif type(state.postBody) == "string" then
			v = state.postBody
		else
			error("Expected postBody to be a string or table")
		end

		if not state.contentType then
			state.contentType = ApplicationJson
		end

		if not state.throttlingPriority then
			state.throttlingPriority = Extreme
		end

		return function()
			return object:PostAsyncFullUrl(
				value,
				v,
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
			callback = doHttpPost(value, state)
		elseif text == "GET" then
			callback = doHttpGet(value) -- inferred equivalent call
		else
			error(string.format("Unsupported requestMethod : %s", text or "nil"))
		end

		return Promise.new(function(resolve, reject)
			if callback then
				spawn(function()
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
				end)
			else
				reject()
			end
		end)
	end
end