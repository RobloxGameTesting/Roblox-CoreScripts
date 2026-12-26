local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")

local TouchEnabled = UserInputService.TouchEnabled

local parent = script.Parent
local components = parent.Components
local context = parent.context
local utils = parent.utils
local Logger = require(parent.Logger)
local toastNotificationHelper = require(utils.toastNotificationHelper)
local toastNotificationSessionizationHelper = require(utils.toastNotificationSessionizationHelper)
local parent2 = parent.Parent
local NotificationsCommon = require(parent2.NotificationsCommon)
local React = require(parent2.React)
local UIBlox = require(parent2.UIBlox)
local Cryo = require(parent2.Cryo)
local IsVRAppBuild = require(parent2.AppCommonLib).IsVRAppBuild
local isTenFootInterface = require(parent2.AppCommonLib).isTenFootInterface
local Responsive = require(parent2.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local useIsSpatial = Responsive.useIsSpatial
local ReactOtter = require(parent2.ReactOtter)

local LifecycleEvents = require(script.Parent.utils.LifecycleEvents)
local ToastNotificationProtocol = require(parent2.ToastNotificationsProtocol).ToastNotificationProtocol
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = UIBlox.Core.Style.useStyle
local SharedFlags = require(parent2.SharedFlags)

local analyticsService = require(parent.analytics.analyticsService)

local NotificationCardProvider = require(context.NotificationCardProvider)
local NotificationCard = require(components.NotificationCard)
local ToastNotificationSnoozeMenu = require(components.ToastNotificationSnoozeMenu)
local DeeplinkConfirmationModal = NotificationsCommon.DeeplinkConfirmationModal
local SwipeDetectionWrapper = require(components.SwipeDetectionWrapper)
local ToastVRWrapper = require(components.ToastVRWrapper)
local ClientNotificationWrapper = require(components.ClientNotificationWrapper)
local useKeyCodeHold = require(components.useKeyCodeHold)
local kind = require(parent.type)
local constants = require(parent.constants)
local JoinExperience = NotificationsCommon.JoinExperience
local FFlagNotificationDeeplinkTapListenersEnabled = NotificationsCommon.FFlagNotificationDeeplinkTapListenersEnabled

local deeplinkTapListeners =
	if FFlagNotificationDeeplinkTapListenersEnabled then NotificationsCommon.DeeplinkTapListeners else nil

local SpringAnimatedItem = UIBlox.Utility.SpringAnimatedItem
local iconsnavigationclose = Images["icons/navigation/close"]

local GetFFlagEnableChatNewMessage = SharedFlags.GetFFlagEnableChatNewMessage
local defineFastFlag = game:DefineFastFlag("EnableNotificationsToastTTLFix", false)

local default = require(parent.ToastNotificationSnoozeManager).default
local GetFStringPCGDKFilteredNotificationTypes = SharedFlags.GetFStringPCGDKFilteredNotificationTypes
local function GetIsFriendCommunicationRestricted() -- 1 equivalent call inferred from this helper
	return ThirdPartyUserService
		and ThirdPartyUserService:IsChatRestrictionSupported()
		and ThirdPartyUserService.FriendCommunicationRestrictionStatus ~= Enum.ChatRestrictionStatus.NotRestricted
end

local GetFFlagFilterSecurityAlertsVRToastEnabled = SharedFlags.GetFFlagFilterSecurityAlertsVRToastEnabled

local FFlagPioneerHideOtherGameInvites = SharedFlags.FFlagPioneerHideOtherGameInvites

local v = SharedFlags.FFlagPioneerHideOnlinePresenceToast and FFlagPioneerHideOtherGameInvites

local function getPioneerInviteFilter() -- 3 equivalent calls inferred from this helper
	return require(parent2.PioneerInviteFilter)
end

local function findShareLink(current)
	local content = current.content
	local state = content.states and content.states[content.currentState]
	if not state then
		return nil
	end
	for _, visualItem in ipairs(state.visualItems) do
		for _, v in pairs(visualItem) do
			if type(v) == "table" and v.actions then
				for _, action in ipairs(v.actions) do
					if
						action.actionType == kind.ActionTypeEnum.Deeplink
						and action.path
						and string.find(action.path, "navigation/share_links", 1, true)
					then
						return action.path
					end
				end
			end
		end
	end
	return nil
end

local defineFastFlag2 = game:DefineFastFlag("EnableDisplayLoggingForToastsFix", false)

local IXPServiceWrapper = require(parent2.IXPServiceWrapper).IXPServiceWrapper
local FFlagFriendshipNotifsUseSendrExperiment = SharedFlags.FFlagFriendshipNotifsUseSendrExperiment

local defineFastString = game:DefineFastString("FriendshipNotifsUseSendrLayerName", "Notification.Toast")
local defineFastString2 = game:DefineFastString("FRRToastPositionVariantKey", "frrToastPositionVariant")

local flag = false
local success
local result

local function getFRRToastPositionVariant() -- 2 equivalent calls inferred from this helper
	if FFlagFriendshipNotifsUseSendrExperiment and not flag then
		success, result = pcall(function()
			flag = true
			return IXPServiceWrapper:GetLayerData(defineFastString)
		end)
	end

	if success and result then
		return result[defineFastString2]
	end

	return nil
end

local springOptions = {
	frequency = 4,
	damping = 1,
}
local getDeviceOrientation = toastNotificationHelper.getDeviceOrientation
local getNotificationSize = toastNotificationHelper.getNotificationSize
local marshalNotificationData = toastNotificationHelper.marshalNotificationData
local calculateToastPosition = toastNotificationHelper.calculateToastPosition
local isToastToRight = toastNotificationHelper.isToastToRight
local calculateTimeRemaining = toastNotificationHelper.calculateTimeRemaining

local function ToastNotificationWrapper(props)
	local isCoreScript = props.renderLocation == kind.RenderLocationEnum.CoreScript
	local desktopDevice = toastNotificationHelper.isDesktopDevice()

	local v2 = if isCoreScript then constants.CardTopMargin.Experience else constants.CardTopMargin.App
	local default2 = ToastNotificationProtocol.default

	local function fn() -- 4 equivalent calls inferred from this helper
		return workspace.CurrentCamera.ViewportSize
	end

	local function fn2(isCoreScript: boolean): boolean -- 2 equivalent calls inferred from this helper
		return isCoreScript and fn().X < constants.CompactCardThreashold -- inferred equivalent call
	end

	local state, setState = React.useState(UserGameSettings.ReducedMotion)

	local size, setSize = React.useState(getNotificationSize(isCoreScript, fn().X)) -- inferred equivalent call
	local state2, setState2 = React.useState(getDeviceOrientation(fn())) -- inferred equivalent call

	local state3, setState3 = React.useState(if FFlagFriendshipNotifsUseSendrExperiment then fn() else nil) -- inferred equivalent call
	local state4, setState4 = React.useState(false)

	local notificationData, setNotificationData = React.useState(nil)

	local state5, setState5 = React.useState(nil)

	local animatedValues, setAnimatedValues = React.useState(
		calculateToastPosition(false, isToastToRight(state2), v2, state)
	)
	local state6, setState6 = React.useState(nil)
	local state7, setState7 = React.useState(nil)
	local isCompact, setIsCompact = React.useState(function()
		return fn2(isCoreScript) -- inferred equivalent call
	end)

	local state8, setState8 = React.useState(false)
	local isConfirmModalOpen, setIsConfirmModalOpen = React.useState(false)
	local state9, setState9 = React.useState(false)
	local ref = React.useRef(false)

	local ref2 = if FFlagPioneerHideOtherGameInvites then React.useRef({}) else nil

	local ref3 = if FFlagPioneerHideOtherGameInvites then React.useRef({}) else nil

	local ref4 = if FFlagPioneerHideOtherGameInvites then React.useRef(nil) else nil

	local state10, onHover = React.useState(false)
	local state11, setState10 = React.useState(false)
	local state12, onPause = React.useState(false)
	local state13, setState11 = React.useState({})
	local isSpatial = useIsSpatial()

	local isDirectional = usePreferredInput() == Responsive.Input.Directional

	local shouldAutoFocus, setShouldAutoFocus = React.useState(false)

	local result = React.useMemo(function()
		return not isDirectional or shouldAutoFocus or notificationData == nil
	end, { isDirectional, shouldAutoFocus, notificationData })

	React.useEffect(function()
		if not shouldAutoFocus then
			return
		end

		local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if gameProcessed then
				return
			end

			if input.KeyCode == Enum.KeyCode.ButtonB then
				setShouldAutoFocus(false)
			end
		end)

		return function()
			inputBeganConnection:Disconnect()
		end
	end, { shouldAutoFocus })

	local callback = React.useCallback(function()
		setShouldAutoFocus(true)
	end, {})
	local keyCodeHold = useKeyCodeHold(
		Enum.KeyCode.ButtonSelect,
		constants.SIGNAL_HOLD_INTENT_SECONDS,
		constants.SIGNAL_HOLD_COMPLETE_SECONDS,
		callback,
		result
	)
	local holdProgress = keyCodeHold.holdProgress
	local holding = keyCodeHold.holding

	local state14, setState12 = React.useState(Instance.new("BindableEvent"))
	local style = useStyle()

	local function fn3() -- 2 equivalent calls inferred from this helper
		local viewportSize = workspace.CurrentCamera.ViewportSize
		local deviceOrientation = getDeviceOrientation(viewportSize)
		local notificationSize = getNotificationSize(isCoreScript, viewportSize.X)
		setSize(notificationSize)
		setIsCompact(fn2(isCoreScript)) -- inferred equivalent call
		setState2(deviceOrientation)
	end

	local function fn4(p: string) -- 8 equivalent calls inferred from this helper
		default2:dismissNotification(p)
	end

	local isHover = state10 or state11
	local userId = Players and Players.LocalPlayer and Players.LocalPlayer.UserId or nil

	local function fn5(action_type: string, recipient_userid, data)
		if data == nil then
			return
		end

		Logger:info("NotificationType: {} with event: {}", data.notificationType, action_type)

		local eventStream = analyticsService.EventStream

		toastNotificationSessionizationHelper(action_type)

		local time_to_action_timestamp = 0
		if data and data.displayTimestamp then
			time_to_action_timestamp = DateTime.now().UnixTimestampMillis - data.displayTimestamp
		end

		toastNotificationHelper.fireEvent(
			eventStream,
			Cryo.Dictionary.join(
				{
					action_type = action_type,
					delivery_channel = constants.DeliveryChannel,
					notification_type = data and data.notificationType or nil,
					notification_id = data and data.id or nil,
					recipient_userid = recipient_userid or nil,
					recipient_universe_id = if isCoreScript then game and game.GameId else nil,
					client_destination =
						if isCoreScript then constants.Destinations.Experience else constants.Destinations.App,
					deliver_timestamp = data and data.deliverTimestamp or nil,
					snoozed = if data and data.notificationType
						then default:isSnoozedNotificationType(data.notificationType)
						else false,

					time_to_action_timestamp = time_to_action_timestamp,
					frr_toast_position_variant = if FFlagFriendshipNotifsUseSendrExperiment and data.notificationType == kind.NotificationTypeEnum.FriendRequestReceived
						then getFRRToastPositionVariant() -- inferred equivalent call
						else nil,
				},
				data and data.clientEventsPayload or {}
			)
		)
	end

	React.useEffect(function()
		local changedConnection = UserGameSettings.Changed:Connect(function(key)
			if key == "ReducedMotion" then
				local success, result = pcall(function()
					return UserGameSettings[key]
				end)

				if success then
					setState(result)
				end
			end
		end)

		return function()
			if changedConnection then
				changedConnection:Disconnect()
			end
		end
	end, { setState, UserGameSettings })

	local function closeCallback(flag: boolean)
		if not flag then
			fn5(kind.ToastNotificationActionsEnum.ModalCancel, userId, notificationData)
			setIsConfirmModalOpen(false)
		end
		if state14 then
			fn5(kind.ToastNotificationActionsEnum.ModalConfirm, userId, notificationData)
			state14:Fire(flag)
		end
	end

	local callback2 = React.useCallback(function()
		if state6 then
			task.cancel(state6)
		end
		setState6(nil)
	end, { state6 })

	local function fn6(p: string) -- 3 equivalent calls inferred from this helper
		fn4(p) -- inferred equivalent call
		setState5(nil)
		callback2()
	end

	local function fn7(p) -- 2 equivalent calls inferred from this helper
		local timeOnScreenMs = p.state and p.state.timeOnScreenMs
		if timeOnScreenMs then
			timeOnScreenMs /= 1000
		end

		return (timeOnScreenMs or constants.DefaultNotificationDisplayTime) + 1
	end

	local fn8 = if defineFastFlag
		then function(p: string, duration: number, data)
			callback2()
			local thread = task.delay(duration, function()
				if ref.current then
					callback2()
				else
					fn5(kind.ToastNotificationActionsEnum.Ignored, userId, data)
					if data and data.luaNotifInfo then
						GuiService:DismissNotification(p)
					else
						fn6(p) -- inferred equivalent call
					end
				end
			end)
			setState6(thread)
		end
		else React.useCallback(
			function(p: string, duration: number, data)
				callback2()
				local thread = task.delay(duration, function()
					if not state9 then
						fn5(kind.ToastNotificationActionsEnum.Ignored, userId, data)
						if data and data.luaNotifInfo then
							GuiService:DismissNotification(p)
						else
							fn6(p) -- inferred equivalent call
						end
					end
				end)
				setState6(thread)
			end,
			{ state9 }
		)

	local callback3 = React.useCallback(function()
		if notificationData and state5 and state5.id == notificationData.id then
			if notificationData.luaNotifInfo then
				GuiService:DismissNotification(notificationData.id)
			else
				fn6(notificationData.id) -- inferred equivalent call
			end
		end
	end, {
		notificationData,
		state5,
	})

	local function fn9() -- 1 equivalent call inferred from this helper
		fn5(kind.ToastNotificationActionsEnum.Dismissed, userId, notificationData)
		callback3()
		setState10(false)
	end

	local callback4 = React.useCallback(
		function()
			if isCoreScript and state14 then
				setIsConfirmModalOpen(true)
				return state14.Event:Wait()
			end
			return true
		end,
		{
			isCoreScript,
			state14,
		}
	)

	local function fn10() -- 1 equivalent call inferred from this helper
		if notificationData and state5 and not state6 then
			fn8(notificationData.id, fn7(notificationData), notificationData) -- inferred equivalent call
		end
	end

	local fn11 = if defineFastFlag
		then function(flag: boolean, ...)
			if flag then
				callback2()
			else
				fn10() -- inferred equivalent call
			end
		end
		else function(flag: boolean, callback, callback5)
			if flag then
				callback()
			else
				callback5()
			end
		end

	local callback5 = React.useCallback(function()
		for _, thread in ipairs(state13) do
			task.cancel(thread)
		end
	end, { state13 })

	React.useEffect(function()
		return function()
			callback5()
		end
	end, { callback5 })

	local callback6 = React.useCallback(
		function(node, data, flag: boolean?)
			if node.actionType == kind.ActionTypeEnum.Dismiss then
				callback3()
			elseif node.actionType == kind.ActionTypeEnum.Deeplink then
				if callback4() then
					if FFlagNotificationDeeplinkTapListenersEnabled and flag then
						deeplinkTapListeners.notify({
							notificationType = data and data.notificationType,
							notificationId = data and data.id,
							url = node.path or "",
							source = "toast",
							isInExperience = isCoreScript,
						})
					end
					local joinedExperience = JoinExperience(node.path or "", isCoreScript)
					if joinedExperience then
						setIsConfirmModalOpen(false)
						if data then
							fn4(data.id) -- inferred equivalent call
						end
					else
						fn5(
							kind.ToastNotificationActionsEnum.DeeplinkFailed,
							userId,
							data
						)
						callback3()
					end
				end
			elseif node.actionType == kind.ActionTypeEnum.VoltronBroadcast then
				local success, result = pcall(function()
					return HttpService:JSONDecode(node.parameters)
				end)

				if success then
					default2:voltronBroadcast(node.messageId, result)
				else
					Logger:warning("Invalid decoded payload for voltronBroadcast")
				end
			elseif
				node.actionType == kind.ActionTypeEnum.UpdateState
				and node.nextState ~= nil
				and node.nextState ~= ""
				and data
				and data.id
			then
				ToastNotificationProtocol:updateNotification(data.id, node.nextState)
			end
		end,
		{ callback3, callback4 }
	)

	local callback7 = React.useCallback(function(data)
		local function executeAllActions(actions) -- 2 equivalent calls inferred from this helper
			for _, action in ipairs(actions) do
				callback6(action, data)
			end
		end

		callback5()
		if data.timers then
			local threads = {}
			for _, timer in pairs(data.timers) do
				local timeRemaining = calculateTimeRemaining(
					timer,
					data.notificationReceivedTimestampMs,
					data.displayTimestamp
				)
				if timeRemaining > 0 then
					local thread = task.delay(timeRemaining / 1000, function()
						executeAllActions(timer.actions) -- inferred equivalent call
					end)
					table.insert(threads, thread)
				else
					executeAllActions(timer.actions) -- inferred equivalent call
				end
			end

			if #threads > 0 then
				setState11(threads)
			end
		end
	end, { callback6, callback5, calculateTimeRemaining })

	local handleActions = React.useCallback(
		function(visualItem)
			if state8 then
				return
			end
			setState8(true)
			if visualItem.eventName then
				fn5(visualItem.eventName, userId, notificationData)
			end

			if visualItem.actionEventParams and notificationData then
				LifecycleEvents:DispatchEvent(
					LifecycleEvents.ToastEvents.UserAction,
					notificationData.notificationType,
					{
						notificationData = notificationData,
						visualItem = visualItem,
						userActionType = "click",
						parameters = visualItem.actionEventParams,
					}
				)
			end

			if visualItem.actions and #visualItem.actions > 0 then
				for _, action in ipairs(visualItem.actions) do
					callback6(
						action,
						notificationData,
						if FFlagNotificationDeeplinkTapListenersEnabled then true else nil
					)
					if action.actionType == kind.ActionTypeEnum.Deeplink and callback4() then
						break
					end
				end
			end

			setState8(false)
		end,
		{
			notificationData,
			callback3,
			state8,
			callback4,
		}
	)

	local function fn12(state, kind2: string)
		state.displayTimestamp = DateTime.now().UnixTimestampMillis
		local fStringPCGDKFilteredNotificationTypes = GetFStringPCGDKFilteredNotificationTypes()

		if fStringPCGDKFilteredNotificationTypes[state.notificationType] and GetIsFriendCommunicationRestricted() then -- inferred equivalent call
			fn4(state.id) -- inferred equivalent call
			return
		end

		local action_type
		if kind2 == "update" then
			action_type = kind.ToastNotificationActionsEnum.Update
		else
			action_type = kind.ToastNotificationActionsEnum.Display
		end

		if defineFastFlag2 then
			if default:isSnoozedNotificationType(state.notificationType) then
				fn4(state.id) -- inferred equivalent call
				return
			end
			fn5(action_type, userId, state)
		else
			fn5(action_type, userId, state)

			if default:isSnoozedNotificationType(state.notificationType) then
				fn4(state.id) -- inferred equivalent call
				return
			end
		end

		setNotificationData(state)
		local result = fn7(state) -- inferred equivalent call
		fn8(state.id, result, state)
		if kind2 == "display" then
			callback7(state)
		end
		if state and state.luaNotifInfo then
			GuiService:OnNotificationDisplayed(state.id)
		end
		setState7(nil)
	end

	local function fn13(state, duration: number) -- 1 equivalent call inferred from this helper
		if state7 then
			task.cancel(state7)
		end
		local thread = task.delay(duration, function()
			fn12(state, "display")
			LifecycleEvents:DispatchEvent(LifecycleEvents.ToastEvents.Display, state.notificationType, state)
		end)
		setState7(thread)
	end

	local function fn14(current)
		if current and current.content and current.content.id ~= nil then
			local marshalNotificationData2 = marshalNotificationData(current)
			setState5(marshalNotificationData2)
			LifecycleEvents:DispatchEvent(
				LifecycleEvents.ToastEvents.AttemptDisplay,
				marshalNotificationData2.notificationType,
				marshalNotificationData2
			)
		else
			setState5(nil)
		end
	end

	local callback8 = React.useCallback(function(current)
		if
			isTenFootInterface()
			and current
			and current.notificationType ~= nil
			and current.notificationType ~= kind.NotificationTypeEnum.ClientNotification
		then
			return
		end

		if
			GetFFlagFilterSecurityAlertsVRToastEnabled()
			and isSpatial
			and current
			and current.notificationType ~= nil
			and current.notificationType == kind.NotificationTypeEnum.SecurityAlert
		then
			return
		end

		if
			current
			and current.notificationType == kind.NotificationTypeEnum.ChatNewMessage
			and not GetFFlagEnableChatNewMessage()
			and current.content
			and current.content.id
		then
			fn4(current.content.id) -- inferred equivalent call
		elseif
			v
			and current
			and current.content
			and current.content.id ~= nil
			and (current.notificationType or current.content.notificationType) == kind.NotificationTypeEnum.PresenceOnlineToast
			and getPioneerInviteFilter().isActive() -- inferred equivalent call
		then
			fn4(current.content.id) -- inferred equivalent call
		else
			if FFlagPioneerHideOtherGameInvites then
				ref4.current = current

				if
					current
					and current.notificationType == kind.NotificationTypeEnum.ExperienceInvitation
					and current.content
					and current.content.id ~= nil
					and not ref2.current[current.content.id]
					and getPioneerInviteFilter().isActive() -- inferred equivalent call
				then
					local id = current.content.id
					if ref3.current[id] then
						return
					end
					ref3.current[id] = true
					local shareLink = findShareLink(current)
					task.spawn(function()
						local shareLinkForCurrentGame = shareLink
							and getPioneerInviteFilter().isShareLinkForCurrentGame(shareLink) -- inferred equivalent call
						ref3.current[id] = nil
						if not shareLinkForCurrentGame then
							fn4(id) -- inferred equivalent call
							return
						end
						local current = ref4.current
						if current and current.content and current.content.id == id then
							ref2.current[id] = true
							fn14(current)
						end
					end)
					return
				end

				fn14(current)
				return
			end

			if current and current.content and current.content.id ~= nil then
				local marshalNotificationData2 = marshalNotificationData(current)
				setState5(marshalNotificationData2)
				LifecycleEvents:DispatchEvent(
					LifecycleEvents.ToastEvents.AttemptDisplay,
					marshalNotificationData2.notificationType,
					marshalNotificationData2
				)
			else
				setState5(nil)
			end
		end
	end, {})

	if FFlagPioneerHideOtherGameInvites then
		React.useEffect(function()
			return function()
				ref4.current = nil
			end
		end, {})
	end

	React.useEffect(function()
		if state5 then
			if notificationData and notificationData.id == state5.id then
				fn12(state5, "update")
				LifecycleEvents:DispatchEvent(
					LifecycleEvents.ToastEvents.Update,
					state5.notificationType,
					state5
				)
			else
				local displayNotificationDelay = constants.DisplayNotificationDelay

				if state5.luaNotifInfo ~= nil then
					if notificationData then
						displayNotificationDelay = 1 / springOptions.frequency
					else
						displayNotificationDelay = 0
					end
				end

				fn13(state5, displayNotificationDelay) -- inferred equivalent call
			end
		end
	end, { state5 })

	React.useEffect(function()
		local v = state5 and notificationData and state5.id == notificationData.id or false

		setState4(v)
		if v == false then
			setShouldAutoFocus(false)
		end
	end, {
		state5,
		notificationData,
	})

	React.useEffect(
		function()
			local current = state4 and (state8 or state10 or state11 or state12 or shouldAutoFocus or holding)
			setState9(current)

			if defineFastFlag then
				ref.current = current
			end
		end,
		{
			state4,
			state8,
			state10,
			state11,
			state12,
			shouldAutoFocus,
			holding,
		}
	)

	React.useEffect(function()
		if defineFastFlag then
			fn11(state9)
		else
			fn11(state9, callback2, fn10)
		end
	end, { state9 })

	local groupTransparency, fn15 = ReactOtter.useAnimatedBinding(1, function()
		if not state4 then
			setNotificationData(nil)
			callback5()
		end
	end)

	React.useEffect(function()
		fn15(ReactOtter.spring(if state4 then 0 else 1, springOptions))
	end, { state4, fn15 })

	React.useEffect(
		function()
			local toastPosition

			if FFlagFriendshipNotifsUseSendrExperiment then
				local text = notificationData
					and notificationData.notificationType == kind.NotificationTypeEnum.FriendRequestReceived
					and getFRRToastPositionVariant() == "legacyBottomRight" -- inferred equivalent call
					and "legacyBottomRight"
					or nil

				toastPosition = calculateToastPosition(
					state4,
					isToastToRight(state2),
					v2,
					state,
					text,
					state3
				)
			else
				toastPosition = calculateToastPosition(
					state4,
					isToastToRight(state2),
					v2,
					state
				)
			end
			setAnimatedValues(toastPosition)
		end,
		{
			state2,
			state4,
			state,
			if FFlagFriendshipNotifsUseSendrExperiment then notificationData else nil,
			if FFlagFriendshipNotifsUseSendrExperiment then v2 else nil,
			if FFlagFriendshipNotifsUseSendrExperiment then state3 else nil,
		}
	)

	React.useEffect(function()
		fn3() -- inferred equivalent call
		local viewportSizeChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize")
			:Connect(function()
				fn3() -- inferred equivalent call
				if FFlagFriendshipNotifsUseSendrExperiment then
					setState3(workspace.CurrentCamera.ViewportSize)
				end
			end)

		return function()
			if viewportSizeChangedConnection then
				viewportSizeChangedConnection:Disconnect()
			end
		end
	end, {})

	React.useEffect(function()
		return function()
			if state7 then
				task.cancel(state7)
			end
			if state6 then
				task.cancel(state6)
			end
			if state14 then
				setState12(nil)
				state14:Fire(false)
				state14:Destroy()
			end
		end
	end, {})

	React.useEffect(function()
		task.delay(0, function()
			local list
			if isCoreScript then
				list = {
					kind.ChannelListEnum.Experience,
					kind.ChannelListEnum.Dual,
				}
			else
				list = {
					kind.ChannelListEnum.App,
					kind.ChannelListEnum.Dual,
				}
			end

			if desktopDevice then
				table.insert(list, kind.ChannelListEnum.Desktop)
			end

			default2:setupNotifications(list)
		end)
	end, {})

	React.useEffect(function()
		local connection = default2:listenToDisplayNotification(callback8)
		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { callback8 })

	local isVRAppBuild = IsVRAppBuild()

	local v3 = state4 or not isVRAppBuild
	local v4 = isHover and not TouchEnabled and not isVRAppBuild and state4

	local element = React.createElement("TextButton", {
		ZIndex = 2,
		LayoutOrder = 1,
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.new(0, constants.CardSizeDefault.closeButton, 0, constants.CardSizeDefault.closeButton),
		Position = UDim2.new(0, -10, 0, -10),
		BackgroundTransparency = style.Theme.BackgroundUIDefault.Transparency,
		BackgroundColor3 = style.Theme.BackgroundUIDefault.Color,
		Text = "",
		[React.Event.Activated] = fn9,
		[React.Event.MouseEnter] = function()
			setState10(true)
		end,
		[React.Event.MouseLeave] = function()
			setState10(false)
		end,
	}, {
		Border = React.createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = style.Theme.UIDefault.Color,
		}),
		UICorner = React.createElement("UICorner", {
			CornerRadius = constants.DefaultCardCloseButtonCornerRadius,
		}),
		CloseButtonIcon = React.createElement(ImageSetLabel, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, constants.CardSizeDefault.closeIcon, 0, constants.CardSizeDefault.closeIcon),

			Image = iconsnavigationclose,
			ImageColor3 = style.Theme.SystemPrimaryDefault.Color,
		}),
	})

	local element2 = React.useMemo(
		function()
			return React.createElement(SpringAnimatedItem.AnimatedFrame, {
				regularProps = {
					ClipsDescendants = false,
					Size = size,
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Active = true,
					Visible = v3 and notificationData ~= nil,
					[React.Event.MouseEnter] = function()
						fn5(
							kind.ToastNotificationActionsEnum.Hover,
							userId,
							notificationData
						)
						onHover(true)
					end,
					[React.Event.MouseLeave] = function()
						onHover(false)
					end,
				},
				animatedValues = animatedValues,
				springOptions = springOptions,
				mapValuesToProps = function(data)
					return {
						Position = if isVRAppBuild
							then UDim2.new(0.5, 0, 0.5, 0)
							else UDim2.new(
								data.positionX,
								data.positionXOffset,
								data.positionY,
								data.positionYOffset
							),
						AnchorPoint =
							if isVRAppBuild then Vector2.new(0.5, 0.5) else Vector2.new(data.anchorX, data.anchorY),
					}
				end,
				onComplete = function()
					if not state4 then
						setNotificationData(nil)
						callback5()
					end
				end,
			}, {
				SwipeDetector = React.createElement(SwipeDetectionWrapper, {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					swipeEnabled = state4,
					swipeCallback = function(swipeDirection)
						if swipeDirection == Enum.SwipeDirection.Up or swipeDirection == Enum.SwipeDirection.Right then
							fn9() -- inferred equivalent call
						end
					end,
				}, {
					NotificationProvider = if notificationData and notificationData.luaNotifInfo and notificationData.id
						then React.createElement(ClientNotificationWrapper, {
							notificationInfo = notificationData.luaNotifInfo,
							notificationId = notificationData.id,
							onPause = onPause,
							onHover = onHover,
							width = size.X,
						}, {
							ToastCloseButton = if v4 then element else nil,
						})
						else React.createElement(NotificationCardProvider, {
							state = notificationData and notificationData.state,
							isCompact = isCompact,
							handleActions = handleActions,
							notificationReceivedTimestampMs = notificationData
								and notificationData.notificationReceivedTimestampMs,
							timers = notificationData and notificationData.timers,
							displayTimestampMs = notificationData and notificationData.displayTimestamp,
						}, {
							NotificationCardCanvasGroup = if notificationData
								then React.createElement("CanvasGroup", {
									AutomaticSize = Enum.AutomaticSize.Y,
									Size = size,
									BackgroundTransparency = 1,
									GroupTransparency = groupTransparency,
									LayoutOrder = 2,
								}, {
									NotificationCard = React.createElement(NotificationCard, {
										isHover = isHover,
										shouldAutoFocus = shouldAutoFocus,
										showHoldButton = isDirectional,
										holdProgress = holdProgress,
									}),
								})
								else nil,

							ToastCloseButton = if v4 then element else nil,
						}),
				}),
			})
		end,
		{
			constants,
			style,
			notificationData,
			v3,
			state4,
			isCompact,
			v4,
			isHover,
			animatedValues,
			fn9,
			onHover,
			setState10,
			handleActions,
		}
	)

	if isVRAppBuild then
		return React.createElement(ToastVRWrapper, {
			isConfirmModalOpen = isConfirmModalOpen,
			isToastOpen = state4,
			isCoreScript = isCoreScript,
			ToastComponent = element2,
			ToastNotificationSnoozeMenu = React.createElement(ToastNotificationSnoozeMenu),
			ConfirmationModalComponent = React.createElement(DeeplinkConfirmationModal, {
				closeCallback = closeCallback,
				backgroundTransparency = 1,
			}),
		})
	end

	return React.createElement("ScreenGui", {
		DisplayOrder = props.displayOrder,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, {
		Toast = element2,
		ToastNotificationSnoozeMenu = React.createElement(ToastNotificationSnoozeMenu),
		DeeplinkConfirmationModal = isConfirmModalOpen
			and React.createElement(DeeplinkConfirmationModal, { closeCallback = closeCallback }),
	})
end

return ToastNotificationWrapper