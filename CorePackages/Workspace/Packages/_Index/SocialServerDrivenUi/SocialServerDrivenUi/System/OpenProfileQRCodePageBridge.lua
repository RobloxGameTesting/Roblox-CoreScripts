local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local signal = Signal.new()

local function requestOpen(p)
	signal:fire(p)
end

local function subscribe(callback)
	return signal:connect(callback)
end

return {
	requestOpen = requestOpen,
	subscribe = subscribe,
}