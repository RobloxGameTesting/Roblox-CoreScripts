local UserInputService = game:GetService("UserInputService")
local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)
local useExternalEvent = require(script.Parent.useExternalEvent)
local getInputGroup = require(parent.InputType).getInputGroup

local function useInputType(input)
	local v = input or UserInputService

	local function getLastInputType()
		local lastInputType = v:GetLastInputType()
		return getInputGroup(lastInputType)
	end

	local state, setState = React.useState(getLastInputType)

	local callback = React.useCallback(function(p)
		local inputGroup = getInputGroup(p)
		if inputGroup ~= nil then
			setState(inputGroup)
		end
	end)

	useExternalEvent(v.LastInputTypeChanged, callback)

	React.useEffect(function()
		setState(getLastInputType())
	end, {})

	return state
end

return useInputType