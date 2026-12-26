local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local HttpService = game:GetService("HttpService")

local Constants = require(SquadsCore.Common.Constants)
local EventNames = require(SquadsCore.Analytics.EventNames)
local SquadGameJoinOrigin = require(SquadsCore.Enums.SquadGameJoinOrigin)
local SquadToastActionsAndStates = require(SquadsCore.Enums.SquadToastActionsAndStates)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local actOnPartyNudge = require(SquadsCore.Thunks.actOnPartyNudge)

local ExperienceService = require(parent.ExperienceService)
local React = require(parent.React)
local ToastNotification = require(parent.ToastNotification)
local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local experienceService = ExperienceService.ExperienceService
local GameParams = ExperienceService.GameParams

local LifecycleEvents = ToastNotification.LifecycleEvents
local NotificationTypeEnum = ToastNotification.ToastNotificationTypeModule.NotificationTypeEnum

local default = ToastNotificationsProtocol.ToastNotificationProtocol.default

return function(p)
	local dispatch = useDispatch()
	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local isChatEnabled = squadExternalContract.useIsChatEnabled()
	local isLoadingChatSettings = squadExternalContract.useIsLoadingChatSettings()

	local ref = React.useRef({})

	local callback = React.useCallback(function(p: string): boolean
		if not isLoadingChatSettings and not isChatEnabled then
			default:dismissNotification(p)
			return true
		end
		return false
	end, { isLoadingChatSettings, isChatEnabled })

	local callback2 = React.useCallback(
		function(key: string, p, p2)
			ref.current[key] = {
				toastType = p.notificationType,
				partyAttemptId = HttpService:GenerateGUID(false),
				shouldActWhenDismiss = true,
				nudgeId = p2.nudgeId,
				nudgeType = p2.nudgeType,
			}
		end,
		{}
	)

	local callback3 = React.useCallback(function(key: string, toastAction: string)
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
					callback3(p.notificationId, SquadToastActionsAndStates.PartyNudgeGeneralDismiss)

					if ref.current[p.notificationId].shouldActWhenDismiss then
						local entry = ref.current[p.notificationId]
						local nudgeType = entry.nudgeType
						local toastType = entry.toastType

						if
							(
								nudgeType == Constants.PARTY_TO_ONE_NUDGE_TYPE
								or nudgeType == Constants.PARTY_TO_PARTY_NUDGE_TYPE
							)
							and toastType == NotificationTypeEnum.SquadNudgeInvite
						then
							local REJECT_PARTY_INVITE_ACTION = Constants.REJECT_PARTY_INVITE_ACTION
							dispatch(
								actOnPartyNudge(
									REJECT_PARTY_INVITE_ACTION,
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

				ref.current[p.notificationId] = nil
			end
		)

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, {
		callback3,
		isChatEnabled,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.squadLocation,
	})

	React.useEffect(function()
		local callback4 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadNudgeInvite,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.actionEventParams
					and data.visualItem.visualItemName
				then
					local id = data.notificationData.id
					if ref.current[id] then
						ref.current[id].shouldActWhenDismiss = false
					end

					if callback(id) then
						return
					end

					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)

					if
						decoded.nudgeType ~= Constants.PARTY_TO_ONE_NUDGE_TYPE
						and decoded.nudgeType == Constants.PARTY_TO_PARTY_NUDGE_TYPE
					then
					end
				end
			end
		)

		local callback5 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.NudgeForInviterSquad,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.notificationData
					and data.visualItem
					and data.visualItem.actionEventParams
					and data.visualItem.visualItemName
				then
					local id = data.notificationData.id
					if ref.current[id] then
						ref.current[id].shouldActWhenDismiss = false
					end

					if callback(id) then
						return
					end

					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)

					if
						decoded.nudgeType == Constants.PARTY_TO_ONE_NUDGE_TYPE
						or decoded.nudgeType == Constants.PARTY_TO_PARTY_NUDGE_TYPE
					then
						if data.visualItem.visualItemName == Constants.JOIN_EXPERIENCE_FROM_NUDGE_BUTTON_TYPE then
							default:dismissNotification(id)
							callback3(id, SquadToastActionsAndStates.PartyNudgeAccept)

							local gameParams = GameParams.fromPlaceId(decoded.placeId)
							experienceService:LaunchExperience(
								gameParams,
								SquadGameJoinOrigin.NudgeForInviterSquad,
								nil
							)
						elseif data.visualItem.visualItemName == Constants.DISMISS_INVITER_SQUAD_NUDGE_BUTTON_TYPE then
							callback3(id, SquadToastActionsAndStates.PartyNudgeButtonDismiss)
						end
					end
				end
			end
		)

		return function()
			if callback4 then
				callback4()
			end

			if callback5 then
				callback5()
			end
		end
	end, {
		callback,
		callback3,
		squadExternalContract,
		squadExternalContract.setSquadPrompt,
		squadExternalContract.fireSquadAnalytics,
		squadExternalContract.squadLocation,
		p.currentSquadId,
	})

	React.useEffect(function()
		local callback4 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadNudgeInvite,
			function(p2)
				local actionEventParams = p2.state.visualItems.button[1].actionEventParams
				local id = p2.id

				if callback(id) then
					return
				end

				local decoded = HttpService:JSONDecode(actionEventParams)

				if
					(
						decoded.nudgeType == Constants.PARTY_TO_ONE_NUDGE_TYPE
						or decoded.nudgeType == Constants.PARTY_TO_PARTY_NUDGE_TYPE
					)
					and p.currentSquadId ~= ""
					and p.currentSquadId == decoded.squadId
				then
					default:dismissNotification(id)
					return
				end

				callback2(id, p2, decoded)
				callback3(id, SquadToastActionsAndStates.PartyNudgeDisplay)
			end
		)

		local callback5 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.NudgeForInviterSquad,
			function(p2)
				local actionEventParams = p2.state.visualItems.button[1].actionEventParams
				local id = p2.id

				if callback(id) then
					return
				end

				local decoded = HttpService:JSONDecode(actionEventParams)

				if
					decoded.nudgeType == Constants.PARTY_TO_ONE_NUDGE_TYPE
					or decoded.nudgeType == Constants.PARTY_TO_PARTY_NUDGE_TYPE
				then
					if decoded.gameInstanceId == game.JobId then
						default:dismissNotification(id)
						return
					end
					if p.currentSquadId == "" or p.currentSquadId ~= decoded.squadId then
						default:dismissNotification(id)
						return
					end
				end

				callback2(id, p2, decoded)
				callback3(id, SquadToastActionsAndStates.PartyNudgeDisplay)
			end
		)

		local callback6 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadJoinRequestPrompt,
			function(p)
				local actionEventParams = p.state.visualItems.button[1].actionEventParams
				local id = p.id

				if callback(id) then
					return
				end

				local decoded = HttpService:JSONDecode(actionEventParams)
				callback2(id, p, decoded)
				callback3(id, SquadToastActionsAndStates.PartyNudgeDisplay)
			end
		)

		local callback7 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadAcceptJoinRequest,
			function(p)
				local actionEventParams = p.state.visualItems.button[1].actionEventParams
				local id = p.id

				if callback(id) then
					return
				end

				local decoded = HttpService:JSONDecode(actionEventParams)
				callback2(id, p, decoded)
				callback3(id, SquadToastActionsAndStates.PartyNudgeDisplay)
			end
		)

		return function()
			if callback4 then
				callback4()
			end

			if callback5 then
				callback5()
			end

			if callback6 then
				callback6()
			end

			if callback7 then
				callback7()
			end
		end
	end, { callback, callback2, callback3, p.currentSquadId })

	return nil
end