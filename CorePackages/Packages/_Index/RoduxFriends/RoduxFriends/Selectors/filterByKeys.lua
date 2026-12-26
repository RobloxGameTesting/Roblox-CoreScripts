return function(items, dict)
	local result = {}

	for _, item in pairs(items) do
		local text = tostring(item)
		local entry = dict[text]
		if entry then
			result[text] = entry
		end
	end

	return result
end