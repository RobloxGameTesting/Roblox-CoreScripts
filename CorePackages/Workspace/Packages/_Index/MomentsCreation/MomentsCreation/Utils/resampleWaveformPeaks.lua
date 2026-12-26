local function resampleWaveformPeaks(list, count: number, min: number, max: number)
	local result = {}
	local len = #list
	for i = 1, count do
		local currentMin = min
		if len > 0 then
			local start = math.floor((i - 1) / count * len) + 1
			local limit = math.max(start, math.floor(i / count * len))
			local maxItem = 0
			for j = start, limit do
				maxItem = math.max(maxItem, list[j])
			end
			currentMin = math.clamp(maxItem, min, max)
		end
		table.insert(result, currentMin)
	end
	return result
end

return resampleWaveformPeaks