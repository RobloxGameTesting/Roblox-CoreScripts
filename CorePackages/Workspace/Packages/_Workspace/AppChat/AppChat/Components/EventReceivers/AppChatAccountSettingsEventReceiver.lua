local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState

local LoginStatus = require(parent.RobloxAppEnums).LoginStatus

local SharedFlags = require(parent.SharedFlags)
local FFlagUseSignalsForAuthenticationStatus = SharedFlags.FFlagUseSignalsForAuthenticationStatus

local getAuthenticationStatusStore = if FFlagUseSignalsForAuthenticationStatus
	then require(parent.AuthenticationStatus).GetAuthenticationStatusStore
	else nil

local fetchChatMetadata = require(AppChat.Conversations.Thunks.fetchChatMetadata)
local useIsAppLoaded = require(AppChat.Hooks.useIsAppLoaded)
local useKeybind = require(AppChat.App.Hooks.useKeybind)
local usePrevious = require(parent.RoactUtils).Hooks.usePrevious
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local reloadAllMessages = require(AppChat.Conversations.Thunks.reloadAllMessages)
local getDeepValue2 = require(AppChat.Utils.getDeepValue2)
local GetFriendsChatSettingsStore = require(AppChat.Stores.GetFriendsChatSettingsStore)
local FFlagAppChatUseSignalsForChatSettings = require(AppChat.Flags.FFlagAppChatUseSignalsForChatSettings)

local AppChatNetworking = require(parent.AppChatNetworking)

local DismissedAllConversationModalsForSequence = require(AppChat.Conversations.Actions.DismissedAllConversationModalsForSequence)
local useIsAppChatVisible = require(AppChat.App.Hooks.useIsAppChatVisible)

local getFFlagDebugAppChat = require(AppChat.Flags.getFFlagDebugAppChat)

local FFlagEnableAEGIS2AppChatConversationBanner = require(parent.SharedFlags).FFlagEnableAEGIS2AppChatConversationBanner

local FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace = require(parent.SharedFlags).FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace

local result = require(AppChat.Logger):new(script.Name)

local function AppChatAccountSettingsEventReceiver(p)
	local dispatch = useDispatch()
	local isAppLoaded = useIsAppLoaded()

	local v = if FFlagUseSignalsForAuthenticationStatus
		then useSignalState(getAuthenticationStatusStore(false).getStatus) == LoginStatus.LOGGED_IN
		else useSelector(function(p)
			return p.AuthenticationStatus and p.AuthenticationStatus.status == LoginStatus.LOGGED_IN
		end)

	if getFFlagDebugAppChat() then
		useKeybind({ keyCode = Enum.KeyCode.G, modifierKey = Enum.ModifierKey.Ctrl }, function()
			result:debug("Ctrl + G pressed, toggling group chat enabled")
			dispatch({ type = "Debug_GroupChatEnabledToggled" })
		end, { dispatch })
	end

	local callback = React.useCallback(function()
		dispatch(fetchChatMetadata()):andThen(function(p)
			result:info("Finished fetching chat metadata. Determined isChatEnabled as {}", p)
		end)
	end, { dispatch })

	local isAppChatVisible = useIsAppChatVisible()

	React.useEffect(function()
		if (p.isInExperience or v) and not isAppLoaded then
			result:info("App is not loaded, fetching chat metadata")
			callback()
		end
	end, { callback, isAppLoaded, p.isInExperience, v })
	local isChatEnabled = useIsChatEnabled()

	local v2 = if FFlagAppChatUseSignalsForChatSettings
		then useSignalState(GetFriendsChatSettingsStore(false).getChatUserMessagesEnabled)
		else useSelector(function(p)
			return getDeepValue2(p, "ChatAppReducer.ChatSettings.chatUserMessagesEnabled")
		end)
	local previous = usePrevious(v2)

	React.useEffect(function()
		if isChatEnabled and previous ~= nil and previous ~= v2 then
			result:info("Chat messages eligibility changed, reloading all messages")
			dispatch(reloadAllMessages()):catch(function(err)
				result:warn("Failed to reload all messages after chat user messages eligibility change", err)
			end)
		end
	end, { dispatch, isChatEnabled, previous, v2 })

	RealtimeDelivery.useRealtimeNamespace("UserSettingsChanged", function(p)
		if p.SettingsChanged then
			local index = table.find(p.SettingsChanged, "WhoCanUsePartyChatWithMe")
			if index then
				result:info("Received privacy setting notification, reloading all messages")
				dispatch(reloadAllMessages()):catch(function(err)
					result:warn("Failed to reload all messages after party setting change", err)
				end)
			end

			local index2 = table.find(p.SettingsChanged, "WhoCanPartyWithMe")
				or table.find(p.SettingsChanged, "WhoCanUsePartyVoiceWithMe")
				or index
			if index2 then
				result:info("Received privacy setting notification, fetching chat metadata")
				callback()
			end
		end
	end, { callback, dispatch })

	RealtimeDelivery.useRealtimeConnectionStateChanged("UserSettingsChanged", function(connectionState, flag)
		if connectionState == Enum.ConnectionState.Connected and flag then
			result:info("Reconnected to UserSettingsChanged, fetching chat metadata")
			callback()
		end
	end, { callback })

	local function fn(isInExperience: boolean)
		dispatch(AppChatNetworking.rodux.GetChatLandingModal.API(isInExperience)):catch(function(err)
			result:warning("Error in GetChatLandingModal request. Error: {}", tostring(err))
		end)

		if FFlagEnableAEGIS2AppChatConversationBanner then
			dispatch(
				DismissedAllConversationModalsForSequence(
					AppChatNetworking.Constants.ModalSequence.ConversationBottomModal
				)
			)
		end
	end

	RealtimeDelivery.useRealtimeNamespace(FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace, function(_)
		result:info("Received Realtime: {}", FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace)
		if not isAppLoaded then
			return
		end

		fn(p.isInExperience)
		callback()
	end, { callback, isAppLoaded, p.isInExperience, isAppChatVisible })

	RealtimeDelivery.useRealtimeConnectionStateChanged(
		FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace,
		function(connectionState, p2)
			result:info(
				"Reconnected to Realtime: {}, hasMissedEvents: {}",
				FStringAEGIS2AppChatAgeVerifiedRealtimeNamespace,
				tostring(p2)
			)
			if connectionState ~= Enum.ConnectionState.Connected or not p2 or not isAppLoaded then
				return
			end

			fn(p.isInExperience)
			callback()
		end,
		{ callback, isAppLoaded, p.isInExperience, isAppChatVisible }
	)

	return nil
end

return AppChatAccountSettingsEventReceiver