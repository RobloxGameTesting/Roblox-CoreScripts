local HttpService = game:GetService("HttpService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SharedFlags = require(parent.SharedFlags)
local Constants = require(AppChat.Constants)
local GetOverlayStore = require(AppChat.Stores.GetOverlayStore)
local OverlayTypes = require(AppChat.Stores.GetOverlayStore.OverlayTypes)
local Logger = require(AppChat.Logger)
local fetchLatestConversationDetails = require(AppChat.Conversations.Thunks.fetchLatestConversationDetails)
local shouldShowOSAForConversation = require(AppChat.Utils.shouldShowOSAForConversation)
local shouldShowU13ChatOptInForConversation = require(AppChat.Utils.shouldShowU13ChatOptInForConversation)
local RemovedConversation = require(AppChat.Conversations.Actions.RemovedConversation)
local ReceivedConversation = require(AppChat.Conversations.Actions.ReceivedConversation)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local Conversation = require(AppChat.Models.Conversation)
local ConversationRoduxSeed = require(AppChat.Utils.ConversationRoduxSeed)
local isFriendsPlaceholderConversation = ConversationRoduxSeed.isFriendsPlaceholderConversation

local FFlagAppChatShowOSAOnPageEntry = SharedFlags.FFlagAppChatShowOSAOnPageEntry
local FFlagAppChatRefreshHistoryOnPush = SharedFlags.FFlagAppChatRefreshHistoryOnPush

local function evaluateAndShowGate(data, p, callback)
	local conversationId = data.conversationId
	local dispatch = data.dispatch

	local fn = if FFlagAppChatRefreshHistoryOnPush and callback
		then function()
			data.onAccepted()
			callback()
		end
		else data.onAccepted
	local onDeclined = data.onDeclined

	local card
	local v = shouldShowU13ChatOptInForConversation(p)
	if v and data.requireMultiUserForU13 then
		v = p and p.conversationType == Conversation.Type.MULTI_USER_CONVERSATION
	end
	if v then
		card = Constants.OptInVariant.ChatOptInInfoCard
	elseif shouldShowOSAForConversation(p) then
		card = Constants.OptInVariant.OsaContextCard
	end

	if not card then
		fn()
		return
	end

	local overlayStore = GetOverlayStore(false)
	Logger:debug("[OSA Gate] Showing overlay variant={} for conversation {}", card, conversationId)
	overlayStore.showOverlay(OverlayTypes.GroupOSADialog, {
		conversationId = conversationId,
		impressionId = HttpService:GenerateGUID(false),
		modalVariant = card,
		onJoin = function()
			overlayStore.dismissOverlay()
			fn()
		end,
		onDecline = function()
			if conversationId and p and p.conversationType == Conversation.Type.MULTI_USER_CONVERSATION then
				dispatch(RemovedConversation(conversationId))
			end
			overlayStore.dismissOverlay()
			if onDeclined then
				onDeclined()
			end
		end,
		onClose = function()
			if onDeclined then
				onDeclined()
			end
		end,
	})
end

local function getConversationFromStore(dispatch, conversationId: string) -- 2 equivalent calls inferred from this helper
	local conversation
	dispatch(function(object)
		conversation = object:getState().ChatAppReducer.Conversations[conversationId]
	end)
	return conversation
end

local function seedConversationFromSignals(dispatch, conversationId: string) -- 1 equivalent call inferred from this helper
	local conversation = GetConversationStore(false).getConversation(conversationId, false)
	if conversation == nil then
		return nil
	end

	local storeConversationForRodux = ConversationRoduxSeed.normalizeStoreConversationForRodux(conversation)
	dispatch(ReceivedConversation(storeConversationForRodux))
	return storeConversationForRodux
end

return function(data)
	local conversationId = data.conversationId
	local dispatch = data.dispatch
	local onAccepted = data.onAccepted

	if not FFlagAppChatShowOSAOnPageEntry then
		onAccepted()
		return
	end

	if not conversationId or conversationId == "" then
		onAccepted()
		return
	end
	local conversation = getConversationFromStore(dispatch, conversationId) -- inferred equivalent call
	if conversation == nil then
		conversation = seedConversationFromSignals(dispatch, conversationId) -- inferred equivalent call
	end
	local friendsPlaceholderConversation = isFriendsPlaceholderConversation(conversationId, conversation)

	if friendsPlaceholderConversation then
		evaluateAndShowGate(data, conversation)
		return
	end

	dispatch(fetchLatestConversationDetails(conversationId))
		:andThen(function(p)
			evaluateAndShowGate(
				data,
				getConversationFromStore(dispatch, conversationId), -- inferred equivalent call
				if FFlagAppChatRefreshHistoryOnPush and p then data.afterAcceptedWithDetails else nil
			)
		end)
		:catch(function(err)
			Logger:warning("[OSA Gate] Error fetching conversation details for {}: {}", conversationId, tostring(err))
			if data.onError then
				data.onError(err)
			end
		end)
end