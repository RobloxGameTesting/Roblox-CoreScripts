local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local ConversationRowView = require(script.Parent.ConversationRowView)
local useConversationRowBindingPresentation = require(script.Parent.useConversationRowBindingPresentation)
local useMarkedRowRef = require(script.Parent.useMarkedRowRef)

local function ConversationRowBindingHost(props)
	local conversationRowBindingPresentation = useConversationRowBindingPresentation({
		itemSignal = props.itemSignal,
	})
	local rowRef = useMarkedRowRef(props.itemSignal, conversationRowBindingPresentation.rowRef)
	local callback = React.useCallback(function(p)
		return props.itemSignal(p).hideDivider == true
	end, { props.itemSignal })
	local hideDivider = SignalsReact.useSignalState(callback)

	if not conversationRowBindingPresentation.hasConversation then
		return nil
	end

	return React.createElement(ConversationRowView, {
		itemSignal = props.itemSignal,
		entryHeight = conversationRowBindingPresentation.entryHeight,
		pagePaddingLeft = conversationRowBindingPresentation.pagePaddingLeft,
		pagePaddingRight = conversationRowBindingPresentation.pagePaddingRight,
		testId = conversationRowBindingPresentation.testId,
		locatorTitle = conversationRowBindingPresentation.locatorTitle,
		title = conversationRowBindingPresentation.title,
		subtitleText = conversationRowBindingPresentation.subtitleText,
		timestampText = conversationRowBindingPresentation.timestampText,
		showSubscriptionBadge = conversationRowBindingPresentation.showSubscriptionBadge,
		showUnread = conversationRowBindingPresentation.showUnread,
		showSquadButton = conversationRowBindingPresentation.showSquadButton,
		showTimestamp = conversationRowBindingPresentation.showTimestamp,
		squadLocation = conversationRowBindingPresentation.squadLocation,
		rowRef = rowRef or conversationRowBindingPresentation.rowRef,
		onRowActivated = conversationRowBindingPresentation.onRowActivated,
		onSquadActivated = conversationRowBindingPresentation.onSquadActivated,
		showBackground = conversationRowBindingPresentation.showBackground,
		debugCellValue = conversationRowBindingPresentation.debugCellValue,
		hideDivider = hideDivider,
	})
end

return React.memo(ConversationRowBindingHost)