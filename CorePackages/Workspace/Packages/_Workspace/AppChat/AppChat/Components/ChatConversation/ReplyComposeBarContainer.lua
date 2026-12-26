local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ReplyComposeBar = require(script.Parent.ReplyComposeBar)
local populateUserWithState = require(AppChat.Users.populateUserWithState)
local UserProfiles = require(parent.UserProfiles)

local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState
local GetReplyingToStore = require(AppChat.Stores.GetReplyingToStore)
local GetConversationMessageStore = require(AppChat.Stores.GetConversationMessageStore)

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTelemetry = require(AppChat.Telemetry.useTelemetry)

local ChatConversationTelemetryEvents = require(script.Parent.ChatConversationTelemetryEvents)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local FFlagAppChatUseUserProfileHydration = require(AppChat.Flags.FFlagAppChatUseUserProfileHydration)
local useProfileName = require(AppChat.Hooks.useProfileName)

local v = {
	LayoutOrder = 3,

	close = function() end,
	inputBoxRef = nil,
	unknownUserKey = "Feature.Chat.Label.UnknownUser",
	replyingToYourselfKey = "Feature.Chat.Label.ReplyingToYourself",
	replyingToOthersKey = "Feature.Chat.Label.ReplyingToOthers",
}

local function getTargetMessageInfoFromSignals(
	targetMessageSenderId: string?,
	targetMessageId: string?,
	content: string?
) -- 2 equivalent calls inferred from this helper
	return {
		targetMessageSenderId = targetMessageSenderId,
		targetMessageId = targetMessageId,
		targetMessageLength = if content then #content else nil,
	}
end

function ReplyComposeBarContainer(p)
	local union = Cryo.Dictionary.union(v, p)
	local localUserId = useLocalUserId()
	local telemetry = useTelemetry(ChatConversationTelemetryLayer.Context)
	local replyingToStore = GetReplyingToStore(false)
	local conversationMessageStore = GetConversationMessageStore(false)

	local signalState = useSignalState(replyingToStore.getMessageId)
	local message = React.useMemo(function()
		if signalState == nil then
			return nil
		end
		local messages = conversationMessageStore.messages(false)
		return messages[signalState]
	end, { signalState, conversationMessageStore })

	local sender_user_id = if message and message.sender_user_id then tostring(message.sender_user_id) else nil
	local content = if message then message.content else nil

	React.useEffect(function()
		telemetry.emit(
			ChatConversationTelemetryEvents.ConversationInputBarReplyComposeRendered,
			getTargetMessageInfoFromSignals(sender_user_id, signalState, content) -- inferred equivalent call
		)
		return function() end
	end, {})

	local result = useSelector(function(p)
		local user = if p and p.Users and sender_user_id then p.Users[sender_user_id] else nil
		if user then
			return { targetUser = populateUserWithState(p, user) }
		end
		return {}
	end)

	local userProfilesFetch, profileName
	if FFlagAppChatUseUserProfileHydration then
		profileName = useProfileName(sender_user_id)
	else
		userProfilesFetch = UserProfiles.Hooks.useUserProfilesFetch({
			userIds = if sender_user_id then { sender_user_id } else {},
			query = UserProfiles.Queries.userProfilesCombinedNameAndUsernameByUserIds,
		})
	end

	local replyingToUserName
	if result.targetUser and result.targetUser.displayName and result.targetUser.displayName ~= "" then
		replyingToUserName = result.targetUser.displayName
	elseif FFlagAppChatUseUserProfileHydration then
		replyingToUserName = profileName.combinedName or union.unknownUserKey
	elseif
		userProfilesFetch.data
		and userProfilesFetch.data.userProfiles
		and userProfilesFetch.data.userProfiles[1]
		and userProfilesFetch.data.userProfiles[1].names
	then
		replyingToUserName = UserProfiles.Selectors.getCombinedNameFromId(userProfilesFetch.data, sender_user_id)
	else
		replyingToUserName = union.unknownUserKey
	end

	local localization = useLocalization(
		if replyingToUserName == union.unknownUserKey then { replyingToUserName = replyingToUserName } else {}
	)
	local replyingToUserName2 = localization.replyingToUserName or replyingToUserName

	local flag = localUserId == sender_user_id

	local replyingToYourselfKey
	if flag then
		replyingToYourselfKey = union.replyingToYourselfKey
	else
		replyingToYourselfKey = { union.replyingToOthersKey, DISPLAY_NAME = replyingToUserName2 }
	end
	local replyingToUserText = useLocalization({ replyingToUserText = replyingToYourselfKey }).replyingToUserText

	local replyingToUserId = if not flag and result.targetUser then sender_user_id else nil

	local onCloseActivated = React.useCallback(function()
		telemetry.emit(
			ChatConversationTelemetryEvents.ConversationInputBarReplyComposeCancelBtnActivated,
			getTargetMessageInfoFromSignals(sender_user_id, signalState, content) -- inferred equivalent call
		)
		union.close()
	end, { union.close, telemetry, sender_user_id, signalState, content })

	return React.createElement(ReplyComposeBar, {
		LayoutOrder = union.LayoutOrder,

		replyingToUserText = replyingToUserText,
		replyingToUserContent = content,
		replyingToUserId = replyingToUserId,
		onCloseActivated = onCloseActivated,
	})
end

return React.memo(ReplyComposeBarContainer)