local FriendsChat = script:FindFirstAncestor("FriendsChat")
local parent = FriendsChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ExpChatConversationListAdapter = require(script.Parent.Parent.ConversationList.ExpChatConversationListAdapter)

local function useNavigateBackOnConversationRemoval(p)
	local conversationId = p.conversationId
	local onBack = p.onBack

	local conversationStore = ExpChatConversationListAdapter.getConversationStore()
	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			return conversationStore.getConversation(conversationId, p) ~= nil
		end)
	end, { conversationStore, conversationId })
	local signalState = SignalsReact.useSignalState(computed)

	local ref = React.useRef(false)
	React.useEffect(function()
		ref.current = false
	end, { conversationId })
	React.useEffect(function()
		if signalState then
			ref.current = true
		elseif ref.current and onBack then
			ref.current = false
			onBack()
		end
	end, { signalState, onBack })
end

return useNavigateBackOnConversationRemoval