local parent = script.Parent.Parent

local parent2 = parent.Parent

local Signals = require(parent2.Signals)
local HttpSessionTracker = require(parent.HttpSessionTracker)
local InternalHttpStore = require(parent2.InternalHttpStore)

local function createCancelRequestHandler(p: number)
	return function(callback)
		return Signals.createComputed(function(p2)
			local result = callback(p2)
			if p ~= HttpSessionTracker.currentSession() then
				return {
					status = "Failed",
					config = result.config,
					cancelled = true,
				}
			end
			return result
		end)
	end
end

return createCancelRequestHandler