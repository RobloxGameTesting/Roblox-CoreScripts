local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function insideBelow(p, p2, value)
	local rect = toRect(p)
	local rect2 = toRect(p2)

	local difference = rect.Min - rect2.Min
	if value then
		if typeof(value) == "number" then
			value = NumberRange.new(value)
		end

		return returnValue(
			value.Min <= difference.Y and value.Max >= difference.Y,
			"Was within range",
			"Was not within range ( " .. tostring(value) .. ")"
		)
	end
	return returnValue(difference.Y >= 0, "Was not above the element", "Was too far above the element")
end

return insideBelow