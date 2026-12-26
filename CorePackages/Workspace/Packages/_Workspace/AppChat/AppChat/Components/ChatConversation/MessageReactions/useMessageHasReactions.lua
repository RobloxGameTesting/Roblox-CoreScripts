local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetMessageReactionsViewModelStore = require(AppChat.Stores.GetMessageReactionsViewModelStore)

local function useMessageHasReactions(p: string)
	local hasReactions = React.useMemo(function()
		return GetMessageReactionsViewModelStore(false).getHasReactions(p)
	end, { p })
	SignalsReact.useSignalState(hasReactions)

	return hasReactions(false)
end

return useMessageHasReactions