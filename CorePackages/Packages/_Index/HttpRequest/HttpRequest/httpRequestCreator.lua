local parent = script:FindFirstAncestor("HttpRequest").Parent
local Promise = require(parent.Promise)

local HttpRequest = require(script.Parent.HttpRequest)

return function(p)
	assert(type(p.requestFunction) == "function", "Expected requestFunction to be a function")

	return function(value, text, p2)
		assert(type(value) == "string", "Expected url to be a string")
		assert(type(text) == "string", "Expected requestMethod to be a string")
		assert(not p2 or type(p2) == "table", "Expected options to be a table")
		text = string.upper(text)

		local httpRequest = HttpRequest.new(p, value, text, p2)

		local promise = Promise.new(function(resolve, reject)
			coroutine.wrap(function()
				httpRequest:start(resolve, reject)
			end)()
		end)

		local function cancel()
			httpRequest:cancel()
		end

		return promise, cancel
	end
end