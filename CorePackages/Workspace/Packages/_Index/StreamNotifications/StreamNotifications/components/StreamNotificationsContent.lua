local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local components = StreamNotifications.components

local parent = StreamNotifications.Parent
local constants = require(StreamNotifications.constants)
local Cryo = require(parent.Cryo)
local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest
local EventIngestService = game:GetService("EventIngestService")
local object = eventIngest.new(EventIngestService)
local SessionService = game:GetService("SessionService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")

local EmptyNotifications = require(components.EmptyNotifications)
local MetaActionsMenu = require(components.MetaActionsMenu)
local StreamNotificationAnimationWrapper = require(components.StreamNotificationAnimationWrapper)
local StreamNotificationBundleWrapper = require(components.StreamNotificationBundleWrapper)
local StreamNotificationsContentPage = require(components.StreamNotificationsContentPage)
local fetchStreamNotificationsContentPage = require(StreamNotifications.ContentPage.fetchStreamNotificationsContentPage)
local usePushPermissionClientAttributes = require(StreamNotifications.ContentPage.usePushPermissionClientAttributes)
local StreamPromptsBannerSlot = require(StreamNotifications.StreamPromptsBannerSlot)

local React = require(parent.React)
local NotificationsCommon = require(parent.NotificationsCommon)
local JoinExperience = NotificationsCommon.JoinExperience
local kind = NotificationsCommon.type
local NotificationHelper = NotificationsCommon.NotificationHelper
local FFlagNotificationDeeplinkTapListenersEnabled = NotificationsCommon.FFlagNotificationDeeplinkTapListenersEnabled

local deeplinkTapListeners =
	if FFlagNotificationDeeplinkTapListenersEnabled then NotificationsCommon.DeeplinkTapListeners else nil

local EnumStreamNotificationsDisplayState = require(StreamNotifications.EnumStreamNotificationsDisplayState)
local EnumStreamNotificationsLoadingMoreState = require(StreamNotifications.EnumStreamNotificationsLoadingMoreState)

local HttpRequest = require(parent.HttpRequest)
local FFlagLuaAppDefaultHttpRetry = require(parent.SharedFlags).FFlagLuaAppDefaultHttpRetry
local config = HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.HttpRbxApi,
	maxRetryCount =
		if FFlagLuaAppDefaultHttpRetry then game:DefineFastInt("StreamNotificationsContentHttpRetryCount", 4) else nil,
})

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local useStyle = UIBlox.Core.Style.useStyle

local useClientTriggerEventHandler = require(StreamNotifications.eventHandler.useClientTriggerEventHandler)

local getStreamNotifications = require(StreamNotifications.utils.getStreamNotifications)
local clearUnreadNotifications = require(StreamNotifications.utils.clearUnreadNotifications)
local postNotificationsApi = require(StreamNotifications.utils.postNotificationsApi)
local postReportNotification = require(StreamNotifications.utils.postReportNotification)
local reportEvent = require(StreamNotifications.utils.reportEvent)
local sortNotifications = require(StreamNotifications.utils.sortNotifications)

local EventStream = require(StreamNotifications.analytics.analyticsService).EventStream
local analyticsConstants = require(StreamNotifications.analytics.analyticsConstants)

local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)

local defineFastFlag = game:DefineFastFlag("LuaAppNewStreamNotificationsLogFix", false)
local FFlagStreamNotificationFixInitialPageFill = require(StreamNotifications.Flags.FFlagStreamNotificationFixInitialPageFill)
local FFlagStreamNotificationsSduiContentPage = require(StreamNotifications.Flags.FFlagStreamNotificationsSduiContentPage)

local SharedFlags = require(parent.SharedFlags)
local GetFStringPCGDKFilteredNotificationTypes = SharedFlags.GetFStringPCGDKFilteredNotificationTypes
local FFlagStreamNotificationsStandardizeClickEvents = SharedFlags.FFlagStreamNotificationsStandardizeClickEvents

