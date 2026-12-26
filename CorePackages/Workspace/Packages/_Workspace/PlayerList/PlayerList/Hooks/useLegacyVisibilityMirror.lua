local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Signals = require(parent2.Signals)

local function useLegacyVisibilityMirror(flag: boolean)
	local v, fn = React.useMemo(function()
		return Signals.createSignal(flag)
	end, {})

	React.useEffect(function()
		fn(flag)
	end, { flag })

	return v
end

return useLegacyVisibilityMirror