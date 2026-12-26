local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local Signal = require(parent.AppCommonLib).Signal

local MessageFtuxTooltipVariant = require(script.Parent.MessageFtuxTooltipVariant)

local MessageFtuxTooltipDismissSignal = { dismissed = Signal.new() }

function MessageFtuxTooltipDismissSignal.dismiss(p)
	MessageFtuxTooltipDismissSignal.dismissed:fire(p)
end

return MessageFtuxTooltipDismissSignal