local ProfilePlatformCommon = script:FindFirstAncestor("ProfilePlatformCommon")
local parent = ProfilePlatformCommon.Parent
local Signals = require(parent.Signals)

local signal, fn = Signals.createSignal(0)

local function notifyProfileRefresh()
	fn(os.clock())
end

return {
	notifyProfileRefresh = notifyProfileRefresh,
	getProfileRefreshSignal = signal,
}