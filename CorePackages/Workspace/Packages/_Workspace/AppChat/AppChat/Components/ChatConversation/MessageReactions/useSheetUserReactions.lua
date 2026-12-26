local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local ReactionsUserList = require(parent.ReactionsUserList)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GetEmojiSetsStore = require(AppChat.Stores.GetEmojiSetsStore)
local GetMessageReactionsViewModelStore = require(AppChat.Stores.GetMessageReactionsViewModelStore)
local toSheetUserReactions = require(script.Parent.toSheetUserReactions)

local function useSheetUserReactions(p: string)
	local computed = React.useMemo(function()
		local messageReactionsViewModelStore = GetMessageReactionsViewModelStore(false)
		local displayReactions = messageReactionsViewModelStore.getDisplayReactions(p)
		local reactionCounts = messageReactionsViewModelStore.getReactionCounts(p)
		return Signals.createComputed(function(p)
			local emojiSetsStore = GetEmojiSetsStore(p)
			return toSheetUserReactions(
				displayReactions(p),
				reactionCounts(p) or {},
				function(p2: string)
					return emojiSetsStore.getReactionType(p2, p)
				end
			)
		end)
	end, { p })

	local signalState = SignalsReact.useSignalState(computed)
	return signalState
end

return useSheetUserReactions