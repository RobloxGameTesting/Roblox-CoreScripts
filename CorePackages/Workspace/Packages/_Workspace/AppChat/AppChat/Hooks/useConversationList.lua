local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GetConversationListStore = require(AppChat.Stores.GetConversationListStore)

local v = {
	oldestConversationIsFetched = false,
	isFetchingConversations = false,
}

local function useConversationList(flag: boolean?)
	local conversationListStore = GetConversationListStore(false)
	local flag2 = flag ~= false

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if not flag2 then
				return {}
			end

			return conversationListStore.getConversations(p)
		end)
	end, { conversationListStore, flag2 })

	local computed2 = React.useMemo(function()
		return Signals.createComputed(function(p)
			if not flag2 then
				return v
			end

			return conversationListStore.getListStatus(p)
		end)
	end, { conversationListStore, flag2 })

	local items = SignalsReact.useSignalState(computed)
	local listStatus = SignalsReact.useSignalState(computed2)

	return {
		items = items,
		listStatus = listStatus,
	}
end

return useConversationList