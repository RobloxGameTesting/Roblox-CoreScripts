local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local signal = Signal.new()

local function switchTab(a: string, b: string)
	signal:fire(a, b)
end

local function connect(callback)
	return signal:connect(callback)
end

return {
	switchTab = switchTab,
	connect = connect,
}