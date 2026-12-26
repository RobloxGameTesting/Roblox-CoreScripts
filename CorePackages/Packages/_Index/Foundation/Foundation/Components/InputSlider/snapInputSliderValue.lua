local getStepGridPosition = require(script.Parent.getStepGridPosition)

local function snapInputSliderValue(value: number, p: number?, range: NumberRange)
	local clamped = math.clamp(value, range.Min, range.Max)
	if p == nil then
		return clamped
	end

	local value2 = range.Min + math.round(getStepGridPosition(clamped, p, range)) * p
	if math.abs(range.Max - clamped) < math.abs(value2 - clamped) then
		return range.Max
	end
	return math.clamp(value2, range.Min, range.Max)
end

return snapInputSliderValue