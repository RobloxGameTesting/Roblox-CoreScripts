local types = require(script.Parent.Parent.types)

return function(callback)
	return function()
		local keys = {}
		callback(function(items)
			local result = {}
			for key, item in items do
				if item and (item.startTime == nil or item.sent == true) then
					result[key] = item
				else
					table.insert(keys, key)
				end
			end
			return result
		end)
		return keys
	end
end