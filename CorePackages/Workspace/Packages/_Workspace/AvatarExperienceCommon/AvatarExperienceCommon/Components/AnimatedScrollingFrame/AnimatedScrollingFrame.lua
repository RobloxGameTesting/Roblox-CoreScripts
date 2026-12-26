local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local React = require(parent.React)
local useAXAnimateScrollFrame = require(script.Parent.useAXAnimateScrollFrame)

local function AnimatedScrollingFrame(props, callback)
	local ref = React.useRef(nil)
	useAXAnimateScrollFrame(ref)
	local ref2 = React.useCallback(function(current)
		ref.current = current
		if typeof(callback) == "table" then
			callback.current = current
		elseif typeof(callback) == "function" then
			callback(current)
		end
	end, { callback })

	local clone = table.clone(props)
	clone.children = nil
	clone.ref = ref2
	return React.createElement("ScrollingFrame", clone, props.children)
end

return React.forwardRef(AnimatedScrollingFrame)