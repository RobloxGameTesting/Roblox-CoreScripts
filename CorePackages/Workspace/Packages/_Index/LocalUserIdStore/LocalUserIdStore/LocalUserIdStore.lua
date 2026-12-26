local localUserIdStore = script:FindFirstAncestor("LocalUserIdStore")
local parent = localUserIdStore.Parent
local Signals = require(parent.Signals)

local signal, setCurrentUserId = Signals.createSignal("")

local function reset()
	setCurrentUserId("")
end

return {
	getCurrentUserId = signal,
	setCurrentUserId = setCurrentUserId,
	reset = reset,
}