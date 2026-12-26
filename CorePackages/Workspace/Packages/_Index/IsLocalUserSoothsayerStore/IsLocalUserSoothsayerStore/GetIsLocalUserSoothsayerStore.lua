local IsLocalUserSoothsayerStore = script:FindFirstAncestor("IsLocalUserSoothsayerStore")
local parent = IsLocalUserSoothsayerStore.Parent

local Signals = require(parent.Signals)
local SignalsUtils = require(parent.SignalsUtils)

return Signals.createComputed(function()
	local sessionScopedSignal, fn = SignalsUtils.createSessionScopedSignal(false)

	local function setIsLocalUserSoothsayer(isLocalUserSoothsayer: boolean)
		fn(isLocalUserSoothsayer)
	end

	local function reset()
		fn(false)
	end

	return {
		getIsLocalUserSoothsayer = sessionScopedSignal,
		setIsLocalUserSoothsayer = setIsLocalUserSoothsayer,
		reset = reset,
	}
end)