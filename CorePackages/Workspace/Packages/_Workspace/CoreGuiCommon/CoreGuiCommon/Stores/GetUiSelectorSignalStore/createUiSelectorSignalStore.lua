local CoreGuiCommon = script:FindFirstAncestor("CoreGuiCommon")
local parent = CoreGuiCommon.Parent
local Signals = require(parent.Signals)

return function()
	local signal, setVisibility = Signals.createSignal(false)

	return {
		getVisibility = signal,
		setVisibility = setVisibility,
	}
end