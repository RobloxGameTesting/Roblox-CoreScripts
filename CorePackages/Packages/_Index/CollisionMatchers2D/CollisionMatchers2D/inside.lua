local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function isPointInside(vector, rect): boolean -- 2 equivalent calls inferred from this helper
	return vector.X >= rect.Min.X and vector.X <= rect.Max.X and vector.Y >= rect.Min.Y and vector.Y <= rect.Max.Y
end

local function inside(a, b)
	local rect = toRect(a)
	local rect2 = toRect(b)

	return returnValue(
		isPointInside(rect.Min, rect2) and isPointInside(rect.Max, rect2), -- inferred equivalent call
		"Is inside the element",
		"Is not inside the element"
	)
end

return inside