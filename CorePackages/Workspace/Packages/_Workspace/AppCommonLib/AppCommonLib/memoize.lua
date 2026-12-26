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
			list, last = captureSize(callback(...))
			args = { ... }
			lastCount = count
			return unpack(list, 1, last)
		end

		for i = 1, lastCount do
			if select(i, ...) ~= args[i] then
				list, last = captureSize(callback(...))
				args = { ... }
				break
			end
		end

		return unpack(list, 1, last)
	end
end

return memoize