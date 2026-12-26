local v = { instanceProcessingLimit = 1000 }

local DataModelTraversalOptions = {}

function DataModelTraversalOptions.new(items)
	local clone = table.clone(v)
	if items then
		for k, item in items do
			clone[k] = item
		end
	end
	return clone
end

return DataModelTraversalOptions