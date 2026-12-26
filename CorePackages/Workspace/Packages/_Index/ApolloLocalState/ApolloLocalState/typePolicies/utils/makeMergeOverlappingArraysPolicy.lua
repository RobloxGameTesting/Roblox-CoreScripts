local function makeMergeOverlappingArraysPolicy(p: string)
	local function mergeOverlappingArraysPolicy(_, options, options2, object)
		options = options or {}
		options2 = options2 or {}
		if #options2 == 0 then
			return options
		end
		if #options == 0 then
			return options2
		end

		local keys = {}
		local clone = table.clone(options)

		for key, v in clone do
			local field = object:readField(p, v)
			if field then
				keys[field] = key
			end
		end

		for _, option in options2 do
			local field = object:readField(p, option)
			if field and keys[field] then
				local key = keys[field]
				clone[key] = object:mergeObjects(clone[key], option)
			else
				table.insert(clone, option)
			end
		end

		return clone
	end

	return mergeOverlappingArraysPolicy
end

return makeMergeOverlappingArraysPolicy