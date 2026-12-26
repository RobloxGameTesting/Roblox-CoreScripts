local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local GetExternalChatMessageSenderStore = require(parent.AppChat.GetExternalChatMessageSenderStore)
local InExperienceLocales = require(parent.InExperienceLocales)
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext
local Recipient = require(ShareSheet.Recipients.Recipient)
local RecipientSource = require(ShareSheet.Recipients.RecipientSource)
local ShareSheetTelemetry = require(ShareSheet.telemetry.ShareSheetTelemetry)

local function formatLocalizedSnackbarTitle(
	localizationRoact,
	flag: boolean,
	len: number,
	list,
	formatSuccessSnackbarText
)
	if not flag then
		return localizationRoact:Format(
			len == 1 and "Feature.UniversalShareSheet.Response.NotSharedMessage"
				or "Feature.UniversalShareSheet.Response.NotSharedMultipleMessages"
		)
	elseif formatSuccessSnackbarText == nil then
		return localizationRoact:Format(
			len == 1 and "Feature.UniversalShareSheet.Response.SharedMessage"
				or "Feature.UniversalShareSheet.Response.SharedMultipleMessages"
		)
	end

	local result = formatSuccessSnackbarText(list)
	local v = #list - 1
	if v <= 0 then
		return result
	end
	return (localizationRoact:Format(
		v == 1 and "Feature.UniversalShareSheet.Response.SharedCustomMessage"
			or "Feature.UniversalShareSheet.SharedCustomMultipleMessages",
		{ CUSTOM_MESSAGE = result, N = v }
	))
end

local function useShareSheetSend(data)
	local isSending, setIsSending = React.useState(false)
	local ref = React.useRef(false)
	local localizationRoact = React.useContext(LocalizationRoactContext)

	local onSendActivated = React.useCallback(
		function(text: string)
			if ref.current then
				return
			end

			local hasCustomMessage = string.find(text, "%S") ~= nil
			if hasCustomMessage then
				ShareSheetTelemetry.logInteraction({
					context = data.context,
					recipientSource = data.recipientSource,
					telemetryId = data.telemetryId or "",
					interactionType = ShareSheetTelemetry.InteractionType.CustomMessageSubmitted,
				})
			end

			local recipients = {}
			if data.chatShare ~= nil then
				for _, recipient in data.recipients do
					if data.selectedConversationIds[recipient.id] and Recipient.canSend(data.chatShare, recipient) then
						table.insert(recipients, recipient)
					end
				end
			end
			local len = #recipients
			local chatShare = data.chatShare
			if chatShare == nil or len == 0 then
				data.onSendActivated()
				return
			end

			ref.current = true
			setIsSending(true)

			local flag = false
			local flag2 = false
			local flag3 = false
			local list = {}
			local v = if text == "" then data.url else `{data.url} {text}`
			local function finishSending()
				ref.current = false
				setIsSending(false)

				if not flag2 and not flag3 then
					return
				end

				if data.onShareSendResultSnackbar then
					local navigateToChat = chatShare.navigateToChat
					local conversationId = if len == 1 and #list == 1 then list[1].conversationId else nil

					data.onShareSendResultSnackbar({
						action = if flag3 and navigateToChat
							then {
								onActivated = function()
									ShareSheetTelemetry.logInteraction({
										context = data.context,
										recipientSource = data.recipientSource,
										telemetryId = data.telemetryId or "",
										interactionType = ShareSheetTelemetry.InteractionType.ViewMessage,
										requestedConversationId = if len == 1 then recipients[1].id else nil,

										resolvedConversationId = conversationId,
										viewDestination = if conversationId
											then ShareSheetTelemetry.ViewDestination.Conversation
											else ShareSheetTelemetry.ViewDestination.ChatLanding,
									})
									navigateToChat(conversationId)
								end,
								text = localizationRoact:Format("CommonUI.Messages.Action.View"),
							}
							else nil,

						title = formatLocalizedSnackbarTitle(
							localizationRoact,
							flag3,
							len,
							list,
							data.formatSuccessSnackbarText
						),
					})
				end
				if flag3 then
					data.onSendActivated()
					data.onCloseWithReason(ShareSheetTelemetry.CloseReason.SendSuccess)
				end
			end

			local function send(key: number)
				local recipient = recipients[key]
				local fn = ShareSheetTelemetry.startMessageSendResult({
					context = data.context,
					recipientSource = data.recipientSource,
					telemetryId = data.telemetryId or "",
					requestedConversationId = recipient.id,
					hasCustomMessage = hasCustomMessage,
				})
				return Recipient.send(chatShare, recipient, v)
					:catch(function()
						return { status = "failure" }
					end)
					:andThen(function(p)
						fn(p)
						if p.status == "success" and p.conversationId then
							flag3 = true
							table.insert(list, {
								conversationId = p.conversationId,
								displayName = Recipient.getName(recipient, false),
							})
						elseif p.status == "failure" then
							flag2 = true
						elseif p.status == "declined" then
							flag = true
						end
					end)
			end

			local result = send(1)
			for i = 2, len do
				result = result:andThen(function()
					if not flag then
						return send(i)
					end
				end)
			end
			result:andThen(finishSending)
		end,
		{
			data.chatShare,
			data.context,
			data.formatSuccessSnackbarText,
			data.onCloseWithReason,
			data.onSendActivated,
			data.onShareSendResultSnackbar,
			data.recipients,
			data.recipientSource,
			data.selectedConversationIds,
			data.telemetryId,
			data.url,
			localizationRoact,
		}
	)

	return {
		isSending = isSending,
		onSendActivated = onSendActivated,
	}
end

return useShareSheetSend