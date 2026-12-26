local SliderStepDirection = require(script.Parent.SliderStepDirection)

local SliderStepSize = require(script.Parent.SliderStepSize)

local function calculateAdjacentStepValue(p: number, p2, range: NumberRange, p3: number?, p4): number
	local difference = range.Max - range.Min
	local isIncrement = p2 == SliderStepDirection.Increment

	if p3 and p3 > 0 then
		local v
		if p4 == SliderStepSize.Page then
			v = math.max(1, math.round(0.1 * difference / p3))
		else
			v = 1
		end

		local ratio = (p - range.Min) / p3
		local v2 = math.max(1, math.abs(ratio)) * 1e-6

		local v3 = if isIncrement then math.floor(ratio + v2) + v else math.ceil(ratio - v2) - v

		return math.clamp(range.Min + v3 * p3, range.Min, range.Max)
	end

	local v = if p4 == SliderStepSize.Page then 0.1 * difference else 0.01 * difference
	local v2 = if isIncrement then v else -v

	return math.clamp(p + v2, range.Min, range.Max)
end

return calculateAdjacentStepValue