local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function above(p, p2, value: number)
	local rect = toRect(p)
	local rect2 = toRect(p2)

	local v = -(rect.Max - rect2.Min)
	if value then
		if typeof(value) == "number" then
			value = NumberRange.new(value)
		end

		return returnValue(
			value.Min <= v.Y and value.Max >= v.Y,
			"Was within range",
			"Was not within range ( " .. tostring(value) .. ")"
		)
	end
	return returnValue(v.Y >= 0, "Was above the element", "Was below the element")
end

return above