local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)

local ControlState = require(parent4.Core.Control.Enum.ControlState)
local useGuiControlState = require(parent3.Control.Hooks.useGuiControlState)

local function useGuiControlStateWithBinding(p, callback, flag: boolean)
	local state, setState = React.useBinding(ControlState.Initialize)
	local callback2 = React.useCallback(function(p, p2)
		setState(tostring(p2))
		if callback then
			callback(p, p2)
		end
	end, {})

	local guiControlState = useGuiControlState(p, callback2, flag)

	return guiControlState, state
end

return useGuiControlStateWithBinding