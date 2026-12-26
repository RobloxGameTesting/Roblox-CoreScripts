local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local GetConversationListStore = require(parent.AppChat.GetConversationListStore)
local Signals = require(parent.Signals)
local fetchConversationListPageToSignals = require(parent.AppChat.fetchConversationListPageToSignals)
local ListRecipientsStatus = require(ShareSheet.Recipients.ListRecipientsStatus)
local Recipient = require(ShareSheet.Recipients.Recipient)
local Types = require(ShareSheet.Types)

local function createChatInboxRecipientList()
	local conversationListStore = GetConversationListStore(false)

	local recipients = {}

	local computed = Signals.createComputed(function(p)
		local conversations = conversationListStore.getConversations(p)
		local recipients2 = table.create(#conversations)
		local recipientsByConversation = {}
		for k, conversation in conversations do
			local recipient = recipients[conversation] or Recipient.fromConversation(conversation)
			recipientsByConversation[conversation] = recipient
			recipients2[k] = recipient
		end
		recipients = recipientsByConversation
		return recipients2
	end)

	local computed2 = Signals.createComputed(function(p)
		local recipients = computed(p)
		local listStatus = conversationListStore.getListStatus(p)
		local isFetchingConversations = listStatus.isFetchingConversations == true
		return {
			recipients = recipients,
			status = if listStatus.error ~= nil
				then ListRecipientsStatus.Failed
				elseif #recipients == 0 and (isFetchingConversations or listStatus.hasFetchedInitialPage ~= true)
				then ListRecipientsStatus.Loading
				else ListRecipientsStatus.Ready,
			nextPageToken = if listStatus.oldestConversationIsFetched ~= true then listStatus.nextCursor else nil,
			isFetchingNextPage = isFetchingConversations,
		}
	end)

	return {
		getResult = computed2,
		refresh = function()
			fetchConversationListPageToSignals()
		end,
		loadMore = function(cursor: string)
			if computed2(false).nextPageToken == cursor then
				fetchConversationListPageToSignals({ cursor = cursor })
			end
		end,
	}
end

return createChatInboxRecipientList