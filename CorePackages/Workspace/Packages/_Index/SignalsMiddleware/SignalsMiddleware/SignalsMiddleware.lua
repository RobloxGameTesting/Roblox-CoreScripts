local Package = script.Parent.Parent
local SignalsExperimental = require(Package.SignalsExperimental)
local SharedFlags = require(Package.SharedFlags)
local ActionHandlers = require(script.Parent.ActionHandlers)

local FFlagSignalsRegistryOwnedFanout = SharedFlags.FFlagSignalsRegistryOwnedFanout

local function createSignalsMiddleware(dict)
	return function(callback, _)
		return function(p)
			if FFlagSignalsRegistryOwnedFanout then
				local result
				SignalsExperimental.batch(function()
					ActionHandlers.handleAction(dict, p)

					result = callback(p)
				end)
				return result
			end

			local entry = dict[p.type]

			if entry and #entry > 0 then
				SignalsExperimental.batch(function()
					local v = true
					for _, fn in entry do
						v = fn(p) and v
					end

					if not v then
						return callback(p)
					end
					return nil
				end)
				return nil
			end

			return callback(p)
		end
	end
end

return createSignalsMiddleware