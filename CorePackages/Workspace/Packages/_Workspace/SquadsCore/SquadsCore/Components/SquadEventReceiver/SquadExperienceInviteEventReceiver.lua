local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")
local MessageBusService = game:GetService("MessageBusService")
local SquadLocationEnum = require(SquadsCore.Enums.SquadLocationEnum)
local SquadToastActionsAndStates = require(SquadsCore.Enums.SquadToastActionsAndStates)
local SquadToastType = require(SquadsCore.Enums.SquadToastType)
local Logger = require(SquadsCore.Logger)
local NetworkingSquads = require(SquadsCore.Http.NetworkingSquads)
local RoduxSquads = require(SquadsCore.RoduxSquads)
local serializeTable = require(SquadsCore.Utils.serializeTable)
local useCurrentSquadParentChannelId = require(SquadsCore.Hooks.useCurrentSquadParentChannelId)
local GetSquadExperienceInviteStore = require(SquadsCore.Stores.GetSquadExperienceInviteStore)

local Cryo = require(parent.Cryo)
local ExperienceService = require(parent.ExperienceService)
local localStorageKey = require(parent.LocalStorage).Enums.LocalStorageKey
local React = require(parent.React)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local SharedFlags = require(parent.SharedFlags)
local SoundManager = require(parent.SoundManager)

local SquadCoordinationExperienceJoinExperimentation = require(parent.SocialExperiments).SquadCoordinationExperienceJoinExperimentation
local ToastNotification = require(parent.ToastNotification)
local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)
local LuauPolyfill = require(parent.LuauPolyfill)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useSignalState = require(parent.SignalsReact).useSignalState

local GameParams = ExperienceService.GameParams
local experienceService = ExperienceService.ExperienceService

local clearInterval = LuauPolyfill.clearInterval
local setInterval = LuauPolyfill.setInterval

local ExperienceInviteState = RoduxSquads.Enums.ExperienceInviteState
local ExperienceInviteVoteType = RoduxSquads.Enums.ExperienceInviteVoteType
local ExperienceInviteType = RoduxSquads.Enums.ExperienceInviteType

local Sounds = SoundManager.Sounds
local soundManager = SoundManager.SoundManager

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local EventNames = require(SquadsCore.Analytics.EventNames)

local LifecycleEvents = ToastNotification.LifecycleEvents
local NotificationTypeEnum = ToastNotification.ToastNotificationTypeModule.NotificationTypeEnum

local defineFastInt = game:DefineFastInt("SquadExperienceInvitePollingIntervalSeconds", 4)
local duration = game:DefineFastInt("SquadExperienceInviteTimeoutSeconds", 30)

local FFlagDebugSquadLogsEnabled = SharedFlags.FFlagDebugSquadLogsEnabled
local FFlagSquadLaunchExperienceMobileFix = SharedFlags.FFlagSquadLaunchExperienceMobileFix
local FFlagEnablePrivatePartyAcceptInvite = SharedFlags.FFlagEnablePrivatePartyAcceptInvite
local FFlagUseSignalsForSquadExperienceInvite = SharedFlags.FFlagUseSignalsForSquadExperienceInvite

local defineFastFlag = game:DefineFastFlag("EnableSquadExperienceInviteNotificationFix", false)
local FFlagPioneerHideOtherGameInvites = SharedFlags.FFlagPioneerHideOtherGameInvites

local PioneerInviteFilter = if FFlagPioneerHideOtherGameInvites then require(parent.PioneerInviteFilter) else nil

local messageId = MessageBusService:GetMessageId("ToastNotifications", "userActionOnToastNotification")

local function fn(value) -- 2 equivalent calls inferred from this helper
	if FFlagDebugSquadLogsEnabled then
		return HttpService:JSONEncode(value)
	end
	return if value.StatusCode then value.StatusCode else -1
end

