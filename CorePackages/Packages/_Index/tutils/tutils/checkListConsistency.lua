return function(items)
	local flag = false
	local flag2 = false
	local flag3 = true

	local count = 1
	for k, _ in pairs(items) do
		if type(k) == "string" then
			flag2 = true
		elseif type(k) == "number" then
			if count ~= k then
				flag3 = false
			end
			flag = true
		else
			return false
		end

		if flag2 and flag then
			return false
		end

		count += 1
	end

	if flag then
		return flag3
	end

	return true
end