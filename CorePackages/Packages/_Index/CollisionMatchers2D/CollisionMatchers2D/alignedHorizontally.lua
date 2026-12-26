local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function alignedHorizontally(p, p2, horizontalAlignment)
	local rect = toRect(p)
	local rect2 = toRect(p2)

	if horizontalAlignment == Enum.HorizontalAlignment.Left then
		return returnValue(rect.Min.X == rect2.Min.X, "", "")
	elseif horizontalAlignment == Enum.HorizontalAlignment.Center then
		local midpoint = (rect.Min + rect.Max) / 2
		local midpoint2 = (rect2.Min + rect2.Max) / 2
		return returnValue(midpoint.X == midpoint2.X, "", "")
	elseif horizontalAlignment == Enum.HorizontalAlignment.Right then
		return returnValue(rect.Max.X == rect2.Max.X, "", "")
	end

	return returnValue(false, "Invalid horizontal alignment!")
end

return alignedHorizontally