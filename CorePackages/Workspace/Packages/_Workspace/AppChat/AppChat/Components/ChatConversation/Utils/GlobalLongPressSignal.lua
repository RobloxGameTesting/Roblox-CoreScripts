local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signal = require(parent.AppCommonLib).Signal

local signal = Signal.new()

return {
	dismissed = signal,
	dismiss = function()
		signal:fire()
	end,
}