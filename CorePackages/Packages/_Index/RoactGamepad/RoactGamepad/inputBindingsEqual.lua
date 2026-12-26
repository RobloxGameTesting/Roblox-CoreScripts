local function inputBindingsEqual(a, b): boolean
	if a == b then
		return true
	end

	for k, value in pairs(a) do
		local entry = b[k]

		if entry == nil then
			return false
		end

		if value.kind ~= entry.kind or value.keyCode ~= entry.keyCode or value.action ~= entry.action then
			return false
		end

		local meta = value.meta
		local meta2 = entry.meta
		if meta ~= meta2 then
			if typeof(meta) ~= "table" or typeof(meta2) ~= "table" then
				return false
			end

			for k2, v in pairs(meta) do
				local entry2 = meta2[k2]
				if v ~= entry2 then
					return false
				end
			end

			for k2 in pairs(meta2) do
				if meta[k2] == nil then
					return false
				end
			end
		end
	end

	for k in pairs(b) do
		if a[k] == nil then
			return false
		end
	end

	return true
end

return inputBindingsEqual