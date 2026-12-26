local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local Conversation = require(AppChat.Models.Conversation)
local ConversationChannels = require(AppChat.Models.ConversationChannels)
local createConversation = require(AppChat.Conversations.Thunks.createConversation)
local createFriendConversation = require(AppChat.Conversations.Thunks.createFriendConversation)
local ModerationType = require(AppChat.Models.ConversationChannels).ModerationType
local expandToGroupConversation = require(AppChat.Conversations.Thunks.expandToGroupConversation)
local fetchLatestConversationDetails = require(AppChat.Conversations.Thunks.fetchLatestConversationDetails)
local getConversationTitle = require(AppChat.Conversations.getConversationTitle)
local NavigateIntoSquadLobby = require(AppChat.Conversations.Thunks.NavigateIntoSquadLobby)
local useGetConversationFromId = require(AppChat.Hooks.useGetConversationFromId)
local useGetConversationHasGroupUpFromId = require(AppChat.Hooks.useGetConversationHasGroupUpFromId)
local useIsUserPending = require(AppChat.Hooks.useIsUserPending)
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local useIsChatUserMessagesEnabled = require(AppChat.Hooks.useIsChatUserMessagesEnabled)
local useChatSettingsRetrievalStatus = require(AppChat.Hooks.useChatSettingsRetrievalStatus)
local FFlagReadAppChatFetchingVariable = require(parent.SharedFlags).FFlagReadAppChatFetchingVariable

local FFlagAppChatNavigateBackIfOSAUnacknowledged = require(parent.SharedFlags).FFlagAppChatNavigateBackIfOSAUnacknowledged
local FFlagEnableSquadRegroupExperimentation = require(parent.SharedFlags).FFlagEnableSquadRegroupExperimentation

local shouldShowOSAForConversation = require(AppChat.Utils.shouldShowOSAForConversation)

local GetOverlayStore = require(AppChat.Stores.GetOverlayStore)
local OverlayTypes = require(AppChat.Stores.GetOverlayStore.OverlayTypes)
local HttpService = game:GetService("HttpService")
local CreateExperienceInvite = require(parent.Squads.Thunks).CreateExperienceInvite

local function fetchParentChannelDetails(callback, p)
	return callback(fetchLatestConversationDetails(p))
end

local function inviteToParentChannel(callback, p, p2)
	if p.conversationType == Conversation.Type.MULTI_USER_CONVERSATION then
		return callback(AppChatNetworking.rodux.AddUserToConversation.API(p.id, p2)):andThen(
			function()
				return p.id
			end
		)
	end

	return callback(expandToGroupConversation(p.id, p2)):andThen(function(p)
		return p.id
	end)
end

local function removeUserFromParentChannel(callback, userId, p)
	return callback(AppChatNetworking.rodux.RemoveUserFromConversation.API(userId, p))
end

local function useParentChannelHasGroupUp(p)
	return useGetConversationHasGroupUpFromId(p)
end

local function useParentChannelHasSquadAccess(p): boolean
	assert(p ~= nil, "Missing parent channel ID")
	local getConversationFromId = useGetConversationFromId(p) or {}

	if getConversationFromId.source == "friends" then
		return true
	end

	local isPending = getConversationFromId.participantPendingStatus == ConversationChannels.UserPendingStatus.Pending

	local isUserPending = useIsUserPending(getConversationFromId)

	return not isUserPending and not isPending
end

local function useParentChannelIsPartyVoiceEligible(p): boolean?
	local getConversationFromId = useGetConversationFromId(p)
	if getConversationFromId and getConversationFromId.moderationType ~= nil then
		return getConversationFromId.moderationType == ModerationType.TrustedComms
	end
	return nil
end

local function useParentChannelTitleSelector(p)
	local getConversationFromId = useGetConversationFromId(p)
	return getConversationTitle(getConversationFromId)
end

local function useIsLoadingChatSettings(): boolean?
	local chatSettingsRetrievalStatus = useChatSettingsRetrievalStatus()
	return if FFlagReadAppChatFetchingVariable then chatSettingsRetrievalStatus ~= retrievalStatus.Done else nil
end

local function showGroupOSADialog(conversationId: string, callback, callback2)
	local overlayStore = GetOverlayStore(false)
	overlayStore.showOverlay(OverlayTypes.GroupOSADialog, {
		conversationId = conversationId,
		impressionId = HttpService:GenerateGUID(false),
		onJoin = function()
			overlayStore.dismissOverlay()
			callback()
		end,
		onDecline = function()
			overlayStore.dismissOverlay()
			callback2()
		end,
	})
end

return {
	fetchParentChannelDetails = fetchParentChannelDetails,
	inviteToParentChannel = inviteToParentChannel,
	navigateIntoSquadLobby = NavigateIntoSquadLobby,
	removeUserFromParentChannel = removeUserFromParentChannel,
	createConversation = createConversation,
	createFriendConversation = createFriendConversation,
	createExperienceInvite = if FFlagEnableSquadRegroupExperimentation
		then function(p: string, p2, p3: string)
			return CreateExperienceInvite(p, p2, p3)
		end
		else nil,

	useGetConversationFromId = useGetConversationFromId,
	useParentChannelHasGroupUp = useParentChannelHasGroupUp,
	useParentChannelHasSquadAccess = useParentChannelHasSquadAccess,
	useParentChannelIsPartyVoiceEligible = useParentChannelIsPartyVoiceEligible,
	useParentChannelTitleSelector = useParentChannelTitleSelector,
	useIsChatEnabled = useIsChatEnabled,
	useIsLoadingChatSettings = useIsLoadingChatSettings,
	useIsChatUserMessagesEnabled = useIsChatUserMessagesEnabled,
	shouldShowOSAForConversation =
		if FFlagAppChatNavigateBackIfOSAUnacknowledged then shouldShowOSAForConversation else nil,

	showGroupOSADialog = showGroupOSADialog,
}