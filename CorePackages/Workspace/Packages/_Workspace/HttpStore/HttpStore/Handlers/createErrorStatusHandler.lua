local parent = script.Parent.Parent

local parent2 = parent.Parent
local Signals = require(parent2.Signals)
local InternalHttpStore = require(parent2.InternalHttpStore)
local Types = require(parent.Types)

local function createErrorStatusHandler(byStatusCode)
	return function(callback)
		return Signals.createComputed(function(p)
			local result = callback(p)
			if result.status == "Success" then
				local statusCode = result.response.StatusCode
				if byStatusCode[statusCode] ~= nil then
					byStatusCode[statusCode](result)
				end
			end

			return result
		end)
	end
end

return createErrorStatusHandler