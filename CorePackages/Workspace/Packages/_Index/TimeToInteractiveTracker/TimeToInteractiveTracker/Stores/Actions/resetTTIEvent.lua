local types = require(script.Parent.Parent.types)

return function(callback)
	return function(key: string)
		callback(function(dict)
			local entry = dict[key]
			if entry == nil then
				return dict
			end

			local clone = table.clone(dict)
			clone[key] = {
				startTime = nil,
				endTime = nil,
				deltaMs = nil,
				sent = nil,
				metadata = table.clone(entry.metadata),
			}
			return clone
		end)
	end
end