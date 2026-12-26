local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ExperienceService = require(parent.ExperienceService).ExperienceService

local SquadAppChatEventReceiver = require(script.Parent.SquadAppChatEventReceiver)
local SquadExperienceInviteEventReceiver = require(script.Parent.SquadExperienceInviteEventReceiver)
local SquadLifecycleEventReceiver = require(script.Parent.SquadLifecycleEventReceiver)
local SquadRccEventReceiver = require(script.Parent.SquadRccEventReceiver)
local SquadParentChannelEventReceiver = require(script.Parent.SquadParentChannelEventReceiver)
local ScheduledSquadEventReceiver = require(script.Parent.ScheduledSquadEventReceiver)
local SquadStorageEventReceiver = require(script.Parent.SquadStorageEventReceiver)
local SquadNudgeEventReceiver = require(script.Parent.SquadNudgeEventReceiver)
local SquadMemberStatusEventReceiver = require(script.Parent.SquadMemberStatusEventReceiver)
local SquadNudgeEventReceiver_NudgeV1Exp = require(script.Parent.SquadNudgeEventReceiver_NudgeV1Exp)
local SquadRegroupPromptEventReceiver = require(script.Parent.SquadRegroupPromptEventReceiver)

local currentSquadUpdated = require(SquadsCore.RoduxSquads).Actions.CurrentSquadUpdated
local EventNames = require(SquadsCore.Analytics.EventNames)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local SquadCoplayJoin = require(SquadsCore.Enums.SquadCoplayJoin)
local SquadLocationEnum = require(SquadsCore.Enums.SquadLocationEnum)
local SquadRootViewType = require(SquadsCore.Enums.SquadRootViewType)
local SquadToastActionsAndStates = require(SquadsCore.Enums.SquadToastActionsAndStates)
local SquadToastType = require(SquadsCore.Enums.SquadToastType)
local joinSquad = require(SquadsCore.Thunks.joinSquad)
local leaveSquad = require(SquadsCore.Thunks.leaveSquad)
local logInExpCoplayTelemetry = require(SquadsCore.Analytics.logInExpCoplayTelemetry)
local useOnSquadEnded = require(SquadsCore.Hooks.useOnSquadEnded)
local useCrossExperienceVoiceConnector = require(SquadsCore.Hooks.useCrossExperienceVoiceConnector)
local RegroupPromptNotificationState = require(SquadsCore.Utils.RegroupPromptNotificationState)

local CrossExperienceVoice = require(parent.CrossExperienceVoice)
local CrossExperienceVoiceManager = CrossExperienceVoice.CrossExperienceVoiceManager
local React = require(parent.React)
local RoduxSquads = require(parent.RoduxSquads)
local SharedFlags = require(parent.SharedFlags)
local SoundManager = require(parent.SoundManager)
local ToastNotification = require(parent.ToastNotification)
local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)
local useCrossExperienceVoice = CrossExperienceVoice.Hooks.useCrossExperienceVoice
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useEffectOnce = require(parent.RoactUtils).Hooks.useEffectOnce
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local useCurrentSquadSelector = RoduxSquads.Hooks.useCurrentSquadSelector

local Sounds = SoundManager.Sounds
local soundManager = SoundManager.SoundManager

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local FFlagPartyVoiceBlockSync = SharedFlags.FFlagPartyVoiceBlockSync
local FFlagSquadAppChatRTNFix = SharedFlags.FFlagSquadAppChatRTNFix
local FIntPartyVoiceJoinRequestPulseCheckTimeout = SharedFlags.FIntPartyVoiceJoinRequestPulseCheckTimeout

local FFlagPartyDevAPIToRespectThirdPartySettingsEnabled = SharedFlags.FFlagPartyDevAPIToRespectThirdPartySettingsEnabled
local FFlagReadAppChatFetchingVariable = SharedFlags.FFlagReadAppChatFetchingVariable
local FFlagEnablePartyNudgeV1_DEV = SharedFlags.FFlagEnablePartyNudgeV1_DEV
local FFlagAppChatNavigateBackIfOSAUnacknowledged = SharedFlags.FFlagAppChatNavigateBackIfOSAUnacknowledged
local FFlagAppChatShowOSAOnPageEntry = SharedFlags.FFlagAppChatShowOSAOnPageEntry
local FFlagEnableSquadRegroupExperimentation = SharedFlags.FFlagEnableSquadRegroupExperimentation
local FFlagEnableSquadRegroupServerCapacityCheck = SharedFlags.FFlagEnableSquadRegroupServerCapacityCheck
local default = ToastNotificationsProtocol.ToastNotificationProtocol.default

