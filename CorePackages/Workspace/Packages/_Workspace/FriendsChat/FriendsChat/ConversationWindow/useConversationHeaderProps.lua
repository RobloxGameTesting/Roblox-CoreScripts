local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ExpChatConversationListAdapter = require(script.Parent.Parent.ConversationList.ExpChatConversationListAdapter)
local getFriendsChatHeaderProps = require(script.Parent.Parent.HeaderBar.getFriendsChatHeaderProps)

local function areSelectedHeaderFieldsEqual(a, b)
	if a == b then
		return true
	end
	if a == nil or b == nil then
		return false
	end
	return a.title == b.title
		and a.titleForViewer == b.titleForViewer
		and Cryo.List.equals(a.participants or {}, b.participants or {})
end

local function useConversationHeaderProps(data)
	local conversationId = data.conversationId
	local hasConversationId = data.hasConversationId
	local localUserId = data.localUserId

	local conversationStore = ExpChatConversationListAdapter.getConversationStore()
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if not hasConversationId then
				return nil
			end
			local conversation = conversationStore.getConversation(conversationId, p)
			if conversation == nil then
				return nil
			end
			return {
				title = conversation.title,
				titleForViewer = conversation.titleForViewer,
				participants = conversation.participants,
			}
		end, areSelectedHeaderFieldsEqual)
	end, { conversationStore, conversationId, hasConversationId })
	local signalState = SignalsReact.useSignalState(computed)

	return React.useMemo(function()
		if signalState == nil then
			return nil
		end
		return getFriendsChatHeaderProps(signalState, localUserId)
	end, { signalState, localUserId })
end

return useConversationHeaderProps