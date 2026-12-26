-- 3 of 4 functions are the same as in Motion 0.0.7 (Roblox, MIT) and take their names from there; others: useInteraction

local Packages = script.Parent.Parent.Parent
local React = require(Packages.React)

local function useInteraction(onInteract)
	local isPressed, setIsPressed = React.useState(false)
	local isHovered, setIsHovered = React.useState(false)

	local functions = {
		onInputBegan = function(_, input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				setIsPressed(true)
			end
		end,

		onInputEnded = function(_, input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				if isPressed and isHovered then
					onInteract()
				end
				setIsPressed(false)
			end
		end,

		onMouseEnter = function()
			setIsHovered(true)
		end,

		onMouseLeave = function()
			setIsHovered(false)
			setIsPressed(false)
		end,
	}
	return functions, isPressed, isHovered
end

return useInteraction