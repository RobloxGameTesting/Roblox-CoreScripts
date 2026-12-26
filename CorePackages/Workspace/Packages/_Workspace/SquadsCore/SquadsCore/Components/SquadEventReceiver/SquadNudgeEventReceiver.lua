local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")

local Constants = require(SquadsCore.Common.Constants)
local EventNames = require(SquadsCore.Analytics.EventNames)
local SquadToastActionsAndStates = require(SquadsCore.Enums.SquadToastActionsAndStates)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local actOnPartyNudge = require(SquadsCore.Thunks.actOnPartyNudge)
local createConversation = require(SquadsCore.Thunks.createConversation)

local React = require(parent.React)
local ToastNotification = require(parent.ToastNotification)
local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local RealtimeDelivery = require(parent.RealtimeDelivery)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local UserProfiles = require(parent.UserProfiles)
local getStandardSizeAvatarHeadShotRbxthumb = require(parent.UserLib).Utils.getStandardSizeAvatarHeadShotRbxthumb

local LifecycleEvents = ToastNotification.LifecycleEvents
local NotificationTypeEnum = ToastNotification.ToastNotificationTypeModule.NotificationTypeEnum
local ShowNotificationSnoozeMenuSignal = ToastNotification.Signals.ShowNotificationSnoozeMenuSignal
local NotificationGroups = ToastNotification.NotificationGroups

local default = ToastNotificationsProtocol.ToastNotificationProtocol.default

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local FFlagEnablePartyInvitePromptToast = require(parent.SharedFlags).FFlagEnablePartyInvitePromptToast

