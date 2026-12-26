local function computeEditDistance(text: string, text2: string)
	if text == text2 then
		return 0
	end
	local maxMinMaxValue = #text
	local minMaxValue = #text2
	if maxMinMaxValue == 0 then
		return minMaxValue
	end
	if minMaxValue == 0 then
		return maxMinMaxValue
	end

	if maxMinMaxValue < minMaxValue then
		text, text2 = text2, text
		maxMinMaxValue, minMaxValue = minMaxValue, maxMinMaxValue
	end

	local v = table.create(minMaxValue + 1)
	local v2 = table.create(minMaxValue + 1)
	for i = 0, minMaxValue do
		v[i + 1] = i
	end

	for i = 1, maxMinMaxValue do
		v2[1] = i
		local byte = string.byte(text, i)
		for j = 1, minMaxValue do
			local v3 = if byte == string.byte(text2, j) then 0 else 1
			local v4 = v[j + 1] + 1
			local v5 = v2[j] + 1
			local sum = v[j] + v3
			local v6 = v4
			if v6 > v5 then
				v6 = v5
			end
			if v6 > sum then
				v6 = sum
			end
			v2[j + 1] = v6
		end
		v, v2 = v2, v
	end

	return v[minMaxValue + 1]
end

return computeEditDistance