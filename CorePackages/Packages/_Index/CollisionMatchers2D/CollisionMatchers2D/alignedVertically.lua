local toRect = require(script.Parent.toRect)
local returnValue = require(script.Parent.returnValue)

local function alignedVertically(p, p2, verticalAlignment)
	local rect = toRect(p)
	local rect2 = toRect(p2)

	if verticalAlignment == Enum.VerticalAlignment.Top then
		return returnValue(rect.Min.Y == rect2.Min.Y, "", "")
	elseif verticalAlignment == Enum.VerticalAlignment.Center then
		local midpoint = (rect.Min + rect.Max) / 2
		local midpoint2 = (rect2.Min + rect2.Max) / 2
		return returnValue(midpoint.Y == midpoint2.Y, "", "")
	elseif verticalAlignment == Enum.VerticalAlignment.Bottom then
		return returnValue(rect.Max.Y == rect2.Max.Y, "", "")
	end

	return returnValue(false, "Invalid VerticalAlignment!")
end

return alignedVertically