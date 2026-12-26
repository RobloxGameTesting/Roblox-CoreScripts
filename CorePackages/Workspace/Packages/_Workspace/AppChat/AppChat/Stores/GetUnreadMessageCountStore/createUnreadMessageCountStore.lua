local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local AppChatNetworking = require(parent.AppChatNetworking)

local function createUnreadMessageCountStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(0)

	local function receivedConversationMetadata(p)
		if p and p.global_unread_message_count then
			fn(p.global_unread_message_count)
		end
	end

	local function reset()
		fn(0)
	end

	return {
		getUnreadMessageCount = sessionScopedSignal,
		receivedConversationMetadata = receivedConversationMetadata,
		reset = reset,
	}
end

return createUnreadMessageCountStore