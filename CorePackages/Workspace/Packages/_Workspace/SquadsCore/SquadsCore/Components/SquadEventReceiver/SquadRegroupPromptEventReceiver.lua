local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local RoduxSquads = require(parent.RoduxSquads)
local React = require(parent.React)
local Dash = require(parent.Dash)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local getRbxthumbWithTypeSizeAndOptions = require(parent.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions
local constants = require(parent.UserLib).Utils.Constants
local RealtimeDelivery = require(parent.RealtimeDelivery)
local Constants = require(SquadsCore.Common.Constants)
local Cryo = require(parent.Cryo)

local SquadRegroupExperimentation = require(parent.SocialExperiments).SquadRegroupExperimentation
local SquadExperienceInviteSource = require(SquadsCore.Enums.SquadExperienceInviteSource)
local SquadToastActionsAndStates = require(SquadsCore.Enums.SquadToastActionsAndStates)
local EventNames = require(SquadsCore.Analytics.EventNames)
local SquadRegroupEntryPoint = require(SquadsCore.Enums.SquadRegroupEntryPoint)

local SquadExternalContractContext = require(SquadsCore.Components.SquadExternalContractProvider.SquadExternalContractContext)
local RegroupPromptNotificationState = require(SquadsCore.Utils.RegroupPromptNotificationState)

local Logger = require(SquadsCore.Logger)
local serializeTable = require(SquadsCore.Utils.serializeTable)

local setRegroupPromptShown = require(SquadsCore.Thunks.setRegroupPromptShown)
local GetSquadExperienceInviteStore = require(SquadsCore.Stores.GetSquadExperienceInviteStore)
local GuiService = game:GetService("GuiService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local defineFastInt = game:DefineFastInt("SquadRegroupPromptDebounceTimeMs", 20000)
local FFlagUseSignalsForSquadExperienceInvite = require(parent.SharedFlags).FFlagUseSignalsForSquadExperienceInvite
local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local presenceStore = DataHydration.Presence.PresenceStore.get()
local normalizePresenceRawData = DataHydration.Presence.normalizePresenceRawData
local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType
local useSignalState = SignalsReact.useSignalState

return function(p)
	local squadExternalContract = React.useContext(SquadExternalContractContext)
	local localization = useLocalization({
		RegroupPromptTitle = "Notifications.SquadRegroupPrompt.ToastLabel.ContinuePlayingTogether",
		RegroupPromptBody = "Notifications.SquadRegroupPrompt.ToastLabel.JoinANewServer",
		Dismiss = "Notifications.SquadRegroupPrompt.ToastAction.Dismiss",
		Join = "Notifications.SquadRegroupPrompt.ToastAction.Join",
	})
	local dispatch = useDispatch()
	local localUserId = tonumber(useLocalUserId()) or 0

	local ref = React.useRef(false)

	local list = React.useMemo(function()
		return Cryo.List.map(p.currentSquadMembers, function(currentSquadMember)
			return currentSquadMember.userId
		end)
	end, { p.currentSquadMembers })

	local userIdSet = React.useMemo(function()
		local userIdSet = {}
		for _, currentSquadMember in ipairs(p.currentSquadMembers) do
			userIdSet[tostring(currentSquadMember.userId)] = true
		end
		return userIdSet
	end, { p.currentSquadMembers })

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = {}
			for _, item in ipairs(list) do
				local text = tostring(item)
				result[text] = presenceStore.GetPresenceByUserId(text).data(p)
			end
			return result
		end)
	end, { list })

	local signalState = useSignalState(computed)

	local callback = React.useCallback(function()
		for _, item in ipairs(list) do
			presenceStore.RefreshPresenceByUserId(tostring(item))
		end
	end, { dispatch, list, localUserId })

	local ref2 = React.useRef(true)
	React.useEffect(function()
		ref2.current = true

		callback()
		return function()
			ref2.current = false
		end
	end, {})

	local callback2 = React.useCallback(function(p)
		return if p.Squad and p.Squad.Squad then p.Squad.Squad.currentExperienceInvite else nil
	end, {})

	local current = if FFlagUseSignalsForSquadExperienceInvite then nil else useSelector(callback2)
	local ref3 = React.useRef(nil)
	ref3.current = current

	local v = defineFastInt / 1000
	local ref4 = React.useRef(nil)

	if ref4.current == nil then
		ref4.current = Dash.debounce(
			function(items, initiatorId, squadId, icon: string)
				local flag = false

				if ref2.current and not ref.current then
					local v
					if FFlagUseSignalsForSquadExperienceInvite then
						v = GetSquadExperienceInviteStore(false).getHasCurrentExperienceInvite(false)
					else
						v = ref3.current ~= nil
					end
					if not v then
						flag = true
					end
				end
				if not flag then
					return
				end

				local item = items[tostring(initiatorId)]
				if item == nil then
					return
				end

				for _, item2 in pairs(items) do
					local isOnline = item2
						and (
							item2.userPresenceType == PresenceType.Online
							or item2.userPresenceType == PresenceType.InGame
								and item.gameId ~= ""
								and item2.gameId ~= ""
								and item.gameId ~= item2.gameId
						)

					if isOnline then
						SquadRegroupExperimentation.logExposure()
						if not SquadRegroupExperimentation.getSquadRegroupEnabled() then
							return
						end
						local result
						result = GuiService:SendNotification({
							Title = localization.RegroupPromptTitle,
							Text = localization.RegroupPromptBody,
							Icon = icon,
							Buttons = {
								{
									Text = localization.Dismiss,
									ButtonType = Enum.NotificationButtonType.Secondary,
									OnActivated = function()
										squadExternalContract.fireSquadAnalytics(EventNames.SquadRegroupPromptClicked, {
											clientTimestamp = os.time(),
											squadId = squadId,
											initiatorId = initiatorId,
											gameInstanceId = item.gameId,
											rootPlaceId = item.rootPlaceId,
											placeId = item.placeId,
											universeId = item.universeId,
											playSessionId = RbxAnalyticsService:GetPlaySessionId(),
											button = SquadToastActionsAndStates.RegroupDismiss,
											entryPoint = SquadRegroupEntryPoint.ToastPrompt,
										})
										RegroupPromptNotificationState.dismissNotification(result)
										ref.current = false
									end,
								},
								{
									Text = localization.Join,
									ButtonType = Enum.NotificationButtonType.Primary,
									OnActivated = function()
										local rootPlaceId = item.rootPlaceId
										if squadExternalContract.createExperienceInvite == nil then
											Logger:warning(
												"SquadRegroupEventReceiver: Join clicked but createExperienceInvite was not supplied in the external contract"
											)
										elseif rootPlaceId == nil or rootPlaceId == "" then
											Logger:warning(
												"SquadRegroupEventReceiver: Join clicked but rootPlaceId is missing from local presence. localPresence={}",
												serializeTable(item)
											)
										else
											dispatch(
												squadExternalContract.createExperienceInvite(
													tostring(rootPlaceId),
													SquadExperienceInviteSource.Regroup
												)
											)
												:andThen(function(experienceInviteId)
													squadExternalContract.fireSquadAnalytics(
														EventNames.SquadRegroupPromptClicked,
														{
															clientTimestamp = os.time(),
															squadId = squadId,
															initiatorId = initiatorId,
															gameInstanceId = item.gameId,
															rootPlaceId = item.rootPlaceId,
															placeId = item.placeId,
															universeId = item.universeId,
															playSessionId = RbxAnalyticsService:GetPlaySessionId(),
															experienceInviteId = experienceInviteId,
															button = SquadToastActionsAndStates.RegroupJoin,
															entryPoint = SquadRegroupEntryPoint.ToastPrompt,
														}
													)
												end)
												:catch(function(err)
													Logger:warning(
														"SquadRegroupEventReceiver: createExperienceInvite failed. err={}",
														serializeTable(err)
													)
												end)
										end
										RegroupPromptNotificationState.dismissNotification(result)
										ref.current = false
									end,
								},
							},
						})
						ref.current = true
						RegroupPromptNotificationState.setActive(result, squadId)
						squadExternalContract.fireSquadAnalytics(EventNames.SquadRegroupPromptShown, {
							clientTimestamp = os.time(),
							squadId = squadId,
							initiatorId = initiatorId,
							gameInstanceId = item.gameId,
							rootPlaceId = item.rootPlaceId,
							placeId = item.placeId,
							universeId = item.universeId,
							playSessionId = RbxAnalyticsService:GetPlaySessionId(),
							entryPoint = SquadRegroupEntryPoint.ToastPrompt,
						})

						if squadId then
							dispatch(setRegroupPromptShown(squadId))
						end
						return
					end
				end
			end,
			v,
			{
				leading = false,
				trailing = true,
			}
		)
	end

	RealtimeDelivery.useRealtimeNamespace(Constants.PRESENCE_BULK_RTN_NAMESPACE, function(list)
		if type(list) ~= "table" then
			return
		end

		for _, item in ipairs(list) do
			local userId = item and item.UserId
			if userId ~= nil then
				local text = tostring(userId)

				if userIdSet[text] then
					local presenceReport = item and item.PresenceReport
					if presenceReport ~= nil then
						presenceStore.UpdateUserPresence(text, normalizePresenceRawData(presenceReport), {
							isUpdatedRealtime = true,
						})
					end
				end
			end
		end
	end, { dispatch, p.currentSquadId, userIdSet })

	RealtimeDelivery.useRealtimeConnectionStateChanged(
		Constants.PRESENCE_BULK_RTN_NAMESPACE,
		function(connectionState, flag)
			if connectionState == Enum.ConnectionState.Connected and flag then
				Logger:info("Connection re-established, fetching squad presences.")
				callback()
			end
		end,
		{ callback }
	)

	React.useEffect(function()
		if not ref.current then
			local entry = signalState[tostring(localUserId)]
			local id = entry and entry.universeId ~= "" and entry.universeId
				or entry and entry.gameId ~= "" and entry.gameId
				or nil

			local rbxthumb
			if id ~= nil then
				rbxthumb = getRbxthumbWithTypeSizeAndOptions(
					tostring(id),
					constants.RbxthumbTypes.GameIcon,
					128,
					false
				)
			end

			ref4.current(signalState, localUserId, p.currentSquadId, rbxthumb)
		end
	end, { signalState, localUserId, p.currentSquadId })

	return nil
end