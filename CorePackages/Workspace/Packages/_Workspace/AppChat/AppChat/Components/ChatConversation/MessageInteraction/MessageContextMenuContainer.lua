local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local MessageContextMenu = require(script.Parent.MessageContextMenu)

local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)

local v = {
	messageId = "",
	conversationId = "",
	inputBoxRef = nil,
}

function MessageContextMenuContainer(p)
	local union = Cryo.Dictionary.union(v, p)

	local getConversationFromId = useGetConversationFromId(union.conversationId)
	local message

	if getConversationFromId and getConversationFromId.messages then
		message = getConversationFromId.messages:Get(union.messageId)
	end

	local localUserId = useLocalUserId()

	if message then
		local userOwnsMessage = message.senderTargetId == localUserId

		return React.createElement(
			MessageContextMenu,
			Cryo.Dictionary.union(union, {
				message = message,
				userOwnsMessage = userOwnsMessage,
			})
		)
	end

	return nil
end

return React.memo(MessageContextMenuContainer)