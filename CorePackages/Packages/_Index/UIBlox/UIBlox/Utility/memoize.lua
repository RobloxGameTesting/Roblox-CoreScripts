local function captureSize(...)
	return { ... }, select("#", ...)
end

local function memoize(callback)
	assert(type(callback) == "function", "memoize requires a function to memoize")

	local args
	local lastCount
	local list
	local last

	return function(...)
		local count = select("#", ...)

		while count > 0 and select(count, ...) == nil do
			count -= 1
		end

		if count ~= lastCount then
			args = { ... }
			lastCount = count
			list, last = captureSize(callback(...))
			return unpack(list, 1, last)
		end

		for i = 1, lastCount do
			if select(i, ...) ~= args[i] then
				args = { ... }
				list, last = captureSize(callback(...))
				break
			end
		end

		return unpack(list, 1, last)
	end
end

return memoize