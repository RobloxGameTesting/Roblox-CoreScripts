local Package = script.Parent.Parent

local parent = Package.Parent

local Signals = require(parent.Signals)
local HttpSessionTracker = require(Package.HttpSessionTracker)
local HttpStoreTypes = require(Package.HttpStoreTypes)

local function createCancelRequestHandler(callback)
	local currentSession = HttpSessionTracker.currentSession()
	return Signals.createComputed(function(p)
		local result = callback(p)
		if currentSession ~= HttpSessionTracker.currentSession() then
			return {
				status = "Failed",
				config = result.config,
				cancelled = true,
			}
		end
		return result
	end)
end

return createCancelRequestHandler