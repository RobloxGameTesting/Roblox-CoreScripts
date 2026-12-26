local function calculateSliderValueFraction(p: number, range: NumberRange): number
	return math.clamp((p - range.Min) / (range.Max - range.Min), 0, 1)
end

return calculateSliderValueFraction