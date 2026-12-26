local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppChatNetworking = require(parent.AppChatNetworking)
local Http = require(parent.Http)
local LuauPolyfill = require(parent.LuauPolyfill)
local Promise = require(parent.Promise)
local React = require(parent.React)
local RetrievalStatus = Http.Enum.RetrievalStatus
local StatusCodes = Http.StatusCodes
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local NavigateIntoChat = require(AppChat.Actions.NavigateIntoChat)
local ThunksNavigateIntoChat = require(AppChat.Conversations.Thunks.NavigateIntoChat)
local ReceivedConversation = require(AppChat.Conversations.Actions.ReceivedConversation)
local SendTextMessage = require(AppChat.Conversations.Thunks.SendTextMessage)
local createConversation = require(AppChat.Conversations.Thunks.createConversation)
local createConversationFromFriendPlaceholder = require(AppChat.Conversations.createConversationFromFriendPlaceholder)
local EnumScreens = require(AppChat.EnumScreens)
local GetChatModerationStatusDataHydration = require(AppChat.Stores.GetChatModerationStatusDataHydration)
local GetConversationStore = require(AppChat.Stores.GetConversationStore)
local getConversationSendEligibilityStatus = require(AppChat.Utils.getConversationSendEligibilityStatus)
local getUserSendEligibilityStatus = require(AppChat.Utils.getUserSendEligibilityStatus)
local navigateWithOsaGate = require(AppChat.Utils.navigateWithOsaGate)
local useAppPolicy = require(AppChat.Hooks.useAppPolicy)
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local useIsChatUserMessagesEnabled = require(AppChat.Hooks.useIsChatUserMessagesEnabled)
local useChatSettingsRetrievalStatus = require(AppChat.Hooks.useChatSettingsRetrievalStatus)
local useIsGroupChatEnabled = require(AppChat.Hooks.useIsGroupChatEnabled)
local isNavigationAvailable = require(parent.RobloxAppNavigation).isNavigationAvailable

local _ = {
	Success = "success",
	Failure = "failure",
	Declined = "declined",
}

local function makeSendResult(status: string, conversationId: string?) -- 10 equivalent calls inferred from this helper
	return {
		conversationId = conversationId,
		status = status,
	}
end

local function isSuccessfulResponse(p): boolean -- 1 equivalent call inferred from this helper
	local message = p
		and p.responseCode == StatusCodes.OK
		and p.responseBody
		and p.responseBody.messages
		and p.responseBody.messages[1]
	local status = message and message.status
	return message ~= nil
		and (status == nil or status == "" or status == AppChatNetworking.Constants.ResponseStatus.SUCCESS)
end

