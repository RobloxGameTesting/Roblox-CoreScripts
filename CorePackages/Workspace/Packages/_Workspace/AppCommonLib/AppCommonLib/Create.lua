local function create(className: string)
	return function(items)
		local instance = Instance.new(className)
		local foundItem

		for k, item in pairs(items) do
			if type(k) == "number" and typeof(item) == "Instance" then
				item.Parent = instance
			elseif type(k) == "string" then
				if k == "Parent" then
					foundItem = item
				else
					instance[k] = item
				end
			end
		end

		instance.Parent = foundItem

		return instance
	end
end

return create