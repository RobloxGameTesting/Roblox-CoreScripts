local PageLoadConfig = require(script.Parent.PageLoadConfig)

function isElementInScreenBounds(guiObject, vector: Vector2, p: number): boolean
	local absolutePosition = guiObject.AbsolutePosition
	local absoluteSize = guiObject.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return false
	end

	local x = absolutePosition.X
	local x2 = absolutePosition.X + absoluteSize.X

	local x3 = vector.X

	local clamped = math.max(x, 0)
	local min = math.min(x2, x3)
	local clamped2 = math.max(0, min - clamped)

	local y = absolutePosition.Y
	local y2 = absolutePosition.Y + absoluteSize.Y

	local y3 = vector.Y

	local max = math.max(y, p)
	local min2 = math.min(y2, y3)
	local clamped3 = math.max(0, min2 - max)

	local flag = clamped2 >= absoluteSize.X * PageLoadConfig.SCREEN_BOUNDS.MIN_VISIBILITY_RATIO
	local flag2 = clamped3 >= absoluteSize.Y * PageLoadConfig.SCREEN_BOUNDS.MIN_VISIBILITY_RATIO

	return flag and flag2
end

return isElementInScreenBounds