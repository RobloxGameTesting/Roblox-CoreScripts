local UserLib = script:FindFirstAncestor("UserLib")
local parent = UserLib.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

return function()
	local sessionScopedSignal, setIsLocalUserUnder13 = createSessionScopedSignal(false)

	local function reset()
		setIsLocalUserUnder13(false)
	end

	return {
		getIsLocalUserUnder13 = sessionScopedSignal,
		setIsLocalUserUnder13 = setIsLocalUserUnder13,
		reset = reset,
	}
end