local FFlagStreamNotificationImpressionLogging = SharedFlags.FFlagStreamNotificationImpressionLogging
local FFlagNotificationStreamPromptsHandlerEnabled = SharedFlags.FFlagNotificationStreamPromptsHandlerEnabled
local FrameBoundsImpressionsTracker = require(parent.Impressions).FrameBoundsImpressionsTracker

local function GetIsFriendCommunicationRestricted() -- 1 equivalent call inferred from this helper
	return ThirdPartyUserService
		and ThirdPartyUserService:IsChatRestrictionSupported()
		and ThirdPartyUserService.FriendCommunicationRestrictionStatus ~= Enum.ChatRestrictionStatus.NotRestricted
end

local StreamNotificationDropdownExperimentation = require(StreamNotifications.StreamNotificationDropdownExperimentation)

local function createImpressionSignal()
	local bindableEvent = Instance.new("BindableEvent")
	return {
		connect = function(_, onEvent)
			return bindableEvent.Event:Connect(onEvent)
		end,
		fire = function()
			bindableEvent:Fire()
		end,
		destroy = function()
			bindableEvent:Destroy()
		end,
	}
end

local function StreamNotificationsContent(props)
	local style = useStyle()
	local dropdownEnabled = StreamNotificationDropdownExperimentation.getDropdownEnabled()
	local dispatch = useDispatch()
	local clientTriggerEventHandler = useClientTriggerEventHandler()

	local state, setState = React.useState({})

	local activeNotification, setActiveNotification = React.useState(nil)

	local displayState, setDisplayState = React.useState(EnumStreamNotificationsDisplayState.Initializing)

	local fn

	local fn2

	local closeNotificationDisplay

	local showOverlay = props.showOverlay or function(_: boolean) end

	local ref = React.useRef(EnumStreamNotificationsLoadingMoreState.Loading)
	local state2, setState2 = React.useState(EnumStreamNotificationsLoadingMoreState.Loading)
	local ref2 = React.useRef(0)

	local ref3 = React.useRef({})
	local ref4 = React.useRef(0)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(
		if FFlagStreamNotificationImpressionLogging then createImpressionSignal() else nil
	)

	local y = if UserInputService.StatusBarSize then UserInputService.StatusBarSize.Y else 0
	local yOffset = constants.Modal.HeaderHeight + y

	local result = React.useMemo(function()
		if not FFlagStreamNotificationImpressionLogging then
			return { byNotificationId = {}, byIndex = {} }
		end

		local byNotificationId = {}
		local byIndex = {}
		local bundlePositionsByBundleKey = {}

		for impressionIndex, notification in ipairs(state) do
			if notification.notificationSourceType == "Sendr" then
				local bundleKey = notification.content.bundleKey
				local bundlePosition
				if bundleKey and bundleKey ~= "" then
					bundlePosition = (bundlePositionsByBundleKey[bundleKey] or 0) + 1
					bundlePositionsByBundleKey[bundleKey] = bundlePosition
				end

				local v = {
					impressionIndex = impressionIndex,
					bundlePosition = bundlePosition,
					notification = notification,
				}
				byIndex[impressionIndex] = v
				if notification.id then
					byNotificationId[notification.id] = v
				end
			end
		end

		return {
			byNotificationId = byNotificationId,
			byIndex = byIndex,
		}
	end, { state })

	local clientAttributes = if FFlagStreamNotificationsSduiContentPage or FFlagNotificationStreamPromptsHandlerEnabled
		then usePushPermissionClientAttributes()
		else nil

	React.useEffect(function()
		fn()
	end, {})

	React.useEffect(function()
		if not FFlagStreamNotificationsSduiContentPage or clientAttributes == nil then
			return
		end
		fetchStreamNotificationsContentPage(clientAttributes)
	end, { clientAttributes })

	React.useEffect(function()
		if not FFlagStreamNotificationImpressionLogging then
			return
		end
		return function()
			if ref6.current then
				ref6.current:destroy()
			end
		end
	end, {})

	local function fn3(current: string) -- 3 equivalent calls inferred from this helper
		ref.current = current
		setState2(current)
	end

	fn = function()
		if ref.current == EnumStreamNotificationsLoadingMoreState.NoMoreNotifications then
			return
		end

		fn3(EnumStreamNotificationsLoadingMoreState.Loading) -- inferred equivalent call
		getStreamNotifications(config, constants.DefaultMaxRows, ref2.current)
			:andThen(function(list)
				list = sortNotifications(list)
				local fStringPCGDKFilteredNotificationTypes = GetFStringPCGDKFilteredNotificationTypes()
				local list2 = {}

				for _, item in ipairs(list) do
					if
						not fStringPCGDKFilteredNotificationTypes[item.content.notificationType]
						or not GetIsFriendCommunicationRestricted() -- inferred equivalent call
					then
						table.insert(list2, item)
					end
				end

				list = list2

				if list and #list > 0 then
					if FFlagStreamNotificationFixInitialPageFill then
						for _, item in ipairs(list) do
							if item.notificationSourceType == "Sendr" then
								local bundleKey = item.content.bundleKey
								local key = if bundleKey and bundleKey ~= "" then bundleKey else item.id
								if key and not ref3.current[key] then
									ref3.current[key] = true
									ref4.current += 1
								end
							end
						end
					end

					setState(function(p)
						local joined = Cryo.List.join(p, list)
						return joined
					end)
					fn3(EnumStreamNotificationsLoadingMoreState.Default) -- inferred equivalent call

					for _, item in ipairs(list) do
						NotificationHelper.fireEvent(
							EventStream,
							analyticsConstants.Context.fetched,
							analyticsConstants.EventNames.notificationRetrieved,
							Cryo.Dictionary.join(item.content.clientEventsPayload or {}, {
								sendrVersion = constants.SENDRVersion,
								notificationType = item.content.notificationType or nil,
								notificationId = item.id or nil,
								notificationState = FFlagStreamNotificationsStandardizeClickEvents
									and item.content.currentState
									or nil,
							})
						)
					end
				else
					fn3(EnumStreamNotificationsLoadingMoreState.NoMoreNotifications) -- inferred equivalent call
				end
				setDisplayState(EnumStreamNotificationsDisplayState.Default)
				clearUnreadNotifications(config)
				local current = tonumber(ref2.current) or 0
				ref2.current = current + constants.DefaultMaxRows
				if FFlagStreamNotificationFixInitialPageFill then
					if ref4.current < constants.DefaultMaxRows then
						fn()
					end
				elseif state and #state < constants.DefaultMaxRows then
					fn()
				end
			end)
			:catch(function(_)
				setDisplayState(EnumStreamNotificationsDisplayState.ErrorRetrieving)
			end)
	end

	local function fn4(nextState: string, p)
		if dropdownEnabled then
			props.displayStream(false)
		end

		local function onSubmit()
			postReportNotification(config, p.id)
				:andThen(function(_) end)
				:catch(function(_) end)

			fn2(nextState, p)
			if not dropdownEnabled then
				props.setDisplayScreenGuiEnabled(true)
			end
			setDisplayState(EnumStreamNotificationsDisplayState.Default)
		end

		local function fn5() -- 1 equivalent call inferred from this helper
			if dropdownEnabled then
				props.displayStream(true)
			else
				props.setDisplayScreenGuiEnabled(true)
			end
			setDisplayState(EnumStreamNotificationsDisplayState.Default)
		end
		dispatch(OpenDynamicAbuseReport({
			abuseVector = AbuseVector.Notifications,
			targetId = p.id,
			onSubmit = onSubmit,
			onClose = function()
				dispatch(closeCentralOverlay())
				fn5() -- inferred equivalent call
			end,
		}))
	end

	local function fn5(id: string?) -- 1 equivalent call inferred from this helper
		closeNotificationDisplay()
		if state and id then
			local mapped = Cryo.List.map(state, function(state)
				if state.id == id then
					state.dismiss = true
				end
				return state
			end)
			setState(mapped)
		end
	end

	local finishDismissNotification = React.useCallback(function(id: string)
		if state and id then
			local filtered = Cryo.List.filter(state, function(p)
				return p.id ~= id and p.dismiss ~= true
			end)
			setState(filtered)
		end
	end)

	local sendImpressions = React.useCallback(function(list)
		if not FFlagStreamNotificationImpressionLogging then
			return
		end
		for _, item in ipairs(list) do
			local entry = result.byIndex[item]
			local notification = if entry then entry.notification else nil
			if notification then
				NotificationHelper.fireEvent(
					EventStream,
					analyticsConstants.Context.impression,
					analyticsConstants.EventNames.notificationImpression,
					Cryo.Dictionary.join(notification.content.clientEventsPayload or {}, {
						sendrVersion = constants.SENDRVersion,
						notificationType = notification.content.notificationType or nil,
						notificationId = notification.id or nil,
						notificationState = FFlagStreamNotificationsStandardizeClickEvents
							and notification.content.currentState
							or nil,

						bundlePosition = entry.bundlePosition or nil,
						bundleKey = notification.content.bundleKey or nil,
					})
				)
			end
		end
	end, { result })

	local handleActions = React.useCallback(
		function(data, p)
			local v = p or activeNotification
			setActiveNotification(v)
			NotificationHelper.fireEvent(
				EventStream,
				analyticsConstants.Context.click,
				data.eventName or "",
				Cryo.Dictionary.join(data.clientEventsPayload or {}, {
					notifType = if FFlagStreamNotificationsStandardizeClickEvents then nil
						elseif defineFastFlag then v and v.content and v.content.notificationType
						else nil,

					notifId = if FFlagStreamNotificationsStandardizeClickEvents then nil
						elseif defineFastFlag then v and v.id
						else nil,

					notificationType = if FFlagStreamNotificationsStandardizeClickEvents
						then v and v.content and v.content.notificationType
						else nil,

					notificationId = if FFlagStreamNotificationsStandardizeClickEvents then v and v.id else nil,

					notificationState = if FFlagStreamNotificationsStandardizeClickEvents
						then v and v.content and v.content.currentState
						else nil,

					visualItemType = data.visualItemType or nil,
					visualItemName = data.visualItemName or nil,
					sendrVersion = constants.SENDRVersion,
				})
			)

			if data.actions and #data.actions > 0 and v then
				for _, action in ipairs(data.actions) do
					if action.actionType then
						if action.actionType == kind.ActionTypeEnum.Deeplink then
							if FFlagNotificationDeeplinkTapListenersEnabled then
								deeplinkTapListeners.notify({
									notificationType = v.content and v.content.notificationType,
									notificationId = v.id,
									url = action.path or "",
									source = "stream",
									isInExperience = false,
								})
							end

							local joinedExperience = JoinExperience(action.path, false)
							if joinedExperience then
								props.displayStream(false)
								SessionService:SetSession(
									constants.StreamSessionStructuralIdentifier.Level1,
									constants.StreamSessionStructuralIdentifier.StreamNotification,
									constants.StreamSessionStructuralIdentifier.StreamNotification
								)
								SessionService:SetMetadata(
									constants.StreamSessionStructuralIdentifier.StreamNotification,
									constants.StreamSessionStructuralIdentifier.DeleteOnGameLeave,
									"True"
								)
								reportEvent(object, {
									action_type = action.actionType,
									delivery_channel = constants.DeliveryChannel,
									notification_type = v.notificationSourceType,
									notification_id = v.id,
								})
							end
						elseif action.actionType == kind.ActionTypeEnum.NotificationApi then
							local id = v and v.id or nil
							local path = action.path or nil
							postNotificationsApi(config, id, path)
								:andThen(function(_)
									if action.nextState ~= nil and action.nextState ~= "" then
										fn2(action.nextState, v)
									end
								end)
								:catch(function(_) end)
							closeNotificationDisplay()
						elseif action.actionType == kind.ActionTypeEnum.Report then
							setDisplayState(EnumStreamNotificationsDisplayState.AbuseReport)
							fn4(action.nextState, v)
						elseif action.actionType == kind.ActionTypeEnum.Dismiss then
							fn5(v.id) -- inferred equivalent call
						elseif action.actionType == kind.ActionTypeEnum.ClientTrigger then
							if action.path == "TrustedContactsDoubleOptInModal" then
								props.displayStream(false)
							end
							clientTriggerEventHandler(action.path, {
								clientEventsPayload = v.content.clientEventsPayload,
								callback = function()
									fn2(action.nextState, v)
								end,
							})
						end
					end
				end
			end
		end
	)

	local function openMetaActions(p)
		setActiveNotification(p)
		setDisplayState(EnumStreamNotificationsDisplayState.MetaActions)
		NotificationHelper.fireEvent(
			EventStream,
			analyticsConstants.Context.click,
			analyticsConstants.EventNames.openMetaActions,
			{
				visualItemType = NotificationsCommon.type.VisualItemTypeEnum.MetaAction,
				sendrVersion = constants.SENDRVersion,
				notificationState = FFlagStreamNotificationsStandardizeClickEvents
					and p
					and p.content
					and p.content.currentState
					or nil,
			}
		)
	end

	closeNotificationDisplay = function()
		showOverlay(true)
		setActiveNotification(nil)
		if displayState == EnumStreamNotificationsDisplayState.MetaActions then
			NotificationHelper.fireEvent(
				EventStream,
				analyticsConstants.Context.click,
				analyticsConstants.EventNames.closeMetaActions,
				{
					visualItemType = NotificationsCommon.type.VisualItemTypeEnum.MetaAction,
					sendrVersion = constants.SENDRVersion,
				}
			)
		end
		setDisplayState(EnumStreamNotificationsDisplayState.Default)
	end

	fn2 = function(currentState: string, p)
		local states = {}
		if state and p then
			for _, state3 in ipairs(state) do
				if state3.id == p.id then
					state3.content.currentState = currentState
				end
				table.insert(states, state3)
			end
		end
		setState(states)
	end

	local element = React.useMemo(function()
		return React.createElement(MetaActionsMenu, {
			displayState = displayState,
			activeNotification = activeNotification,
			isSmallScreen = props.isSmallScreen,
			handleActions = handleActions,
			closeNotificationDisplay = closeNotificationDisplay,
		})
	end, { displayState, activeNotification })

	local notifications = React.useMemo(function()
		if displayState == EnumStreamNotificationsDisplayState.Initializing then
			return React.createElement(Loading, {
				size = IconSize.Large,
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
			})
		end

		if state and #state > 0 then
			local children = ({})
			children.UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = if dropdownEnabled then UDim.new(0, constants.Dropdown.CardGap) else nil,
			})
			if dropdownEnabled then
				children.UIPadding = React.createElement("UIPadding", {
					PaddingRight = UDim.new(0, constants.Dropdown.ScrollBarThickness),
				})
			end
			if FFlagStreamNotificationsSduiContentPage then
				children.SduiContentPage = React.createElement(StreamNotificationsContentPage, { LayoutOrder = 0 })
			end

			local flag = false

			local notifications = {}

			for _, state3 in ipairs(state) do
				if state3.notificationSourceType == "Sendr" then
					flag = true

					local bundleKey = state3.content.bundleKey
					if bundleKey and bundleKey ~= "" then
						if notifications[bundleKey] then
							table.insert(notifications[bundleKey], state3)
						else
							notifications[bundleKey] = { state3 }
						end
					end
				end
			end

			for layoutOrder, notification in ipairs(state) do
				if notification.notificationSourceType == "Sendr" then
					local bundleKey = notification.content.bundleKey

					if bundleKey and bundleKey ~= "" and #notifications[bundleKey] > 1 then
						if not children[bundleKey] then
							children[bundleKey] = React.createElement(
								StreamNotificationBundleWrapper,
								{
									layoutOrder = layoutOrder,
									notifications = notifications[bundleKey],
									finishDismissNotification = finishDismissNotification,
									handleActions = handleActions,
									openMetaActions = openMetaActions,
									impressionsTag = FFlagStreamNotificationImpressionLogging
										and "StreamNotificationImpression"
										or nil,

									impressionMetadataByNotificationId = if FFlagStreamNotificationImpressionLogging
										then result.byNotificationId
										else nil,
								},
								{}
							)
						end
					else
						local v
						if FFlagStreamNotificationImpressionLogging then
							v = result.byNotificationId[notification.id]
						end

						children[notification.id] = React.createElement(
							StreamNotificationAnimationWrapper,
							{
								layoutOrder = layoutOrder,
								notification = notification,
								finishDismissNotification = finishDismissNotification,
								handleActions = handleActions,
								openMetaActions = openMetaActions,
								collapsed = false,
								impressionsTag = FFlagStreamNotificationImpressionLogging
									and "StreamNotificationImpression"
									or nil,

								impressionIndex = FFlagStreamNotificationImpressionLogging and v and v.impressionIndex
									or nil,
							},
							{}
						)
					end
				end
			end

			if ref.current == EnumStreamNotificationsLoadingMoreState.Loading then
				children.LoadingMore = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, constants.LoadingMoreNotifications.Size),
					BackgroundTransparency = 1,
					LayoutOrder = math.huge,
				}, {
					LoadingMoreSpinner = React.createElement(Loading, {
						size = IconSize.Small,
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
					}),
				})
			end

			if flag then
				return React.createElement("Frame", {
					Size = if dropdownEnabled then UDim2.new(1, 0, 0, 0) else UDim2.new(1, 0, 0, -yOffset),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				}, children)
			end
		end

		if FFlagStreamNotificationsSduiContentPage then
			return React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
				}),
				SduiContentPage = React.createElement(StreamNotificationsContentPage, { LayoutOrder = 1 }),

				EmptyState = React.createElement("Frame", {
					Size = UDim2.fromScale(1, 0),
					BackgroundTransparency = 1,
					LayoutOrder = 2,
				}, {
					UIFlexItem = React.createElement("UIFlexItem", {
						FlexMode = Enum.UIFlexMode.Fill,
					}),
					EmptyNotifications = React.createElement(EmptyNotifications),
				}),
			})
		end
		return React.createElement(EmptyNotifications)
	end, { state, displayState, state2, dropdownEnabled, result })

	local function fn6(scrollingFrame)
		local y = scrollingFrame.AbsoluteCanvasSize.Y
		local y2 = scrollingFrame.AbsoluteWindowSize.Y
		local y3 = scrollingFrame.CanvasPosition.Y

		if y2 == 0 or y == 0 or displayState ~= EnumStreamNotificationsDisplayState.Default then
			return
		end

		if FFlagStreamNotificationImpressionLogging and ref6.current then
			ref6.current:fire()
		end

		local difference = y - y2

		local triggerDistance = constants.LoadingMoreNotifications.TriggerDistance

		if y3 >= difference - triggerDistance and ref.current == EnumStreamNotificationsLoadingMoreState.Default then
			fn()
		end
	end

	local children = notifications
	if FFlagNotificationStreamPromptsHandlerEnabled then
		children = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
			}),
			PromptsBanner = React.createElement("Frame", {
				LayoutOrder = 0,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, {
				Banner = React.createElement(StreamPromptsBannerSlot.get(), {
					clientAttributes = clientAttributes,
					bottomPadding = if dropdownEnabled then constants.Dropdown.CardGap else constants.DefaultPadding,
				}),
			}),
			Content = React.createElement("Frame", {
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
			}, {
				UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Grow }),
				Notifications = notifications,
			}),
		})
	end

	local y2 = if UserInputService.BottomBarSize then UserInputService.BottomBarSize.Y else 0
	local bottom = if GuiService:GetSafeZoneOffsets() then GuiService:GetSafeZoneOffsets().bottom else 0
	local v = if props.isSmallScreen then math.max(y2, bottom) else 0

	if dropdownEnabled then
		return React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			ClipsDescendants = true,
		}, {
			MetaActionsOpen = React.createElement("TextButton", {
				Size = UDim2.new(1, 0, 1, 0),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Visible = displayState == EnumStreamNotificationsDisplayState.MetaActions,
				BackgroundTransparency = style.Theme.Overlay.Transparency,
				BackgroundColor3 = style.Theme.Overlay.Color,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
				[React.Event.Activated] = closeNotificationDisplay,
				BorderSizePixel = 0,
				Selectable = false,
			}, { element }),
			NotificationsList = React.createElement("ScrollingFrame", {
				Size = UDim2.new(
					1,
					0,
					0,
					(props.dropdownHeight or constants.Dropdown.MaxHeight)
						- constants.Dropdown.HeaderMinHeight
						- constants.Dropdown.HeaderBodyGap
				),
				CanvasSize = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
				ScrollBarThickness = constants.Dropdown.ScrollBarThickness,
				BorderSizePixel = 0,
				VerticalScrollBarInset = Enum.ScrollBarInset.None,
				VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Right,
				ScrollBarImageColor3 = style.Theme.UIEmphasis.Color,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ElasticBehavior = Enum.ElasticBehavior.Always,
				ScrollingEnabled = displayState == EnumStreamNotificationsDisplayState.Default,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				[React.Change.CanvasPosition] = fn6,
				Selectable = false,
			}, children),
		})
	end

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
	}, {
		MetaActionsOpen = React.createElement("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Visible = displayState == EnumStreamNotificationsDisplayState.MetaActions,
			BackgroundTransparency = style.Theme.Overlay.Transparency,
			BackgroundColor3 = style.Theme.Overlay.Color,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 2,
			[React.Event.Activated] = closeNotificationDisplay,
			BorderSizePixel = 0,
			Selectable = false,
		}, { element }),
		NotificationsList = React.createElement("ScrollingFrame", {
			ref = if FFlagStreamNotificationImpressionLogging then ref5 else nil,
			Size = UDim2.new(1, 0, 1, -(yOffset + constants.DefaultPadding + v)),
			CanvasSize = UDim2.new(1, 0, 1, -(yOffset + constants.DefaultPadding + v)),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 0, yOffset),
			AnchorPoint = Vector2.new(0, 0),
			ScrollBarThickness = 4,
			BorderSizePixel = 0,
			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Right,
			ScrollBarImageColor3 = style.Theme.UIEmphasis.Color,
			AutomaticCanvasSize = Enum.AutomaticSize.XY,
			ElasticBehavior = Enum.ElasticBehavior.Always,
			ScrollingEnabled = displayState == EnumStreamNotificationsDisplayState.Default,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			[React.Change.CanvasPosition] = fn6,
			Selectable = false,
		}, children),
		ImpressionTracker = if FFlagStreamNotificationImpressionLogging
			then React.createElement(FrameBoundsImpressionsTracker, {
				parentRef = ref5,
				pageContext = nil,
				impressionsTag = "StreamNotificationImpression",
				scrollViewPositionChangedSignal = ref6.current,
				sendImpressions = sendImpressions,
			})
			else nil,
	})
end

return StreamNotificationsContent