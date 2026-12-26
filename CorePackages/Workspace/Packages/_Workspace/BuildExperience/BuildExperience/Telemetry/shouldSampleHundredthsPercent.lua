local function shouldSampleHundredthsPercent(value: number): boolean
	if value <= 0 then
		return false
	end

	if value >= 10000 then
		return true
	end

	return math.random(1, 10000) <= value
end

return shouldSampleHundredthsPercent