local LifecycleEvents = ToastNotification.LifecycleEvents
local NotificationTypeEnum = ToastNotification.ToastNotificationTypeModule.NotificationTypeEnum
local default2 = ToastNotification.ToastNotificationSnoozeManager.default
local SquadUnifyCoplayExperimentation = require(parent.SocialExperiments).SquadUnifyCoplayExperimentation

local defineFastFlag = game:DefineFastFlag("LeaveSquadIfChatDisabled", false)

return function()
	local dispatch = useDispatch()
	local localUserId = tonumber(useLocalUserId()) or 0
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local squadRootView = squadExternalContract.useSquadRootView()
	local isChatEnabled = squadExternalContract.useIsChatEnabled()

	local isLoadingChatSettings = squadExternalContract.useIsLoadingChatSettings()

	local currentSquadSelector = useCurrentSquadSelector()
	local squadId = if currentSquadSelector and currentSquadSelector.squadId then currentSquadSelector.squadId else ""
	local parentChannelId = if currentSquadSelector and currentSquadSelector.parentChannelId
		then currentSquadSelector.parentChannelId
		else ""

	useEffectOnce(function()
		if currentSquadSelector then
			logInExpCoplayTelemetry(
				squadId,
				currentSquadSelector.members,
				squadExternalContract.squadLocation,
				SquadCoplayJoin.ExperienceJoin,
				squadExternalContract.fireSquadAnalytics
			)
		end
	end, {})

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadInvitation,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.eventName == "JoinSquad"
					and data.visualItem.actionEventParams
				then
					squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
						parentChannelId = parentChannelId,
						toastAction = SquadToastActionsAndStates.SquadInviteAccept,
						toastType = SquadToastType.SquadInvite,
					})
					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)
					default:dismissNotification(data.notificationData.id)

					dispatch(
						joinSquad(
							decoded.squadId,
							squadExternalContract.setSquadPrompt,
							squadExternalContract.fireSquadAnalytics,
							squadExternalContract.squadLocation,
							not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or isChatEnabled
						)
					)
				end
			end
		)

		return function()
			callback()
		end
	end, {
		parentChannelId,
		dispatch,
		joinSquad,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.squadLocation,
		if FFlagPartyDevAPIToRespectThirdPartySettingsEnabled then isChatEnabled else nil,
	})
	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadInvitationV2,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.actionEventParams
				then
					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)

					if data.visualItem.visualItemName == "view" and squadExternalContract.showGroupOSADialog then
						default:dismissNotification(data.notificationData.id)
						squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
							parentChannelId = parentChannelId,
							toastAction = SquadToastActionsAndStates.SquadInviteViewOsa,
							toastType = SquadToastType.SquadInviteV2,
						})

						squadExternalContract.showGroupOSADialog(decoded.chatId, function()
							dispatch(
								joinSquad(
									decoded.squadId,
									squadExternalContract.setSquadPrompt,
									squadExternalContract.fireSquadAnalytics,
									squadExternalContract.squadLocation,
									not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or isChatEnabled
								)
							)
						end, function() end)
					elseif data.visualItem.visualItemName == "join" then
						default:dismissNotification(data.notificationData.id)
						squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
							parentChannelId = parentChannelId,
							toastAction = SquadToastActionsAndStates.SquadInviteAccept,
							toastType = SquadToastType.SquadInviteV2,
						})

						dispatch(
							joinSquad(
								decoded.squadId,
								squadExternalContract.setSquadPrompt,
								squadExternalContract.fireSquadAnalytics,
								squadExternalContract.squadLocation,
								not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or isChatEnabled
							)
						)
					end
				end
			end
		)

		return function()
			callback()
		end
	end, {
		parentChannelId,
		dispatch,
		joinSquad,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.showGroupOSADialog,
		squadExternalContract.squadLocation,
		if FFlagPartyDevAPIToRespectThirdPartySettingsEnabled then isChatEnabled else nil,
	})

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadInvitation,
			function(p)
				if isChatEnabled and not default2:isSnoozedNotificationType(p.notificationType) then
					soundManager:PlaySound(Sounds.PartyToast.Name)
				end
			end
		)

		return function()
			if callback then
				callback()
			end
		end
	end, { isChatEnabled })
	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadInvitationV2,
			function(p)
				if isChatEnabled and not default2:isSnoozedNotificationType(p.notificationType) then
					soundManager:PlaySound(Sounds.PartyToast.Name)
				end
			end
		)

		return function()
			if callback then
				callback()
			end
		end
	end, { isChatEnabled })

	React.useEffect(function()
		local connection = default:listenToDisplayNotification(
			function(data)
				if not data then
					return
				end

				if
					(
						data.notificationType == NotificationTypeEnum.SquadInvitation
						or data.notificationType == NotificationTypeEnum.SquadInvitationV2
						or data.notificationType == NotificationTypeEnum.SquadExperienceInvitation
						or data.notificationType == NotificationTypeEnum.SquadJoinRequestPrompt
						or data.notificationType == NotificationTypeEnum.SquadAcceptJoinRequest
					)
					and not isChatEnabled
				then
					default:dismissNotification(data.notificationId)
					return
				elseif localUserId <= 0 then
					if
						data.notificationId
						and (
							data.notificationType == NotificationTypeEnum.SquadInvitation
							or data.notificationType == NotificationTypeEnum.SquadInvitationV2
							or data.notificationType == NotificationTypeEnum.SquadExperienceInvitation
						)
					then
						default:dismissNotification(data.notificationId)
					end

					return
				end

				if
					(
						data.notificationType == NotificationTypeEnum.SquadInvitation
						or data.notificationType == NotificationTypeEnum.SquadInvitationV2
					)
					and squadId == HttpService:JSONDecode(data.lifecycleData).squadId
				then
					default:dismissNotification(data.notificationId)
				end
			end
		)
		return function()
			connection:Disconnect()
		end
	end, { squadId, localUserId, isChatEnabled })

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadJoinRequestPrompt,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.eventName == "RequestToJoinParty"
					and data.visualItem.actionEventParams
				then
					squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
						parentChannelId = parentChannelId,
						toastAction = SquadToastActionsAndStates.RequestToJoinPartyAccept,
						toastType = SquadToastType.RequestToJoinParty,
					})

					default:dismissNotification(data.notificationData.id)
				end
			end
		)

		return function()
			callback()
		end
	end, { parentChannelId, squadExternalContract.fireSquadAnalytics })

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadAcceptJoinRequest,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.eventName == "AcceptPartyJoinRequest"
					and data.visualItem.actionEventParams
				then
					squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
						parentChannelId = parentChannelId,
						toastAction = SquadToastActionsAndStates.AcceptPartyJoinRequestAccept,
						toastType = SquadToastType.AcceptPartyJoinRequest,
					})

					default:dismissNotification(data.notificationData.id)
				end
			end
		)

		return function()
			callback()
		end
	end, { parentChannelId, squadExternalContract.fireSquadAnalytics })

	if GetFFlagEnableCrossExpVoice() and FFlagPartyVoiceBlockSync then
		local callback = React.useCallback(function(p)
			return p.Squad.UserBlocking.isBlockedByMe
		end, {})

		local current = useSelector(callback)

		local ref = React.useRef({})
		React.useEffect(function()
			if ref.current == current then
				return
			end

			for k, v in pairs(current) do
				local v2 = ref.current[k] or false
				if v and not v2 then
					CrossExperienceVoiceManager.default:blockVoiceParticipant(k)
				elseif not v and v2 then
					CrossExperienceVoiceManager.default:unblockVoiceParticipant(k)
				end
			end

			ref.current = current
		end, { current })
	end

	if GetFFlagEnableCrossExpVoice() then
		if FIntPartyVoiceJoinRequestPulseCheckTimeout > 0 then
			useCrossExperienceVoice({ handleRCCConnectionTimeout = true })
		else
			useCrossExperienceVoice()
		end

		local crossExperienceVoiceConnector = useCrossExperienceVoiceConnector()
		useOnSquadEnded(function()
			crossExperienceVoiceConnector()
		end)
	end

	React.useEffect(function()
		if
			(not FFlagReadAppChatFetchingVariable or not isLoadingChatSettings)
			and not isChatEnabled
			and squadId ~= ""
		then
			if defineFastFlag then
				dispatch(
					leaveSquad(
						nil,
						squadExternalContract.setSquadPrompt,
						nil,
						squadExternalContract.squadLocation,
						not FFlagPartyDevAPIToRespectThirdPartySettingsEnabled or isChatEnabled
					)
				)
			else
				dispatch(currentSquadUpdated(nil))
			end
		end
	end, {
		isChatEnabled,
		squadId,
		if FFlagReadAppChatFetchingVariable then isLoadingChatSettings else nil,
		if defineFastFlag then squadExternalContract.setSquadPrompt else nil,
		if defineFastFlag then squadExternalContract.squadLocation else nil,
	})

	if FFlagAppChatNavigateBackIfOSAUnacknowledged and not FFlagAppChatShowOSAOnPageEntry then
		local getConversationFromId = squadExternalContract.useGetConversationFromId(parentChannelId)
		local shouldShowOSAForConversation = squadExternalContract.shouldShowOSAForConversation(getConversationFromId)

		React.useEffect(function()
			if shouldShowOSAForConversation and squadId ~= "" then
				dispatch(leaveSquad(
					nil,
					squadExternalContract.setSquadPrompt,
					nil,
					squadExternalContract.squadLocation,
					true
				))
			end
		end, {
			shouldShowOSAForConversation,
			squadId,
			squadExternalContract.setSquadPrompt,
			squadExternalContract.squadLocation,
		})
	end

	local flag = not FFlagEnableSquadRegroupServerCapacityCheck or Players.MaxPlayers > 1

	local v = FFlagEnableSquadRegroupExperimentation
		and squadExternalContract.squadLocation == SquadLocationEnum.InExperience
		and flag
		and currentSquadSelector
		and currentSquadSelector.selfPermissions
		and currentSquadSelector.selfPermissions.canSeeRegroupPromptToast
		and #currentSquadSelector.members > 1

	React.useEffect(function()
		if not FFlagEnableSquadRegroupExperimentation then
			return function() end
		end

		local connection = ExperienceService:RegisterForExperienceLeave(function()
			local activeNotifId = RegroupPromptNotificationState.getActiveNotifId()
			RegroupPromptNotificationState.dismissNotification(activeNotifId)
		end)

		return function()
			if connection and connection.Disconnect then
				connection:Disconnect()
			end
		end
	end, {})

	React.useEffect(function()
		if FFlagEnableSquadRegroupExperimentation then
			local activeNotifId = RegroupPromptNotificationState.getActiveNotifId()
			local activeSquadId = RegroupPromptNotificationState.getActiveSquadId()
			if activeNotifId ~= nil and squadId ~= activeSquadId then
				RegroupPromptNotificationState.dismissNotification(activeNotifId)
			end
		end
	end, { squadId })

	return React.createElement(React.Fragment, nil, {
		SquadLifecycleEventReceiver = React.createElement(SquadLifecycleEventReceiver, {
			currentSquadId = squadId,
		}),
		SquadParentChannelEventReceiver = if currentSquadSelector
			then React.createElement(SquadParentChannelEventReceiver, {
				currentParentChannelId = currentSquadSelector.parentChannelId,
			})
			else nil,

		SquadMemberStatusEventReceiver = if (SquadUnifyCoplayExperimentation.getOneOnOnePartyCreationEnabled() or SquadUnifyCoplayExperimentation.getMultiInvitePartyCreationEnabled()) and squadExternalContract.squadLocation == SquadLocationEnum.InExperience
			then React.createElement(SquadMemberStatusEventReceiver)
			else nil,

		SquadAppChatEventReceiver = if not FFlagSquadAppChatRTNFix and squadRootView ~= SquadRootViewType.None
			then React.createElement(SquadAppChatEventReceiver, {
				conversationId = if currentSquadSelector then currentSquadSelector.parentChannelId else nil,
			})
			else nil,

		SquadExperienceInviteEventReceiver = React.createElement(SquadExperienceInviteEventReceiver, {
			currentSquadId = squadId,
		}),
		SquadRccEventReceiver = if squadExternalContract.squadLocation == SquadLocationEnum.InExperience
			then React.createElement(SquadRccEventReceiver, { currentSquadId = squadId })
			else nil,

		SquadStorageEventReceiver = React.createElement(SquadStorageEventReceiver),
		SquadNudgeEventReceiver = React.createElement(
			if FFlagEnablePartyNudgeV1_DEV then SquadNudgeEventReceiver_NudgeV1Exp else SquadNudgeEventReceiver,
			{ currentSquadId = squadId, currentParentChannelId = parentChannelId }
		),
		ScheduledSquadEventReceiver = React.createElement(ScheduledSquadEventReceiver),
		SquadRegroupPromptEventReceiver = if v
			then React.createElement(SquadRegroupPromptEventReceiver, {
				currentSquadMembers = currentSquadSelector and currentSquadSelector.members or {},
				currentSquadId = squadId,
			})
			else nil,
	})
end