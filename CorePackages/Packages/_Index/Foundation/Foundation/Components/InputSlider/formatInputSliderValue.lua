local function formatInputSliderValue(value: number): string
	local v = math.floor(value * 1000 + 0.5) / 1000

	if v == 0 then
		v = 0
	end
	return tostring(v)
end

return formatInputSliderValue