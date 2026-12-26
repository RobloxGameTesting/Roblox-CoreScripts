local TimeToInteractiveTracker = script:FindFirstAncestor("TimeToInteractiveTracker")

local result = require(TimeToInteractiveTracker.Logger):new(script.Name)

local types = require(script.Parent.Parent.types)

local mergeTTIEventMetadata = require(script.Parent.Parent.Parent.Utils.mergeTTIEventMetadata)

return function(callback)
	return function(key: string, p)
		callback(function(dict)
			local entry = dict[key]
			if entry == nil then
				result:warning(`called before trackStart for eventName={key}`)
				return dict
			end

			local clone = table.clone(dict)

			local clone2 = table.clone(entry)
			clone2.metadata = mergeTTIEventMetadata(entry.metadata, p)
			clone[key] = clone2

			return clone
		end)
	end
end