local function useExternalChatMessageSender(flag: boolean)
	local dispatch = useDispatch()
	local chatModerationStatusDataHydration = GetChatModerationStatusDataHydration()
	local appPolicy = useAppPolicy(function(p)
		return p.getCanUsePlatformChat()
	end)
	local appPolicy2 = useAppPolicy(function(p)
		return p.getCanSeeChatTerminology()
	end)
	local chatSettingsRetrievalStatus = useChatSettingsRetrievalStatus()
	local result = useSelector(function(p)
		return tonumber(p.LocalUserId) or 0
	end)
	local result2 = useSelector(function(p)
		return p.Navigation ~= nil
	end)
	local isChatEnabled = useIsChatEnabled()
	local isChatUserMessagesEnabled = useIsChatUserMessagesEnabled()
	local isGroupChatEnabled = useIsGroupChatEnabled()

	local isLoading = chatSettingsRetrievalStatus ~= RetrievalStatus.Done
	local isAvailable = not isLoading and appPolicy and appPolicy2 and isChatEnabled and isChatUserMessagesEnabled

	local callback = React.useCallback(
		function(conversation, allowConversationStatusLoading: boolean)
			return getConversationSendEligibilityStatus({
				allowConversationStatusLoading = allowConversationStatusLoading,
				conversation = conversation,
				currentTimestamp = DateTime.now().UnixTimestamp,
				isAvailable = isAvailable,
				isGroupChatEnabled = isGroupChatEnabled,
				scope = false,
				timeoutStore = chatModerationStatusDataHydration,
			})
		end,
		{ isAvailable, isGroupChatEnabled, chatModerationStatusDataHydration }
	)
	local canSendToConversation = React.useCallback(function(p)
		return callback(p, false) == "eligible"
	end, { callback })

	local canSendToUser = React.useCallback(function(_: string)
		return getUserSendEligibilityStatus({
			currentTimestamp = DateTime.now().UnixTimestamp,
			isAvailable = isAvailable,
			scope = false,
		}) == "eligible"
	end, { isAvailable })

	local callback2 = React.useCallback(
		function(object, flag: boolean, p: string)
			return object:andThen(function(p2)
				local id = p2 and p2.id
				if p2 == nil or id == nil or id == "" or p2.source == "friends" or callback(p2, flag) ~= "eligible" then
					return makeSendResult("failure") -- inferred equivalent call
				elseif flag then
					dispatch(ReceivedConversation(p2))
				end

				return Promise.new(function(resolve)
					local function sendMessage()
						dispatch(SendTextMessage(id, p, nil)):andThen(function(p)
							resolve(if isSuccessfulResponse(p) then makeSendResult("success", id) else makeSendResult("failure")) -- inferred equivalent call
						end, function()
							resolve(makeSendResult("failure")) -- inferred equivalent call
						end)
					end

					navigateWithOsaGate({
						conversationId = id,
						dispatch = dispatch,
						onAccepted = function()
							sendMessage()
						end,
						onDeclined = function()
							resolve(makeSendResult("declined")) -- inferred equivalent call
						end,
						onError = function()
							resolve(makeSendResult("failure")) -- inferred equivalent call
						end,
					})
				end)
			end)
				:catch(function()
					return makeSendResult("failure") -- inferred equivalent call
				end)
		end,
		{ dispatch, callback }
	)
	local sendToConversation = React.useCallback(
		function(p, p2: string)
			if not canSendToConversation(p) then
				return Promise.resolve(makeSendResult("failure")) -- inferred equivalent call
			end

			local isFriends = p.source == "friends"
			local v

			if isFriends then
				v = createConversationFromFriendPlaceholder(p, result)
				if v == nil then
					return Promise.resolve(makeSendResult("failure")) -- inferred equivalent call
				end
			else
				v = Promise.resolve(p)
			end

			return callback2(v, isFriends, p2)
		end,
		{ canSendToConversation, result, callback2 }
	)
	local sendToUser = React.useCallback(function(p: string, p2: string)
		if not canSendToUser(p) then
			return Promise.resolve(makeSendResult("failure")) -- inferred equivalent call
		end
		return callback2(dispatch(createConversation("one_to_one", { p })), true, p2)
	end, { canSendToUser, dispatch, callback2 })
	local callback3 = React.useCallback(function(conversationId: string?)
		dispatch(ThunksNavigateIntoChat({ conversationId = conversationId }, true))
		if conversationId == nil then
			dispatch(NavigateIntoChat({
				screen = EnumScreens.ChatLanding,
				params = {},
			}))
		end
	end, { dispatch })
	local navigationAvailable = not flag and (isNavigationAvailable() or result2)

	return React.useMemo(function()
		return {
			isAvailable = isAvailable,
			isGroupChatEnabled = isGroupChatEnabled,
			isLoading = isLoading,
			canSendToConversation = canSendToConversation,
			canSendToUser = canSendToUser,
			navigateToChat = if navigationAvailable then callback3 else nil,
			sendToConversation = sendToConversation,
			sendToUser = sendToUser,
		}
	end, {
		isAvailable,
		isGroupChatEnabled,
		isLoading,
		canSendToConversation,
		canSendToUser,
		callback3,
		navigationAvailable,
		sendToConversation,
		sendToUser,
	})
end

return useExternalChatMessageSender