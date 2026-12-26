local UserInputService = game:GetService("UserInputService")
local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)
local useExternalEvent = require(script.Parent.useExternalEvent)
local isGamepadInput = require(script.Parent.Parent.isGamepadInput)

local function useIsGamepad(p)
	local v = p or UserInputService

	local function wasLastInputGamepad()
		local lastInputType = v:GetLastInputType()
		return isGamepadInput(lastInputType)
	end

	local state, setState = React.useState(wasLastInputGamepad)

	local callback = React.useCallback(function(p)
		local gamepadInput = isGamepadInput(p)
		if gamepadInput ~= nil then
			setState(gamepadInput)
		end
	end)

	useExternalEvent(v.LastInputTypeChanged, callback)

	React.useEffect(function()
		setState(wasLastInputGamepad())
	end, {})

	return state
end

return useIsGamepad