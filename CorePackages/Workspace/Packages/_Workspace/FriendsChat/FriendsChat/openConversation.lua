local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Promise = require(parent.Promise)
local fetchConversationDetailsToSignals = require(parent.AppChat.fetchConversationDetailsToSignals)
local GetConversationStore = require(parent.AppChat.GetConversationStore)
local GetFriendsChatNavigationStore = require(FriendsChat.Stores.GetFriendsChatNavigationStore)

local function openConversation(selectedConversationId: string)
	return fetchConversationDetailsToSignals(selectedConversationId):andThen(function(): boolean
		if GetConversationStore(false).getConversation(selectedConversationId, false) == nil then
			return false
		end

		GetFriendsChatNavigationStore(false).setSelectedConversationId(selectedConversationId)
		return true
	end, function()
		return false
	end)
end

return openConversation