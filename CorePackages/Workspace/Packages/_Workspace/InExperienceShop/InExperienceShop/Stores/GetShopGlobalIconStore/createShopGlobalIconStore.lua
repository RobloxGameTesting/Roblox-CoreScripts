local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, setEnabled = createSignal(false)

	local signal2, setStatusIndicatorEnabled = createSignal(false)
	local signal3, setFreeTrialStatusIndicatorEnabled = createSignal(false)
	local signal4, setIconInstance = createSignal(nil)

	local function getStatusIndicatorEnabled(p)
		return signal2(p) or signal3(p)
	end

	return {
		getEnabled = signal,
		setEnabled = setEnabled,
		getStatusIndicatorEnabled = getStatusIndicatorEnabled,
		setStatusIndicatorEnabled = setStatusIndicatorEnabled,
		setFreeTrialStatusIndicatorEnabled = setFreeTrialStatusIndicatorEnabled,
		getIconInstance = signal4,
		setIconInstance = setIconInstance,
	}
end