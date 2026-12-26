local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local useIsGamepad = require(script.Parent.Hooks.useIsGamepad)

local function withIsGamepadInput(input)
	return function(p)
		local isGamepadInput = useIsGamepad()
		return React.createElement(
			input,
			Dash.join(p, { isGamepadInput = isGamepadInput })
		)
	end
end

return withIsGamepadInput