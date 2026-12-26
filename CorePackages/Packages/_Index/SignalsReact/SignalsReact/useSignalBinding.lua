local Package = script.Parent.Parent
local React = require(Package.React)

local Signals = require(Package.Signals)
local createEffect = Signals.createEffect

local function useSignalBinding(callback)
	local state, setState = React.useBinding(callback(false))

	React.useLayoutEffect(function()
		setState(callback(false))
		return createEffect(function(p)
			setState(callback(p))
		end)
	end, { callback })

	return state
end

return useSignalBinding