local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Signals = require(parent2.Signals)

local CoreScriptsRoactCommon = require(parent2.CoreScriptsRoactCommon)

local function useSignalMapState(p)
	local state, setState = React.useState(p)

	React.useLayoutEffect(function()
		setState(p)
		return Signals.createEffect(function(p2)
			p.getCount(p2)
			setState(p)
		end)
	end, { p })

	return state
end

return useSignalMapState