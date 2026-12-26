local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local ChatConversationTelemetryEvents = require(script.Parent.ChatConversationTelemetryEvents)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local ConversationFacePile = require(AppChat.Components.Cells.ConversationFacePile)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local useGetUserFromId = require(AppChat.Hooks.useGetUserFromId)
local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local getOtherParticipants = require(AppChat.Conversations.getOtherParticipants)
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local trustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore.get()

local function ConversationTitleWithFacePile(props)
	local tokens = useTokens()
	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)
	local onActivated = React.useCallback(function()
		telemetry.emit(ChatConversationTelemetryEvents.ConversationInfoBtnClicked, {})
		props.navigateToChatDetails()
	end, { props.navigateToChatDetails, telemetry })

	local subtitleText

	local titleText = props.titleText
	local getConversationFromId = useGetConversationFromId(props.conversationId)
	local localUserId = useLocalUserId()

	local v = getConversationFromId
		and getConversationFromId.conversationType == Conversation.Type.ONE_TO_ONE_CONVERSATION

	local otherParticipant = if v then getOtherParticipants(getConversationFromId, localUserId)[1] else nil

	local getUserFromId = useGetUserFromId(otherParticipant)

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if otherParticipant ~= nil and otherParticipant ~= "" then
				return (trustedConnectionsStore.getIsTrustedConnection(otherParticipant).data(p))
			end
			return nil
		end)
	end, { otherParticipant })
	local signalState = SignalsReact.useSignalState(computed)

	if getUserFromId then
		titleText = getConversationFromId.title
		subtitleText = signalState and "" or `@{getUserFromId.name}`
	end

	local trustedConnectionIndicatorEnabled = if v then true else false
	return React.createElement(Foundation.View, { Size = UDim2.new(1, 0, 1, 0) }, {
		TitleContainer = React.createElement(Foundation.View, {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			cornerRadius = UDim.new(0, tokens.Radius.Medium),
		}, {
			ConversationFacePile = React.createElement(ConversationFacePile, {
				conversationId = props.conversationId,
				titleText = titleText,
				titleStyle = tokens.Typography.TitleLarge,
				onActivated = onActivated,
				subtitleText = subtitleText,
				trustedConnectionIndicatorEnabled = trustedConnectionIndicatorEnabled,
				shouldShowUnfilteredChatIndicator = if getConversationFromId ~= nil and getConversationFromId.moderationType == ConversationChannels.ModerationType.TrustedComms
					then true
					else nil,
			}),
		}),
	})
end

return ConversationTitleWithFacePile