local types = require(script.Parent.Parent.types)

return function(callback)
	return function(key: string)
		callback(function(dict)
			if dict[key] == nil then
				return dict
			end

			local clone = table.clone(dict)
			clone[key] = nil
			return clone
		end)
	end
end