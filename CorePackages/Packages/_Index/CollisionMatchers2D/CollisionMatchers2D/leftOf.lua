local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function leftOf(p, p2, value)
	local rect = toRect(p)
	local rect2 = toRect(p2)

	local v = -(rect.Max - rect2.Min)
	if value then
		if typeof(value) == "number" then
			value = NumberRange.new(value)
		end

		return returnValue(
			value.Min <= v.X and value.Max >= v.X,
			"Was within range",
			"Was not within range ( " .. tostring(value) .. ")"
		)
	end
	return returnValue(v.X >= 0, "Was not right of the element", "Was to the right of the element")
end

return leftOf