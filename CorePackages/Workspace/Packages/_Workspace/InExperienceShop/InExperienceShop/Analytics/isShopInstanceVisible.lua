local function isShopInstanceVisible(guiObject, p): boolean
	local vector = p.max - p.min
	if vector.X <= 0 or vector.Y <= 0 then
		return false
	end

	local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2

	local flag = position.X > p.min.X and position.X < p.max.X
	local flag2 = position.Y > p.min.Y and position.Y < p.max.Y

	return flag and flag2
end

return isShopInstanceVisible