local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local function createMessageReactionsSheetStore()
	local signal, fn = Signals.createSignal(nil)

	local function openSheet(conversationId: string, messageId: string)
		fn({
			conversationId = conversationId,
			messageId = messageId,
		})
	end

	local function closeSheet()
		fn(nil)
	end

	return {
		getOpenSheet = signal,
		openSheet = openSheet,
		closeSheet = closeSheet,
	}
end

return createMessageReactionsSheetStore