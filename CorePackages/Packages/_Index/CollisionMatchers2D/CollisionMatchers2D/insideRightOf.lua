local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function insideRightOf(p, p2, value)
	local rect = toRect(p)
	local rect2 = toRect(p2)

	local difference = rect.Min - rect2.Min
	if value then
		if typeof(value) == "number" then
			value = NumberRange.new(value)
		end

		return returnValue(
			value.Min <= difference.X and value.Max >= difference.X,
			"Was within range",
			"Was not within range ( " .. tostring(value) .. ")"
		)
	end
	return returnValue(difference.X >= 0, "Was not left of the element", "Was too far left of the element")
end

return insideRightOf