return function(p)
	local dispatch = useDispatch()
	local localUserId = tonumber(useLocalUserId()) or 0
	local active = FFlagPioneerHideOtherGameInvites and PioneerInviteFilter.isActive()

	local squadExternalContract = React.useContext(SquadExternalContractContext)

	local voteIdentifier, setVoteIdentifier = React.useState("")
	React.useEffect(function()
		local success, result = pcall(function()
			return AppStorageService:GetItem(localStorageKey.BrowserTrackerId)
		end)
		if success then
			setVoteIdentifier(result)
		end

		local itemWasSetConnection = AppStorageService.ItemWasSet:Connect(function(browserTrackerId, p)
			if browserTrackerId == localStorageKey.BrowserTrackerId then
				setVoteIdentifier(p)
			end
		end)
		return function()
			itemWasSetConnection:Disconnect()
		end
	end, { setVoteIdentifier })

	local default = ToastNotificationsProtocol.ToastNotificationProtocol.default
	local ref = React.useRef(false)
	local callback = React.useCallback(function(p)
		return if p.Squad and p.Squad.Squad then p.Squad.Squad.currentExperienceInvite else nil
	end, {})

	local v = if FFlagUseSignalsForSquadExperienceInvite
		then useSignalState(GetSquadExperienceInviteStore(false).getCurrentExperienceInvite)
		else useSelector(callback)

	local parentChannelId = useCurrentSquadParentChannelId()

	local model = v and v.model
	local experienceInviteId = model and model.experienceInviteId or ""

	local state = model and model.state or ""

	local gameInstanceId = model and model.experienceDetail.gameInstanceId or ""

	local placeId = model and model.experienceDetail.placeId or 0

	local inviterId = model and model.inviterId or 0

	local v2, v3 = React.useMemo(function()
		if not v or not v.model then
			if v and v.notification.isInviter then
				return ExperienceInviteVoteType.Accept, false
			end

			return ExperienceInviteVoteType.Invalid, false
		end

		for _, vote in ipairs(v.model.votes) do
			if vote.userId == localUserId then
				local flag = false
				if vote.voteIdentifier and vote.voteIdentifier ~= "" then
					flag = vote.voteIdentifier ~= voteIdentifier
				end
				return vote.voteType, flag
			end
		end

		return ExperienceInviteVoteType.NoVote, false
	end, { v, localUserId, voteIdentifier })

	local callback2 = React.useCallback(function(p: string, flag: boolean)
		if flag then
			default:dismissNotification(p)
		end

		if FFlagUseSignalsForSquadExperienceInvite then
			GetSquadExperienceInviteStore(false).currentExperienceInviteDismissed(p)
		else
			dispatch(RoduxSquads.Actions.CurrentExperienceInviteDismissed(p))
		end
		ref.current = false
	end, { dispatch })

	local callback3 = React.useCallback(function(experienceInviteId, membershipEntityId)
		return dispatch(NetworkingSquads.GetExperienceInvite.API({
			experienceInviteId = experienceInviteId,
			membershipEntityId = membershipEntityId,
		})):catch(function(value)
			Logger:warning(
				"Error getting experience invite. Error: {}, ExperienceInviteId: {}, MembershipEntityId: {}",
				fn(value), -- inferred equivalent call
				experienceInviteId,
				membershipEntityId
			)
		end)
	end, { dispatch })
	local callback4 = React.useCallback(function(experienceInviteId, voteType, membershipEntityId)
		local v = {
			parentChannelId = parentChannelId,
			experienceInviteId = experienceInviteId,
			voteType = voteType,
		}

		return dispatch(NetworkingSquads.VoteForExperienceInvite.API({
			experienceInviteId = experienceInviteId,
			membershipEntityId = membershipEntityId,
			voteIdentifier = voteIdentifier,
			voteType = voteType,
		}))
			:andThen(function()
				squadExternalContract.fireSquadAnalytics(
					EventNames.SquadVoteApiCall,
					Cryo.Dictionary.union(v, { isSuccess = true })
				)
			end)
			:catch(function(value)
				local body = value.Body
				local success, result = pcall(function()
					return HttpService:JSONDecode(body)
				end)

				local errorType = if success then result.errorType else nil

				squadExternalContract.fireSquadAnalytics(
					EventNames.SquadVoteApiCall,
					Cryo.Dictionary.union(v, {
						isSuccess = false,
						errorMessage = errorType,
						errorType = if value.StatusCode then tostring(value.StatusCode) else nil,
					})
				)

				Logger:warning(
					"Error voting for experience invite. Error: {}, ExperienceInviteId: {}, MembershipEntityId: {}, VoteType: {}",
					fn(value), -- inferred equivalent call
					experienceInviteId,
					membershipEntityId,
					voteType
				)
			end)
	end, { dispatch, voteIdentifier })

	local callback5 = React.useCallback(function(joinAttemptId)
		squadExternalContract.fireSquadAnalytics(EventNames.SquadExperienceInviteStateChange, {
			experienceInviteId = experienceInviteId,
			invitationGameInstanceId = gameInstanceId,
			invitationPlaceId = placeId,
			inviterId = inviterId,
			inviteState = state,
			parentChannelId = parentChannelId,
			joinAttemptId = joinAttemptId,
		})
	end, {
		gameInstanceId,
		experienceInviteId,
		inviterId,
		placeId,
		state,
		parentChannelId,
		if SquadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled() then squadExternalContract.fireSquadAnalytics else nil,
	})

	React.useEffect(function()
		local thread
		if v then
			thread = task.delay(duration, function()
				callback2(v.notification.notificationId, true)
			end)
		end
		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { callback2, v })

	React.useEffect(function()
		if not v or v2 ~= ExperienceInviteVoteType.Accept or ref.current then
			return
		end

		local model = v.model
		local notification = v.notification
		if model and model.state == ExperienceInviteState.ReservationSuccessful then
			if
				active
				and model.inviterId ~= localUserId
				and not PioneerInviteFilter.isForCurrentGame({ placeId = model.experienceDetail.placeId })
			then
				callback2(notification.notificationId, true)
				return
			end

			local gameInstanceId = model.experienceDetail.gameInstanceId
			local placeId = model.experienceDetail.placeId

			if
				not FFlagEnablePrivatePartyAcceptInvite
				or v.model.inviteType ~= ExperienceInviteType.PlayWithPartyInPrivatePartyServer
			then
				assert(gameInstanceId, "Game instance id should exist.")
			end

			ref.current = true
			Logger:debug("Launching experience. GameInstanceId: {}, PlaceId: {}", gameInstanceId, placeId)

			local thread = task.delay(1, function()
				callback2(notification.notificationId, true)

				if
					squadExternalContract.squadLocation == SquadLocationEnum.InExperience
					and FFlagSquadLaunchExperienceMobileFix
				then
					game:Shutdown()
				end

				local text = "SquadExperienceInvite"
				if squadExternalContract.squadLocation == SquadLocationEnum.UniversalApp then
					text = "SquadExperienceInviteFromUA"
				elseif squadExternalContract.squadLocation == SquadLocationEnum.InExperience then
					text = "SquadExperienceInviteFromInExp"
				end

				local joinAttemptId
				if SquadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled() then
					joinAttemptId = HttpService:GenerateGUID(false)
					callback5(joinAttemptId)
				end

				local gameParams = GameParams.fromPlaceInstance(placeId, gameInstanceId)
				if SquadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled() then
					gameParams.joinAttemptId = joinAttemptId
				end

				if
					FFlagEnablePrivatePartyAcceptInvite
					and v.model.inviteType == ExperienceInviteType.PlayWithPartyInPrivatePartyServer
				then
					gameParams.isPrivateParty = true
				end
				experienceService:LaunchExperience(gameParams, text, nil)
			end)
			return function()
				task.cancel(thread)
			end
		end
	end, {
		squadExternalContract.squadLocation,
		v,
		callback2,
		v2,
		if FFlagPioneerHideOtherGameInvites then localUserId else nil,
		if SquadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled() then callback5 else nil,
	})

	React.useEffect(function()
		local defineFastInt2 = defineFastInt
		local result

		if
			v
			and (
				not v.model
				or v.model.state == ExperienceInviteState.Active
				or v.model.state == ExperienceInviteState.Reserving
			)
		then
			result = setInterval(function()
				callback3(
					v.notification.experienceInviteId,
					v.notification.membershipEntityId
				)
			end, defineFastInt2 * 1000)
		end

		return function()
			if result then
				clearInterval(result)
			end
		end
	end, { v, callback3 })

	React.useEffect(function()
		if v and (p.currentSquadId ~= v.notification.membershipEntityId or v3) then
			callback2(v.notification.notificationId, true)
		end
	end, { v, callback2, p.currentSquadId, v3 })

	React.useEffect(function()
		if ExperienceInviteState[state] then
			if SquadCoordinationExperienceJoinExperimentation.getIsSquadLobbySessionEnabled() then
				if ExperienceInviteState[state] ~= ExperienceInviteState.ReservationSuccessful then
					callback5()
				end
			else
				callback5()
			end
		end
	end, { state, callback5 })

	React.useEffect(function()
		if not v or not v.model then
			return
		end

		Logger:debug("Current experience invite updated: {}", serializeTable(v.model))

		local notificationId = v.notification.notificationId
		local state = v.model.state
		if v.model.inviterId == localUserId then
			if state == ExperienceInviteState.Active then
				if v.model.spotsTaken > 1 then
					default:updateNotification(
						notificationId,
						v.model.spotsTaken .. "SpotsFilled"
					)
				end
			elseif state == ExperienceInviteState.Reserving or state == ExperienceInviteState.ReservationSuccessful then
				default:updateNotification(notificationId, "launching")
			else
				callback2(notificationId, true)

				if state ~= ExperienceInviteState.Cancelled and state ~= ExperienceInviteState.ReservationFailed then
					Logger:warning("Invitee unexpected squad experience invite state: {}", state)
				end
			end
		elseif
			FFlagPioneerHideOtherGameInvites
			and active
			and v2 ~= ExperienceInviteVoteType.Accept
			and not PioneerInviteFilter.isForCurrentGame({
				placeId = v.model.experienceDetail.placeId,
			})
		then
			callback2(notificationId, true)
		elseif state == ExperienceInviteState.Active then
			if v2 == ExperienceInviteVoteType.Invalid or v2 == ExperienceInviteVoteType.NoVote then
				if v.model.spotsTaken >= v.model.totalSpots then
					squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
						parentChannelId = parentChannelId,
						experienceInviteId = v.model.experienceInviteId,
						toastAction = SquadToastActionsAndStates.ExpInvSlotsFull,
						toastType = SquadToastType.ExperienceInvite,
					})
					default:updateNotification(notificationId, "slotsFull")
				end
			elseif v2 == ExperienceInviteVoteType.Accept then
				default:updateNotification(notificationId, "waiting")
			elseif v2 == ExperienceInviteVoteType.Decline or v2 == ExperienceInviteVoteType.Dismiss then
				callback2(notificationId, true)
			end
		elseif state == ExperienceInviteState.Reserving or state == ExperienceInviteState.ReservationSuccessful then
			if v2 == ExperienceInviteVoteType.Invalid or v2 == ExperienceInviteVoteType.NoVote then
				squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
					parentChannelId = parentChannelId,
					experienceInviteId = v.model.experienceInviteId,
					toastAction = SquadToastActionsAndStates.ExpInvExpired,
					toastType = SquadToastType.ExperienceInvite,
				})
				default:updateNotification(notificationId, "expired")
			elseif v2 == ExperienceInviteVoteType.Accept then
				default:updateNotification(notificationId, "waiting")
			elseif v2 == ExperienceInviteVoteType.Decline or v2 == ExperienceInviteVoteType.Dismiss then
				callback2(notificationId, true)
			end
		elseif state == ExperienceInviteState.Cancelled then
			default:updateNotification(notificationId, "cancelled")
		else
			callback2(notificationId, true)

			if state ~= ExperienceInviteState.ReservationFailed then
				Logger:warning("Inviter unexpected squad experience invite state: {}", state)
			end
		end
	end, {
		v,
		parentChannelId,
		callback2,
		localUserId,
		squadExternalContract.fireSquadAnalytics,
		v2,
		if FFlagPioneerHideOtherGameInvites then active else nil,
	})

	RealtimeDelivery.useRealtimeNamespace("ExperienceInviteUpdate", function(p)
		Logger:debug("Experience invite RTN received. Detail: {}", serializeTable(p))
		if FFlagUseSignalsForSquadExperienceInvite then
			GetSquadExperienceInviteStore(false).currentExperienceInviteUpdated(p)
		else
			dispatch(RoduxSquads.Actions.CurrentExperienceInviteUpdated(p))
		end
	end, { dispatch })

	React.useEffect(function()
		local connection = default:listenToDismissNotification(
			function(p)
				if v and v.notification.notificationId == p.notificationId then
					if v2 ~= ExperienceInviteVoteType.Accept then
						callback2(p.notificationId, false)
					end

					if
						(not v.model or v.model.state == ExperienceInviteState.Active)
						and (v2 == ExperienceInviteVoteType.Invalid or v2 == ExperienceInviteVoteType.NoVote)
					then
						squadExternalContract.fireSquadAnalytics(EventNames.SquadToastActions, {
							parentChannelId = parentChannelId,
							experienceInviteId = v.notification.experienceInviteId,
							toastAction = SquadToastActionsAndStates.ExpInvDismiss,
							toastType = SquadToastType.ExperienceInvite,
						})
						callback4(
							v.notification.experienceInviteId,
							ExperienceInviteVoteType.Dismiss,
							v.notification.membershipEntityId
						)
					end
				end
			end
		)

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, {
		v,
		parentChannelId,
		callback2,
		dispatch,
		squadExternalContract.fireSquadAnalytics,
		v2,
		callback4,
	})

	React.useEffect(
		function()
			local connection = default:listenToDisplayNotification(
				function(data)
					if not data then
						return
					elseif localUserId <= 0 then
						return
					end
					if data.notificationType == NotificationTypeEnum.SquadExperienceInvitation then
						local decoded = HttpService:JSONDecode(data.lifecycleData)
						if FFlagUseSignalsForSquadExperienceInvite then
							GetSquadExperienceInviteStore(false).currentExperienceInviteReceived(
								decoded.experienceInviteId,
								decoded.membershipEntityId,
								data.notificationId,
								decoded.isInviter
							)
						else
							dispatch(
								RoduxSquads.Actions.CurrentExperienceInviteReceived(
									decoded.experienceInviteId,
									decoded.membershipEntityId,
									data.notificationId,
									decoded.isInviter
								)
							)
						end

						if defineFastFlag or FFlagPioneerHideOtherGameInvites then
							callback3(decoded.experienceInviteId, decoded.membershipEntityId)
						end
					end
				end
			)
			return function()
				if connection then
					connection:Disconnect()
				end
			end
		end,
		{
			localUserId,
			if defineFastFlag or FFlagPioneerHideOtherGameInvites then callback3 else nil,
		}
	)

	React.useEffect(function()
		local connection = MessageBusService:Subscribe(
			messageId,
			function(node)
				if
					node.notificationType == NotificationTypeEnum.SquadExperienceInvitation
					and node.userActionType == "timerElapsed"
				then
					if not v then
						local decoded = HttpService:JSONDecode(node.parameters)
						if FFlagUseSignalsForSquadExperienceInvite then
							GetSquadExperienceInviteStore(false).currentExperienceInviteReceived(
								decoded.experienceInviteId,
								decoded.membershipEntityId,
								node.notificationId,
								decoded.isInviter
							)
						else
							dispatch(
								RoduxSquads.Actions.CurrentExperienceInviteReceived(
									decoded.experienceInviteId,
									decoded.membershipEntityId,
									node.notificationId,
									decoded.isInviter
								)
							)
						end
						dispatch(function()
							default:updateNotification(node.notificationId, "expired")
						end)

						return
					end

					assert(v, "Experience invite must exist to perform actions.")

					if
						(not v.model or v.model.state == ExperienceInviteState.Active)
						and (v2 == ExperienceInviteVoteType.Invalid or v2 == ExperienceInviteVoteType.NoVote)
					then
						default:updateNotification(node.notificationId, "expired")
					end
				end
			end,
			false,
			true
		)

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { v, v2, callback4 })

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.SquadExperienceInvitation,
			function(data)
				if
					data
					and data.userActionType == "click"
					and data.visualItem
					and data.visualItem.actionEventParams
				then
					local decoded = HttpService:JSONDecode(data.visualItem.actionEventParams)
					local v4 = {
						parentChannelId = parentChannelId,
						experienceInviteId = decoded.experienceInviteId,
						toastType = SquadToastType.ExperienceInvite,
					}

					if not v then
						if FFlagUseSignalsForSquadExperienceInvite then
							GetSquadExperienceInviteStore(false).currentExperienceInviteReceived(
								decoded.experienceInviteId,
								decoded.membershipEntityId,
								data.notificationData.id,
								decoded.isInviter
							)
						else
							dispatch(
								RoduxSquads.Actions.CurrentExperienceInviteReceived(
									decoded.experienceInviteId,
									decoded.membershipEntityId,
									data.notificationData.id,
									decoded.isInviter
								)
							)
						end
					end

					if data.visualItem.eventName == "GroupUpSquadExperience" then
						squadExternalContract.fireSquadAnalytics(
							EventNames.SquadToastActions,
							Cryo.Dictionary.union(v4, {
								toastAction = SquadToastActionsAndStates.ExpInvAccept,
							})
						)
						callback4(
							decoded.experienceInviteId,
							ExperienceInviteVoteType.Accept,
							decoded.membershipEntityId
						)
					elseif data.visualItem.eventName == "DismissSquadExperienceInvited" then
						squadExternalContract.fireSquadAnalytics(
							EventNames.SquadToastActions,
							Cryo.Dictionary.union(v4, {
								toastAction = SquadToastActionsAndStates.ExpInvDecline,
							})
						)
						callback4(
							decoded.experienceInviteId,
							ExperienceInviteVoteType.Decline,
							decoded.membershipEntityId
						)
					elseif data.visualItem.eventName == "CancelSquadExperienceSpotsFilled" then
						squadExternalContract.fireSquadAnalytics(
							EventNames.SquadToastActions,
							Cryo.Dictionary.union(v4, {
								toastAction = SquadToastActionsAndStates.ExpInvCancel,
							})
						)
						callback4(
							decoded.experienceInviteId,
							ExperienceInviteVoteType.Cancel,
							decoded.membershipEntityId
						)
					end
				end
			end
		)

		return function()
			callback()
		end
	end, {
		v,
		parentChannelId,
		dispatch,
		squadExternalContract.fireSquadAnalytics,
		callback4,
	})

	React.useEffect(function()
		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadExperienceInvitation,
			function(p)
				local actionEventParams = p
					and p.state
					and p.state.visualItems
					and p.state.visualItems.button
					and p.state.visualItems.button[1]
					and p.state.visualItems.button[1].actionEventParams

				if actionEventParams then
					local decoded = HttpService:JSONDecode(actionEventParams)
					local experienceInviteId = decoded.experienceInviteId

					squadExternalContract.fireSquadAnalytics(EventNames.SquadExperienceInviteImpression, {
						experienceInviteId = experienceInviteId,
						notificationId = p.id,
						clientTimestamp = os.time(),
					})
				end
			end
		)
		return function()
			callback()
		end
	end, { squadExternalContract.fireSquadAnalytics })

	React.useEffect(function()
		local function fn2(p)
			if p.currentState == "invited" then
				soundManager:PlaySound(Sounds.PartyToast.Name)
			end
		end

		local callback = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Display,
			NotificationTypeEnum.SquadExperienceInvitation,
			fn2
		)

		local callback6 = LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.Update,
			NotificationTypeEnum.SquadExperienceInvitation,
			fn2
		)

		return function()
			callback()
			callback6()
		end
	end, {})

	return nil
end