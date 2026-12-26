local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local GetLatestCaptureStore = require(Package.Stores.GetLatestCaptureStore)
local Types = require(Package.Types)

local function useLatestCapture()
	local state, setState = React.useState(function()
		return GetLatestCaptureStore(false).getLatestCapture(false)
	end)

	React.useEffect(function()
		return Signals.createEffect(function(p)
			setState(GetLatestCaptureStore(p).getLatestCapture(p))
		end)
	end, {})

	return state
end

return useLatestCapture