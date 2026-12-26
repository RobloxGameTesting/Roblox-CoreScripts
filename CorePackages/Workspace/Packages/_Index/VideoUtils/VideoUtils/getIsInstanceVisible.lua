local function getIsInstanceVisible(guiObject, p, p2: number): boolean
	if not guiObject then
		return false
	end

	local absoluteSize = guiObject.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return false
	end

	local absolutePosition = guiObject.AbsolutePosition
	local position = absolutePosition + absoluteSize

	local max = math.max(absolutePosition.X, p.min.X)
	local min = math.min(position.X, p.max.X)
	local difference = min - max

	if difference <= 0 then
		return false
	end

	local max2 = math.max(absolutePosition.Y, p.min.Y)
	local min2 = math.min(position.Y, p.max.Y)
	local difference2 = min2 - max2

	if difference2 <= 0 then
		return false
	end

	local product = absoluteSize.X * absoluteSize.Y
	return p2 <= difference * difference2 * 100 / product
end

return getIsInstanceVisible