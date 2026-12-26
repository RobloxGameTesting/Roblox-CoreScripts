local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local useExternalChatMessageSender = require(AppChat.Hooks.useExternalChatMessageSender)

return Signals.createComputed(function()
	local signal, fn = Signals.createSignal(nil)
	local function setExternalChatMessageSender(externalChatMessageSender)
		fn(externalChatMessageSender)
	end

	return {
		getSender = signal,
		setSender = setExternalChatMessageSender,
		clearSender = function()
			fn(nil)
		end,
	}
end)