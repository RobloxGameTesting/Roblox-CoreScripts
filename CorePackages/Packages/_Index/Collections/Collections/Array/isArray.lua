-- 1 of 1 functions is the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and takes its names from there

return function(value): boolean
	if typeof(value) ~= "table" then
		return false
	end
	if next(value) == nil then
		return true
	end

	if #value == 0 then
		return false
	end

	local count = 0
	local sum = 0
	for key in pairs(value) do
		if typeof(key) ~= "number" then
			return false
		end
		if key % 1 ~= 0 or key < 1 then
			return false
		end
		count += 1
		sum += key
	end

	return sum == count * (count + 1) / 2
end