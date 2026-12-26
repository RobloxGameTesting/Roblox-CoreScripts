local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local function useCommentBodyToggle(p, callback, current: string, flag: boolean, flag2: boolean)
	local containsPoint = p.containsPoint

	local ref = React.useRef(nil)

	local callback2 = React.useCallback(function(vector2: Vector2, p: number)
		ref.current = nil
		if callback == nil or not containsPoint(vector2) then
			return
		end
		local flag3 = p < 2
		if not flag2 or flag3 and not flag then
			callback(current)
		elseif flag3 then
			ref.current = current
		end
	end, { callback, containsPoint, current, flag, flag2 })

	local callback3 = React.useCallback(function()
		local current = ref.current
		ref.current = nil
		if current ~= nil and callback ~= nil then
			callback(current)
		end
	end, { callback })

	local isActive = callback ~= nil
	local isTruncatable = isActive and p.isTruncatable
	return {
		isActive = isActive,
		canToggle = isTruncatable,
		onTap = if isTruncatable then callback2 else nil,
		onSingleTapConfirmed = if isTruncatable and flag2 then callback3 else nil,
	}
end

return useCommentBodyToggle