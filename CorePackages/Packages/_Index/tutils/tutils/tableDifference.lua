return function(a, b)
	local result = {}

	for k, value in pairs(a) do
		if b[k] ~= a[k] then
			result[k] = value
		end
	end

	for k, v in pairs(b) do
		if b[k] ~= a[k] then
			result[k] = v
		end
	end

	return result
end