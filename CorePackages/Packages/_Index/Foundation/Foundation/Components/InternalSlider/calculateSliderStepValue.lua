local function calculateSliderStepValue(p: number, p2: number, range: NumberRange): number
	if p2 > 0 then
		local rounded = math.floor((p - range.Min) / p2 + 0.5)
		return math.clamp(range.Min + rounded * p2, range.Min, range.Max)
	end

	return p
end

return calculateSliderStepValue