local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local React = require(parent4.React)
local ControlState = require(parent2.Control.Enum.ControlState)

local function useControlState()
	local state, setState = React.useState(ControlState.Initialize)

	local callback = React.useCallback(function(_, p)
		setState(p)
	end, {})

	return state, callback
end

return useControlState