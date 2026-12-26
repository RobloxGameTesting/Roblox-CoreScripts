local AppChat = script:FindFirstAncestor("AppChat")

local Messages = script.Parent.Messages
local getOlderMessages = require(Messages.NetworkRequests.getOlderMessages)
local markConversationAsRead = require(Messages.NetworkRequests.markConversationAsRead)
local sendTextMessage = require(Messages.Thunks.sendTextMessage)
local getRemainingOlderMessages = require(Messages.Thunks.getRemainingOlderMessages)
local updateTypingStatus = require(Messages.NetworkRequests.updateTypingStatus)
local createFriendConversation = require(AppChat.Conversations.Thunks.createFriendConversation)
local SendGameLinkMessage = require(AppChat.Conversations.Thunks.SendGameLinkMessage)

return function(callback)
	local function fn(p, p2, p3, _)
		return callback(getOlderMessages(p, p2, p3))
	end

	return {
		getOlderMessages = function(p, _)
			return callback(getRemainingOlderMessages(fn, p))
		end,
		sendMessage = function(p, p2, p3)
			return callback(sendTextMessage(p, p2, p3))
		end,
		sendGameLinkChatMessage = function(a, b)
			return callback(SendGameLinkMessage(a, b))
		end,
		createFriendConversation = function(a, b)
			return callback(createFriendConversation(a, b))
		end,
		markConversationAsRead = function(p)
			callback(markConversationAsRead(p))
		end,
		postTypingStatus = function(p, _)
			return callback(updateTypingStatus(p))
		end,
	}
end