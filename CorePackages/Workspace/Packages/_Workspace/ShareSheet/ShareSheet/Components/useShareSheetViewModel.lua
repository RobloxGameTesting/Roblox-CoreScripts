local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local Array = require(parent.LuauPolyfill).Array
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetUniversalShareSheetStore = require(ShareSheet.Stores.GetUniversalShareSheetStore)
local GetExternalChatMessageSenderStore = require(parent.AppChat.GetExternalChatMessageSenderStore)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies
local Recipient = require(ShareSheet.Recipients.Recipient)
local RecipientSource = require(ShareSheet.Recipients.RecipientSource)
local useRecipientList = require(ShareSheet.Recipients.useRecipientList)
local getSelectableRecipients = require(ShareSheet.Recipients.getSelectableRecipients)
local useRecipientSearch = require(ShareSheet.Recipients.useRecipientSearch)
local usePeoplePickerSearch = require(script.Parent.PeoplePicker.usePeoplePickerSearch)
local ShareSheetTelemetry = require(ShareSheet.telemetry.ShareSheetTelemetry)
local ShareSheetView = require(script.Parent.ShareSheetView)
local usePeoplePickerViewModel = require(script.Parent.PeoplePicker.usePeoplePickerViewModel)
local useShareSheetRecipientModel = require(script.Parent.useShareSheetRecipientModel)
local useShareSheetSelection = require(script.Parent.useShareSheetSelection)
local useShareSheetSend = require(script.Parent.useShareSheetSend)

local function useShareSheetViewModel(data)
	local universalShareSheetStore = GetUniversalShareSheetStore()
	local isPeoplePickerDisplayed = SignalsReact.useSignalState(universalShareSheetStore.getIsPeoplePickerDisplayed)
	local chatShare = SignalsReact.useSignalState(GetExternalChatMessageSenderStore().getSender)

	local listResult, v = useRecipientList(
		data.recipientSource or RecipientSource.DefaultRecipientSource,
		chatShare ~= nil
	)

	local search = usePeoplePickerSearch()
	local recipientSearch = useRecipientSearch(v, search.debouncedQuery)

	local pickedRecipients, setPickedRecipients = React.useState({})
	local selectableRecipients = React.useMemo(function()
		return getSelectableRecipients(listResult.recipients, pickedRecipients)
	end, { listResult.recipients, pickedRecipients })
	local shareSheetSelection = useShareSheetSelection()
	local selectedConversationIds = shareSheetSelection.selectedConversationIds
	local shareSheetSend = useShareSheetSend({
		chatShare = chatShare,
		context = data.context,
		recipients = selectableRecipients,
		recipientSource = data.recipientSource,
		formatSuccessSnackbarText = data.formatSuccessSnackbarText,
		onCloseWithReason = data.onCloseWithReason,
		onSendActivated = shareSheetSelection.onSendActivated,
		onShareSendResultSnackbar = data.onShareSendResultSnackbar,
		selectedConversationIds = selectedConversationIds,
		telemetryId = data.telemetryId,
		url = data.url,
	})
	local shareSheetRecipientModel = useShareSheetRecipientModel({
		listResult = listResult,
		chatShare = chatShare,
		isOpen = data.isOpen == true,
		isPeoplePickerDisplayed = isPeoplePickerDisplayed,
		isSending = shareSheetSend.isSending,
		searchResult = recipientSearch.result,
		pickedRecipients = pickedRecipients,
		selectedConversationIds = selectedConversationIds,
	})
	local localization = useLocalization({
		messagePlaceholder = "Feature.UniversalShareSheet.InputPlaceholder.ShareMessage",
		send = "CommonUI.Features.Action.Send",
		share = "Feature.SocialShare.Action.Share",
	})

	local onComposerFocused = React.useCallback(function()
		ShareSheetTelemetry.logInteraction({
			context = data.context,
			recipientSource = data.recipientSource,
			telemetryId = data.telemetryId or "",
			interactionType = ShareSheetTelemetry.InteractionType.CustomMessageComposerFocused,
		})
	end, { data.context, data.recipientSource, data.telemetryId })
	local onConversationActivated = React.useCallback(
		function(requestedConversationId: string)
			if shareSheetSend.isSending then
				return
			end
			local interactionType = selectedConversationIds[requestedConversationId] and "conversationDeselected"
				or "conversationSelected"

			ShareSheetTelemetry.logInteraction({
				context = data.context,
				telemetryId = data.telemetryId or "",
				interactionType = interactionType,
				recipientSource = data.recipientSource,
				requestedConversationId = requestedConversationId,
			})
			local function hasId(p): boolean
				return p.id == requestedConversationId
			end
			local v = Array.find(shareSheetRecipientModel.peoplePickerRecipients.recipients, hasId)
				or Array.find(shareSheetRecipientModel.socialRowRecipients.recipients, hasId)
			if v then
				setPickedRecipients(function(p)
					return if Array.find(p, hasId) then p else Array.concat(p, { v })
				end)
			end
			shareSheetSelection.onConversationActivated(requestedConversationId)
		end,
		{
			data.context,
			data.recipientSource,
			data.telemetryId,
			selectedConversationIds,
			shareSheetSelection.onConversationActivated,
			shareSheetSend.isSending,
			shareSheetRecipientModel.socialRowRecipients,
			shareSheetRecipientModel.peoplePickerRecipients,
		}
	)
	local onMoreActivated = React.useCallback(function()
		universalShareSheetStore.setIsPeoplePickerDisplayed(true)
	end, { universalShareSheetStore })
	local onBack = React.useCallback(function()
		universalShareSheetStore.setIsPeoplePickerDisplayed(false)
	end, { universalShareSheetStore })
	local peoplePickerRecipients = shareSheetRecipientModel.peoplePickerRecipients
	local peoplePickerViewModel = usePeoplePickerViewModel({
		filterQuery = recipientSearch.filterQuery,
		recipients = peoplePickerRecipients.recipients,
		isEligibilityLoading = peoplePickerRecipients.isLoading,
		isPeoplePickerDisplayed = isPeoplePickerDisplayed,
		loadMore = recipientSearch.pageList.loadMore,
		listResult = shareSheetRecipientModel.peoplePickerListResult,
		search = search,
		onBack = onBack,
		onConversationActivated = onConversationActivated,
		selectedConversationIds = selectedConversationIds,
	})

	local eligible = getAppFeaturePolicies().getEligibleForExternalContentSharing()

	return {
		canShareLink = eligible,
		socialRowRecipients = shareSheetRecipientModel.socialRowRecipients,
		context = data.context,
		isOpen = data.isOpen == true,
		isPeoplePickerDisplayed = isPeoplePickerDisplayed,
		isSending = shareSheetSend.isSending,
		isSocialRowLoading = shareSheetRecipientModel.isSocialRowLoading,
		messagePlaceholder = data.messagePlaceholder or localization.messagePlaceholder,
		onComposerFocused = onComposerFocused,
		onCloseWithReason = data.onCloseWithReason,
		onConversationActivated = onConversationActivated,
		onMoreActivated = onMoreActivated,
		onSendActivated = shareSheetSend.onSendActivated,
		peoplePicker = peoplePickerViewModel.viewModel,
		recipientSource = data.recipientSource,
		selectedConversationIds = selectedConversationIds,
		sendLabel = localization.send,
		shareLabel = localization.share,
		telemetryId = data.telemetryId,
		shouldShowSocialRow = shareSheetRecipientModel.shouldShowSocialRow,
		url = data.url,
	}
end

return useShareSheetViewModel