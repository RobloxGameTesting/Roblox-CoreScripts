local getStepGridPosition = require(script.Parent.getStepGridPosition)

local function calculateInputSliderValue(value: number, p: number, p2: number, p3: number?, range: NumberRange): number
	local product = p * p2
	local product2 = math.sign(product) * math.floor(math.abs(product))
	if product2 == 0 then
		return math.clamp(value, range.Min, range.Max)
	end

	local value2 = value + product2
	if p3 ~= nil then
		local stepGridPosition = getStepGridPosition(value, p3, range)
		local roundedStepGridPosition
		if product2 > 0 then
			roundedStepGridPosition = math.floor(stepGridPosition)
		else
			roundedStepGridPosition = math.ceil(stepGridPosition)
		end
		value2 = range.Min + (roundedStepGridPosition + product2) * p3
	end

	return math.clamp(value2, range.Min, range.Max)
end

return calculateInputSliderValue