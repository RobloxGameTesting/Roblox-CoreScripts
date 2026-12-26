local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function intersect(a, b)
	local rect = toRect(a)
	local rect2 = toRect(b)

	return returnValue(
		math.abs(rect.Min.X - rect2.Min.X) * 2 < rect.Width + rect2.Width
			and math.abs(rect.Min.Y - rect2.Min.Y) * 2 < rect.Height + rect2.Height,
		"Intersects the element",
		"Does not intersect the element"
	)
end

return intersect