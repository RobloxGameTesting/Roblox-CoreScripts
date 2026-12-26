local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local GetExternalChatMessageSenderStore = require(parent.AppChat.GetExternalChatMessageSenderStore)
local ListRecipientsStatus = require(ShareSheet.Recipients.ListRecipientsStatus)
local Recipient = require(ShareSheet.Recipients.Recipient)
local getSelectableRecipients = require(ShareSheet.Recipients.getSelectableRecipients)
local ShareSheetConstants = require(ShareSheet.ShareSheetConstants)
local Types = require(ShareSheet.Types)

local function getCompactRecipients(recipients, selectableRecipients, selectedConversationIds, callback)
	local recipients2 = {}
	local idSet = {}
	for i = 1, math.min(#recipients, ShareSheetConstants.FIntShareSheetMaxConversations) do
		local recipient = recipients[i]
		table.insert(recipients2, recipient)
		idSet[recipient.id] = true
	end

	for _, selectableRecipient in selectableRecipients do
		if
			selectedConversationIds[selectableRecipient.id]
			and not idSet[selectableRecipient.id]
			and callback(selectableRecipient)
		then
			table.insert(recipients2, selectableRecipient)
			idSet[selectableRecipient.id] = true
		end
	end

	return recipients2
end

local function useShareSheetRecipientModel(data)
	local hasChatShare = data.chatShare ~= nil
	local current = data.listResult

	local ref = React.useRef(current)
	if data.isSending then
		current = ref.current
	else
		ref.current = current
	end
	local hasRecipients = #current.recipients > 0
	local isFailed = current.status == ListRecipientsStatus.Failed
	local isLoading = current.status == ListRecipientsStatus.Loading
	local isAvailable = data.chatShare ~= nil and data.chatShare.isAvailable
	local isActive = data.isOpen and isAvailable and hasRecipients
	local isGroupChatEnabled = if data.chatShare then data.chatShare.isGroupChatEnabled else false

	local recipients = current.recipients
	local eligibleRecipients = Recipient.useEligibleRecipients({
		recipients = recipients,
		isActive = isActive,
		isGroupChatEnabled = isGroupChatEnabled,
		maxCount = ShareSheetConstants.FIntShareSheetMaxConversations,
	})
	local searchResult = data.searchResult
	local selectableRecipients = getSelectableRecipients(recipients, data.pickedRecipients)
	local eligibleRecipients2 = Recipient.useEligibleRecipients({
		recipients = if searchResult then searchResult.recipients else recipients,
		isActive = isActive and data.isPeoplePickerDisplayed,
		isGroupChatEnabled = isGroupChatEnabled,
		maxCount = ShareSheetConstants.FIntShareSheetPeoplePickerMaxConversations,
	})
	local socialRowRecipients = {
		recipients = getCompactRecipients(
			eligibleRecipients.recipients,
			selectableRecipients,
			data.selectedConversationIds,
			function(p)
				return data.chatShare ~= nil and Recipient.canSend(data.chatShare, p)
			end
		),
		isLoading = eligibleRecipients.isLoading,
	}

	local peoplePickerRecipients = {
		recipients = if eligibleRecipients2.isLoading and not eligibleRecipients.isLoading and searchResult == nil
			then eligibleRecipients.recipients
			else eligibleRecipients2.recipients,
		isLoading = if searchResult
			then searchResult.status == ListRecipientsStatus.Loading or searchResult.status == ListRecipientsStatus.Ready and eligibleRecipients2.isLoading
			else not isFailed and eligibleRecipients2.isLoading,
	}

	local v = hasChatShare and isLoading

	return {
		socialRowRecipients = socialRowRecipients,
		isSocialRowLoading = isAvailable and v,
		peoplePickerRecipients = peoplePickerRecipients,
		peoplePickerListResult = data.searchResult or current,
		shouldShowSocialRow = isAvailable and (hasRecipients or v),
	}
end

return useShareSheetRecipientModel