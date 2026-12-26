local function littleTraceback(value: number?)
	local count = 1 + (value or 5)
	local traceback = debug.traceback()

	local v
	local v2 = 1
	for _ = 1, count do
		local _, finish = traceback:find("\n", v2, true)
		if not finish then
			return traceback:sub(v or 1)
		end
		v2 = finish + 1
		if not v then
			v = v2
		end
	end

	return traceback:sub(v or 1, v2 - 1)
end

return littleTraceback