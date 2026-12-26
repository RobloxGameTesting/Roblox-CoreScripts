local function createShallowEqualAndTables(items)
	local set = {}
	for _, item in items do
		set[item] = true
	end

	return function(a, b): boolean
		for k, value in a do
			local entry = b[k]

			if set[k] then
				if typeof(value) ~= "table" or typeof(entry) ~= "table" then
					return false
				end

				for k2, v in value do
					if v ~= entry[k2] then
						return false
					end
				end

				for k2, _ in entry do
					if value[k2] == nil then
						return false
					end
				end
			elseif value ~= entry then
				return false
			end
		end

		for k, _ in b do
			if a[k] == nil then
				return false
			end
		end

		return true
	end
end

return createShallowEqualAndTables