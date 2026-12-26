local Foundation = script:FindFirstAncestor("Foundation")

local SliderStepDirection = require(Foundation.Components.InternalSlider.SliderStepDirection)

local SliderStepSize = require(Foundation.Components.InternalSlider.SliderStepSize)

local function calculateDirectionalStepValue(p: number, p2, range: NumberRange, value: number?, p3): number
	local difference = range.Max - range.Min

	local v
	if p3 == SliderStepSize.Page then
		v = math.max(0.1 * difference, value or 0)
	elseif value and value > 0 then
		v = value
	else
		v = 0.01 * difference
	end

	local v2 = if p2 == SliderStepDirection.Increment then v else -v
	return math.clamp(p + v2, range.Min, range.Max)
end

return calculateDirectionalStepValue