return function(p)
	local dispatch = useDispatch()
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local localUserId = tonumber(useLocalUserId()) or 0

	local isChatEnabled = squadExternalContract.useIsChatEnabled()
	local isLoadingChatSettings = squadExternalContract.useIsLoadingChatSettings()

	local localization = useLocalization({
		YouJoinedFriendParty = "Feature.Squads.Label.YouJoinedFriendParty",
		FriendJoinedYourParty = "Feature.Squads.Label.FriendJoinedYourParty",
		snoozeTitle = "Feature.Chat.Label.SnoozePartyNotifications",
		snoozeDescription = "Feature.Chat.Description.SnoozeDescription",
	})

	local ref = React.useRef({})

	local callback = React.useCallback(function(p, p2)
		if p == 0 or p2 == 0 then
			return
		end

		local v
		if p == localUserId then
			v = p2
		elseif p2 == localUserId then
			v = p
		end

		if v then
			local standardSizeAvatarHeadShotRbxthumb = getStandardSizeAvatarHeadShotRbxthumb(tostring(v))
			UserProfileStore.get().fetchNamesByUserIds({ tostring(v) }, function(p3)
				if #p3.data > 0 and p3.data[1] and p3.data[1].names then
					local combinedName = p3.data[1].names.getCombinedName(false)
					if p == localUserId then
						GuiService:SendNotification({
							Title = localization.FriendJoinedYourParty:gsub("{(.-)}", { combinedName = combinedName }),
							Icon = standardSizeAvatarHeadShotRbxthumb,
						})
					else
						GuiService:SendNotification({
							Title = localization.YouJoinedFriendParty:gsub("{(.-)}", { combinedName = combinedName }),
							Icon = standardSizeAvatarHeadShotRbxthumb,
						})
					end
				end
			end)
		end
	end, { localUserId, localization.FriendJoinedYourParty, localization.YouJoinedFriendParty })

	RealtimeDelivery.useRealtimeNamespace(Constants.PARTY_NUDGE_RTN_NAMESPACE, function(data)
		if
			(
				data.nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE
				or FFlagEnablePartyInvitePromptToast
					and data.nudgeType == Constants.PARTY_INVITE_NUDGE_IN_EXPERIENCE_TYPE
			)
			and data.status == Constants.PARTY_INVITE_ACCEPTED_STATUS
			and data.inviterId == localUserId
			and p.currentSquadId ~= ""
			and data.groupUpId == p.currentSquadId
		then
			callback(data.inviterId, data.inviteeId)
		end
	end, { localUserId, p.currentSquadId, callback })

	local callback2 = React.useCallback(function(key: string, toastAction: string)
		squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
			toastAction = toastAction,
			toastType = if ref.current[key] then ref.current[key].toastType else nil,

			nudgeId = if ref.current[key] then ref.current[key].nudgeId else nil,

			nudgeType = if ref.current[key] then ref.current[key].nudgeType else nil,

			partyAttemptId = if ref.current[key] then ref.current[key].partyAttemptId else nil,

			squadLocation = squadExternalContract.squadLocation,
		})
	end, { squadExternalContract.fireSquadAnalytics, squadExternalContract.squadLocation })

	React.useEffect(function()
		local connection = default:listenToDismissNotification(
			function(p)
				if p.notificationId and ref.current[p.notificationId] then
					callback2(p.notificationId, SquadToastActionsAndStates.PartyNudgeGeneralDismiss)

					if ref.current[p.notificationId].shouldActWhenDismiss then
						local entry = ref.current[p.notificationId]
						local nudgeType = entry.nudgeType
						local toastType = entry.toastType
						if nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE then
							local action
							if toastType == NotificationTypeEnum.SquadNudgeInvite then
								action = Constants.REJECT_PARTY_INVITE_ACTION
							elseif toastType == NotificationTypeEnum.SquadStartPartyPrompt then
								action = Constants.REJECT_START_PARTY_REQUEST_ACTION
							end

							if action then
								dispatch(
									actOnPartyNudge(
										action,
										entry.nudgeId,
										false,
										squadExternalContract.setSquadPrompt,
										squadExternalContract.fireSquadAnalytics,
										squadExternalContract.squadLocation,
										isChatEnabled
									)
								)
							end
						end

						if
							FFlagEnablePartyInvitePromptToast
							and nudgeType == Constants.PARTY_INVITE_NUDGE_IN_EXPERIENCE_TYPE
						then
							local action
							if toastType == NotificationTypeEnum.SquadNudgeInvite then
								action = Constants.REJECT_PARTY_INVITE_ACTION
							elseif toastType == NotificationTypeEnum.SquadPartyInvitePrompt then
								action = Constants.REJECT_INVITE_PROMPT_ACTION
							end

							if action then
								dispatch(
									actOnPartyNudge(
										action,
										entry.nudgeId,
										false,
										squadExternalContract.setSquadPrompt,
										squadExternalContract.fireSquadAnalytics,
										squadExternalContract.squadLocation,
										isChatEnabled
									)
								)
							end
						end
					end
				end

				ref.current[p.notificationId] = nil
			end
		)

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, {
		callback2,
		isChatEnabled,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.squadLocation,
	})

	React.useEffect(function()
		local callback3 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadStartPartyPrompt,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.visualItemName == "SnoozeSingleMetaAction"
				then
					ShowNotificationSnoozeMenuSignal:fire({
						context = "Toast",
						description = localization.snoozeDescription,
						notificationType = NotificationGroups.SquadStartPartyPromptGroup,
						title = localization.snoozeTitle,
					})
				end

				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.actionEventParams
					and data.visualItem.visualItemName
					and (
						data.visualItem.visualItemName == Constants.START_PARTY_FROM_PROMPT_BUTTON_TYPE
						or data.visualItem.visualItemName == Constants.DISMISS_START_PARTY_PROMPT_BUTTON_TYPE
					)
				then
					local id = data.notificationData.id
					if ref.current[id] then
						ref.current[id].shouldActWhenDismiss = false
					end

					if not isLoadingChatSettings and not isChatEnabled then
						default:dismissNotification(id)
						return
					end

					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)
					if
						decoded.nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE
						and game.JobId ~= ""
						and decoded.gameInstanceId == game.JobId
					then
						if data.visualItem.visualItemName == Constants.START_PARTY_FROM_PROMPT_BUTTON_TYPE then
							default:dismissNotification(id)
							callback2(id, SquadToastActionsAndStates.PartyNudgeAccept)
							dispatch(createConversation({
								conversationType = "one_to_one",
								userIds = { tostring(decoded.inviteeUserId) },
								source = Constants.START_PARTY_FROM_PROMPT_BUTTON_TYPE,
								squadContext = squadExternalContract,
								onSuccessCallback = function(currentParentChannelId)
									dispatch(
										actOnPartyNudge(
											Constants.ACCEPT_START_PARTY_REQUEST_ACTION,
											decoded.nudgeId,
											p.currentParentChannelId ~= ""
												and p.currentParentChannelId ~= currentParentChannelId,
											squadExternalContract.setSquadPrompt,
											squadExternalContract.fireSquadAnalytics,
											squadExternalContract.squadLocation,
											isChatEnabled,
											if ref.current[id] then ref.current[id].partyAttemptId else nil,
											currentParentChannelId
										)
									)
								end,
								onErrorCallback = function()
									dispatch(
										actOnPartyNudge(
											Constants.REJECT_START_PARTY_REQUEST_ACTION,
											decoded.nudgeId,
											false,
											squadExternalContract.setSquadPrompt,
											squadExternalContract.fireSquadAnalytics,
											squadExternalContract.squadLocation,
											isChatEnabled
										)
									)
								end,
							}))
						elseif data.visualItem.visualItemName == Constants.DISMISS_START_PARTY_PROMPT_BUTTON_TYPE then
							callback2(id, SquadToastActionsAndStates.PartyNudgeButtonDismiss)
							dispatch(
								actOnPartyNudge(
									Constants.REJECT_START_PARTY_REQUEST_ACTION,
									decoded.nudgeId,
									false,
									squadExternalContract.setSquadPrompt,
									squadExternalContract.fireSquadAnalytics,
									squadExternalContract.squadLocation,
									isChatEnabled
								)
							)
						end
					end
				end
			end
		)

		local callback4 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadNudgeInvite,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.visualItemName == "SnoozeSingleMetaAction"
				then
					ShowNotificationSnoozeMenuSignal:fire({
						context = "Toast",
						description = localization.snoozeDescription,
						notificationType = NotificationGroups.SquadNudgeInviteGroup,
						title = localization.snoozeTitle,
					})
				end

				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.actionEventParams
					and data.visualItem.visualItemName
					and (
						data.visualItem.visualItemName == Constants.JOIN_SQUAD_FROM_NUDGE_BUTTON_TYPE
						or data.visualItem.visualItemName == Constants.DISMISS_SQUAD_NUDGE_BUTTON_TYPE
					)
				then
					local id = data.notificationData.id
					if ref.current[id] then
						ref.current[id].shouldActWhenDismiss = false
					end

					if not isLoadingChatSettings and not isChatEnabled then
						default:dismissNotification(id)
						return
					end

					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)

					if
						decoded.nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE
						or FFlagEnablePartyInvitePromptToast
							and decoded.nudgeType == Constants.PARTY_INVITE_NUDGE_IN_EXPERIENCE_TYPE
					then
						local partyInviteAction
						local flag = false
						if data.visualItem.visualItemName == Constants.JOIN_SQUAD_FROM_NUDGE_BUTTON_TYPE then
							partyInviteAction = Constants.ACCEPT_PARTY_INVITE_ACTION
							default:dismissNotification(id)
							callback2(id, SquadToastActionsAndStates.PartyNudgeAccept)
							flag = p.currentSquadId ~= "" and decoded.squadId ~= p.currentSquadId
						elseif data.visualItem.visualItemName == Constants.DISMISS_SQUAD_NUDGE_BUTTON_TYPE then
							partyInviteAction = Constants.REJECT_PARTY_INVITE_ACTION
							callback2(id, SquadToastActionsAndStates.PartyNudgeButtonDismiss)
						end

						if partyInviteAction then
							dispatch(
								actOnPartyNudge(
									partyInviteAction,
									decoded.nudgeId,
									flag,
									squadExternalContract.setSquadPrompt,
									squadExternalContract.fireSquadAnalytics,
									squadExternalContract.squadLocation,
									isChatEnabled,
									if ref.current[id] then ref.current[id].partyAttemptId else nil
								)
							)
								:andThen(function()
									if partyInviteAction == Constants.ACCEPT_PARTY_INVITE_ACTION then
										callback(
											tonumber(decoded.inviterUserId) or 0,
											tonumber(decoded.inviteeUserId) or 0
										)
									end
								end)
						end
					end
				end
			end
		)

		return function()
			if callback3 then
				callback3()
			end

			if callback4 then
				callback4()
			end
		end
	end, {
		callback2,
		isChatEnabled,
		squadExternalContract,
		isLoadingChatSettings,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.squadLocation,
		p.currentSquadId,
		p.currentParentChannelId,
		callback,
		localization.snoozeTitle,
		localization.snoozeDescription,
	})

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadStartPartyPrompt,
			function(data)
				local actionEventParams = data.state.visualItems.button[1].actionEventParams
				local id = data.id
				if not isLoadingChatSettings and not isChatEnabled then
					default:dismissNotification(id)
					return
				end

				local flag = false
				local flag2 = true
				local shouldActWhenDismiss = true
				local decoded = HttpService:JSONDecode(actionEventParams)
				if decoded.nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE then
					if p.currentSquadId ~= "" then
						flag = true
					elseif game.JobId == "" or decoded.gameInstanceId ~= game.JobId then
						flag = true
						flag2 = false
						shouldActWhenDismiss = false
					end
				end

				if flag2 then
					ref.current[id] = {
						toastType = data.notificationType,
						partyAttemptId = HttpService:GenerateGUID(false),
						shouldActWhenDismiss = shouldActWhenDismiss,
						nudgeId = decoded.nudgeId,
						nudgeType = decoded.nudgeType,
					}

					callback2(id, SquadToastActionsAndStates.PartyNudgeDisplay)
				end

				if flag then
					default:dismissNotification(id)
				end
			end
		)

		local callback3 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadNudgeInvite,
			function(data)
				local actionEventParams = data.state.visualItems.button[1].actionEventParams
				local id = data.id
				if not isLoadingChatSettings and not isChatEnabled then
					default:dismissNotification(id)
					return
				end

				local decoded = HttpService:JSONDecode(actionEventParams)

				if
					(
						decoded.nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE
						or FFlagEnablePartyInvitePromptToast
							and decoded.nudgeType == Constants.PARTY_INVITE_NUDGE_IN_EXPERIENCE_TYPE
					)
					and p.currentSquadId ~= ""
					and p.currentSquadId == decoded.squadId
				then
					default:dismissNotification(id)
					return
				end

				ref.current[id] = {
					toastType = data.notificationType,
					partyAttemptId = HttpService:GenerateGUID(false),
					shouldActWhenDismiss = true,
					nudgeId = decoded.nudgeId,
					nudgeType = decoded.nudgeType,
				}

				callback2(id, SquadToastActionsAndStates.PartyNudgeDisplay)
			end
		)

		return function()
			if callback then
				callback()
			end

			if callback3 then
				callback3()
			end
		end
	end, { isChatEnabled, callback2, isLoadingChatSettings, p.currentSquadId })

	if FFlagEnablePartyInvitePromptToast then
		React.useEffect(function()
			local callback = LifecycleEvents:RegisterCallback(
				LifecycleEvents.ToastEvents.Display,
				NotificationTypeEnum.SquadPartyInvitePrompt,
				function(data)
					local actionEventParams = data.state.visualItems.button[1].actionEventParams
					local id = data.id
					if not isLoadingChatSettings and not isChatEnabled then
						default:dismissNotification(id)
						return
					end

					local decoded = HttpService:JSONDecode(actionEventParams)

					if decoded.gameInstanceId and decoded.gameInstanceId ~= game.JobId then
						default:dismissNotification(id)
						return
					end

					ref.current[id] = {
						toastType = data.notificationType,
						partyAttemptId = HttpService:GenerateGUID(false),
						shouldActWhenDismiss = true,
						nudgeId = decoded.nudgeId,
						nudgeType = decoded.nudgeType,
					}

					callback2(id, SquadToastActionsAndStates.PartyNudgeDisplay)

					if p.currentSquadId == "" then
						default:dismissNotification(id)
					end
				end
			)

			local callback3 = LifecycleEvents:RegisterCallback(
				LifecycleEvents.ToastEvents.UserAction,
				NotificationTypeEnum.SquadPartyInvitePrompt,
				function(data)
					if
						data
						and data.userActionType == "click"
						and data.notificationData
						and data.visualItem
						and data.visualItem.visualItemName == "SnoozeSingleMetaAction"
					then
						ShowNotificationSnoozeMenuSignal:fire({
							context = "Toast",
							description = localization.snoozeDescription,
							notificationType = NotificationGroups.SquadPartyInvitePromptGroup,
							title = localization.snoozeTitle,
						})
					end

					if
						data
						and data.userActionType == "click"
						and data.notificationData
						and data.visualItem
						and data.visualItem.actionEventParams
						and (
							data.visualItem.visualItemName == Constants.INVITE_FROM_PARTY_INVITE_PROMPT_BUTTON_TYPE
							or data.visualItem.visualItemName == Constants.DISMISS_PARTY_INVITE_PROMPT_BUTTON_TYPE
						)
					then
						local id = data.notificationData.id
						local entry = ref.current[id]
						if entry then
							entry.shouldActWhenDismiss = false
						end

						if not isLoadingChatSettings and not isChatEnabled then
							default:dismissNotification(id)
							return
						end

						local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)
						local invitePromptAction

						if data.visualItem.visualItemName == Constants.INVITE_FROM_PARTY_INVITE_PROMPT_BUTTON_TYPE then
							invitePromptAction = Constants.ACCEPT_INVITE_PROMPT_ACTION
							default:dismissNotification(id)
							callback2(id, SquadToastActionsAndStates.PartyNudgeAccept)
						else
							invitePromptAction = Constants.REJECT_INVITE_PROMPT_ACTION
							callback2(id, SquadToastActionsAndStates.PartyNudgeButtonDismiss)
						end

						dispatch(
							actOnPartyNudge(
								invitePromptAction,
								decoded.nudgeId,
								false,
								squadExternalContract.setSquadPrompt,
								squadExternalContract.fireSquadAnalytics,
								squadExternalContract.squadLocation,
								isChatEnabled,
								if entry then entry.partyAttemptId else nil
							)
						)
					end
				end
			)

			return function()
				callback()
				callback3()
			end
		end, {
			dispatch,
			callback2,
			isChatEnabled,
			isLoadingChatSettings,
			squadExternalContract.setSquadPrompt,
			squadExternalContract.fireSquadAnalytics,
			squadExternalContract.squadLocation,
			p.currentSquadId,
			localization.snoozeTitle,
			localization.snoozeDescription,
		})

		React.useEffect(function()
			if p.currentSquadId == "" then
				for k, v in ref.current do
					if v and v.toastType == NotificationTypeEnum.SquadPartyInvitePrompt then
						default:dismissNotification(k)
					end
				end
			end
		end, { p.currentSquadId })
	end

	React.useEffect(function()
		if p.currentSquadId ~= "" then
			for k, v in ref.current do
				if
					v
					and v.nudgeType == Constants.ONE_TO_ONE_NUDGE_IN_EXPERIENCE_TYPE
					and v.toastType == NotificationTypeEnum.SquadStartPartyPrompt
				then
					default:dismissNotification(k)
				end
			end
		end
	end, { p.currentSquadId })

	return nil
end