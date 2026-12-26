local parent = script.Parent
local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local HttpSignals = require(parent2.HttpSignals)

local HttpStoreTypes = require(parent.HttpStoreTypes)

local function createParsedResponse(callback, config)
	return Signals.createComputed(function(p)
		local result = callback(p)
		if result.status == "success" then
			local response = result.data
			return {
				status = "Success",
				config = config,
				response = response,
			}
		elseif result.status == "error" then
			local err = result.error
			return {
				status = "Failed",
				config = config,
				response = err,
			}
		end
		return {
			status = "Fetching",
			config = config,
		}
	end)
end

return createParsedResponse