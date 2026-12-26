local function getStepGridPosition(p: number, p2: number, range: NumberRange)
	local ratio = (p - range.Min) / p2
	local rounded = math.round(ratio)
	if math.abs(ratio - rounded) < 1e-9 then
		return rounded
	end
	return ratio
end

return getStepGridPosition