local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetMessageReactionsViewModelStore = require(AppChat.Stores.GetMessageReactionsViewModelStore)

local function useMessageReactionCounts(p: string)
	local reactionCounts = React.useMemo(function()
		return GetMessageReactionsViewModelStore(false).getReactionCounts(p)
	end, { p })
	SignalsReact.useSignalState(reactionCounts)

	return reactionCounts(false)
end

return useMessageReactionCounts