local HttpService = game:GetService("HttpService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useNavigation = require(parent.Navigation).useNavigation

local Constants = require(AppChat.Constants)
local Conversation = require(AppChat.Models.Conversation)
local EnumScreens = require(AppChat.EnumScreens)
local GetOverlayStore = require(AppChat.Stores.GetOverlayStore)
local OverlayTypes = require(AppChat.Stores.GetOverlayStore.OverlayTypes)
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local getConversationConsentUpdate = require(script.Parent.getConversationConsentUpdate)

local FFlagAppChatEnableU13ChatOptIn = require(parent.SharedFlags).FFlagAppChatEnableU13ChatOptIn

local FFlagFriendsChatEnableConversationConsent = require(parent.SharedFlags).FFlagFriendsChatEnableConversationConsent
local normalizeConversationForTelemetry = require(script.Parent.normalizeConversationForTelemetry)

local function deriveModalVariant(shouldShowU13ChatOptIn: boolean, shouldShowOSA: boolean) -- 1 equivalent call inferred from this helper
	if shouldShowU13ChatOptIn then
		return Constants.OptInVariant.ChatOptInInfoCard
	elseif shouldShowOSA then
		return Constants.OptInVariant.OsaContextCard
	end
	return nil
end

local function deriveSquadModalVariant(
	shouldShowOSA: boolean,
	shouldShowU13ChatOptIn: boolean,
	conversationType: string?
) -- 1 equivalent call inferred from this helper
	if shouldShowOSA then
		return Constants.OptInVariant.OsaContextCard
	end

	if
		FFlagAppChatEnableU13ChatOptIn
		and shouldShowU13ChatOptIn
		and conversationType == Conversation.Type.MULTI_USER_CONVERSATION
	then
		return Constants.OptInVariant.ChatOptInInfoCard
	end
	return nil
end

local function showOsaOverlay(
	conversationId: string,
	impressionId: string?,
	modalVariant: string?,
	conversationType: string?,
	callback,
	dispatch,
	navigation
)
	local overlayStore = GetOverlayStore(false)

	overlayStore.showOverlay(OverlayTypes.GroupOSADialog, {
		conversationId = conversationId,
		impressionId = impressionId,
		modalVariant = modalVariant,
		onJoin = function()
			if FFlagFriendsChatEnableConversationConsent then
				local conversationConsentUpdate = getConversationConsentUpdate(modalVariant)
				if conversationConsentUpdate then
					local conversation = GetConversationStore(false).getConversation(conversationId, false)
					if conversation then
						GetConversationStore(false).upsertConversation(
							Cryo.Dictionary.join(conversation, {
								[conversationConsentUpdate.field] = conversationConsentUpdate.value,
							}),
							false
						)
					end
				end
			end
			overlayStore.dismissOverlay()
			if callback then
				callback(conversationId)
			else
				navigation.navigate(EnumScreens.ChatConversation, {
					conversationId = conversationId,
					isNavigatedFromGroupOSAJoin = true,
				})
			end
		end,
		onDecline = function()
			if conversationId and conversationType == Conversation.Type.MULTI_USER_CONVERSATION then
				GetConversationStore(false).removeConversation(conversationId)
				dispatch(RemovedConversation(conversationId))
			end
			overlayStore.dismissOverlay()
		end,
	})
end

local function activateConversation(data, conversationStore, dispatch, navigation, current)
	if not data.hasConversation then
		return
	end

	local conversationId = data.conversationId
	local conversation = conversationStore.getConversation(conversationId, false)
	if conversation == nil then
		return
	end

	local guid

	local modalVariant = deriveModalVariant(data.shouldShowU13ChatOptIn, data.shouldShowOSA) -- inferred equivalent call
	if modalVariant then
		guid = HttpService:GenerateGUID(false)
		showOsaOverlay(
			conversationId,
			guid,
			modalVariant,
			data.conversationType,
			if data.onActivated then function(p: string)
				local conversation = conversationStore.getConversation(p, false)
				if conversation then
					data.onActivated(conversation)
				end
			end else nil,
			dispatch,
			navigation
		)
	elseif data.onActivated then
		data.onActivated(conversation)
	end

	if data.fireClickEvent then
		data.fireClickEvent(normalizeConversationForTelemetry(conversation), current, guid)
	end
end

local function activateSquad(data, p: string, flag: boolean, dispatch, navigation)
	local conversationId = if flag then data.conversationId else p
	if not data.hasConversation then
		if data.onSquadJoinButtonActivated then
			data.onSquadJoinButtonActivated(conversationId)
		end
		return
	end

	local squadModalVariant = deriveSquadModalVariant( -- inferred equivalent call
		data.shouldShowOSA,
		data.shouldShowU13ChatOptIn,
		data.conversationType
	)
	if squadModalVariant then
		local guid = HttpService:GenerateGUID(false)
		showOsaOverlay(
			conversationId,
			guid,
			squadModalVariant,
			data.conversationType,
			data.onSquadJoinButtonActivated,
			dispatch,
			navigation
		)
		return
	end

	if data.onSquadJoinButtonActivated then
		data.onSquadJoinButtonActivated(conversationId)
	end
end

local function useConversationRowActivation(data)
	local getCurrentOptions = data.getCurrentOptions
	local conversationId = data.conversationId
	local hasConversation = data.hasConversation
	local shouldShowOSA = data.shouldShowOSA
	local shouldShowU13ChatOptIn = data.shouldShowU13ChatOptIn
	local conversationType = data.conversationType
	local onActivated = data.onActivated
	local onSquadJoinButtonActivated = data.onSquadJoinButtonActivated
	local fireClickEvent = data.fireClickEvent
	local telemetry = data.telemetry
	local ref = React.useRef(telemetry)
	ref.current = telemetry

	local navigation = useNavigation()
	local dispatch = useDispatch()
	local conversationStore = GetConversationStore(false)

	local onActivated2 = React.useCallback(
		function()
			activateConversation({
				conversationId = conversationId,
				hasConversation = hasConversation,
				shouldShowOSA = shouldShowOSA,
				shouldShowU13ChatOptIn = shouldShowU13ChatOptIn,
				conversationType = conversationType,
				onActivated = onActivated,
				fireClickEvent = fireClickEvent,
			}, conversationStore, dispatch, navigation, ref.current)
		end,
		{
			hasConversation,
			conversationId,
			conversationType,
			shouldShowOSA,
			shouldShowU13ChatOptIn,
			onActivated,
			fireClickEvent,
			dispatch,
			navigation,
			conversationStore,
		}
	)

	local onSquadActivated = React.useCallback(
		function(p: string)
			activateSquad({
				conversationId = conversationId,
				hasConversation = hasConversation,
				shouldShowOSA = shouldShowOSA,
				shouldShowU13ChatOptIn = shouldShowU13ChatOptIn,
				conversationType = conversationType,
				onSquadJoinButtonActivated = onSquadJoinButtonActivated,
			}, p, false, dispatch, navigation)
		end,
		{
			hasConversation,
			conversationId,
			conversationType,
			shouldShowOSA,
			shouldShowU13ChatOptIn,
			onSquadJoinButtonActivated,
			dispatch,
			navigation,
			conversationStore.getConversation,
		}
	)

	local onActivated3 = React.useCallback(
		function()
			if getCurrentOptions == nil then
				return
			end
			activateConversation(getCurrentOptions(), conversationStore, dispatch, navigation, ref.current)
		end,
		{
			dispatch,
			navigation,
			conversationStore,
			getCurrentOptions,
		}
	)

	local onSquadActivated2 = React.useCallback(
		function(p: string)
			if getCurrentOptions == nil then
				return
			end
			activateSquad(getCurrentOptions(), p, true, dispatch, navigation)
		end,
		{
			dispatch,
			navigation,
			getCurrentOptions,
		}
	)

	if getCurrentOptions ~= nil then
		return {
			onActivated = onActivated3,
			onSquadActivated = onSquadActivated2,
		}
	end

	return {
		onActivated = onActivated2,
		onSquadActivated = onSquadActivated,
	}
end

return useConversationRowActivation