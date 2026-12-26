local function getElapsedTimeMs(x: number): number
	local v = (os.clock() - x) * 1000
	if v <= 0 then
		return 0
	end
	return math.round(v * 100) / 100
end

return getElapsedTimeMs