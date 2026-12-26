-- 1 of 1 functions is the same as in llama 1.0.0 (freddylist/llama, MIT) and takes its names from there

local function splice(list, start, finish, ...)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local startType = type(start)
	assert(startType == "number" and start % 1 == 0, "expected an integer for second argument, got " .. startType)

	local finishType = type(finish)
	assert(finishType == "number" and finish % 1 == 0, "expected an integer for third argument, got " .. finishType)

	assert(start <= finish, "start index must be less than or equal to end index")

	local new = {}
	local index = 1
	local len = #list

	start = math.max(start, 1)
	local _ = math.min(start, len)
	for k = 1, len do
		local i = k
		if i == start then
			for j = 1, select("#", ...) do
				new[index] = select(j, ...)
				index += 1
			end
		else
			new[index] = list[i]
			index += 1
		end
	end

	return new
end

return splice