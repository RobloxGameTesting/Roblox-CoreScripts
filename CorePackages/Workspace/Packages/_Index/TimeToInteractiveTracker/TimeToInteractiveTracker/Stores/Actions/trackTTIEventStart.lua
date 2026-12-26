local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")
local parent = TimeToInteractiveTracker.Parent

local types = require(script.Parent.Parent.types)

local now = require(script.Parent.Parent.Parent.Utils.now)
local FFlagLuaAppNavTTIMeasurementV2 = require(parent.SharedFlags).FFlagLuaAppNavTTIMeasurementV2

return function(callback, dict)
	local set = {}

	return function(key: string, flag: boolean?)
		if FFlagLuaAppNavTTIMeasurementV2 and dict then
			dict[key] = nil
		end

		callback(function(dict)
			local entry = dict[key]

			local startTime = now()

			local clone = table.clone(dict)
			clone[key] = {
				startTime = startTime,
				endTime = nil,
				deltaMs = nil,
				sent = nil,
				metadata = if entry ~= nil then table.clone(entry.metadata) else {},
			}

			if flag then
				clone[key].metadata.coldStart = not set[key]
				set[key] = true
			end

			return clone
		end)
	end
end