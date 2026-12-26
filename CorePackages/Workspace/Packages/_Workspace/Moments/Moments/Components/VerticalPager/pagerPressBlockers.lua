local set = {}

local PagerPressBlockers = {}

function PagerPressBlockers.register(key)
	set[key] = true
	return function()
		set[key] = nil
	end
end

function PagerPressBlockers.isBlocked(vector): boolean
	for guiObject in set do
		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize = guiObject.AbsoluteSize

		if
			vector.X >= absolutePosition.X
			and vector.X <= absolutePosition.X + absoluteSize.X
			and vector.Y >= absolutePosition.Y
			and vector.Y <= absolutePosition.Y + absoluteSize.Y
		then
			return true
		end
	end
	return false
end

return PagerPressBlockers