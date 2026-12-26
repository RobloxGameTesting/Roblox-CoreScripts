local StreamNotifications = script:FindFirstAncestor("StreamNotifications")
local parent = StreamNotifications.Parent
local React = require(parent.React)
local StreamNotifications2 = require(StreamNotifications.StreamNotifications)
local StreamNotificationStore = require(StreamNotifications.StreamNotificationStore)
local SharedFlags = require(parent.SharedFlags)
local ThirdPartyUserService = game:GetService("ThirdPartyUserService")
local HttpService = game:GetService("HttpService")

local UIBlox = require(parent.UIBlox)
local Badge = UIBlox.App.Indicator.Badge
local IconButton = UIBlox.App.Button.IconButton
local IconSize = UIBlox.App.Constant.IconSize
local Images = UIBlox.App.ImageSet.Images
local BadgeVariant = UIBlox.App.Indicator.Enum.BadgeVariant
local UtilityActionIcon = UIBlox.App.Button.UtilityActionIcon
local Foundation = require(parent.Foundation)
local Popover = Foundation.Popover
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign
local useTokens = Foundation.Hooks.useTokens

local EventStream = require(StreamNotifications.analytics.analyticsService).EventStream
local NotificationHelper = require(parent.NotificationsCommon).NotificationHelper
local ixpHelper = require(parent.NotificationsCommon).ixpHelper
local constants = require(StreamNotifications.constants)
local analyticsConstants = require(StreamNotifications.analytics.analyticsConstants)

local GetFStringNotificationsStreamNotificationUXLayer = require(parent.SharedFlags).GetFStringNotificationsStreamNotificationUXLayer
local isAppNavEnabled = require(parent.SharedFlags).isAppNavEnabled
local useSignalState = require(parent.SignalsReact).useSignalState

local StreamNotificationDropdownExperimentation = require(StreamNotifications.StreamNotificationDropdownExperimentation)

local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local RoactAppPolicy = UniversalAppPolicy.RoactAppPolicy

local GetFFlagNotificationsComplianceShouldRestrictStream = SharedFlags.GetFFlagNotificationsComplianceShouldRestrictStream
local FFlagEnableNotificationsDeeplink = SharedFlags.FFlagEnableNotificationsDeeplink
local FFlagStreamNotificationBellEntryPoint = SharedFlags.FFlagStreamNotificationBellEntryPoint
local FFlagSignalsNavP3bTopBar = SharedFlags.FFlagSignalsNavP3bTopBar
local FFlagEnableHeaderBarButtonsUpdate = SharedFlags.FFlagEnableHeaderBarButtonsUpdate
local FFlagStreamNotificationDropdownSingleOwner = SharedFlags.FFlagStreamNotificationDropdownSingleOwner
local FFlagStreamNotificationDropdownFocusedOwner = SharedFlags.FFlagStreamNotificationDropdownFocusedOwner
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FFlagPauseScrollAwayForNotificationsDropdown = SharedFlags.FFlagPauseScrollAwayForNotificationsDropdown
local VisibilityControl = require(parent.AppNavBar).VisibilityControl
local iconscommonnotificationOff = Images["icons/common/notificationOff"]

local function GetIsFriendCommunicationRestricted() -- 3 equivalent calls inferred from this helper
	return ThirdPartyUserService
		and ThirdPartyUserService:IsChatRestrictionSupported()
		and ThirdPartyUserService.FriendCommunicationRestrictionStatus ~= Enum.ChatRestrictionStatus.NotRestricted
end

local function fn(props)
	local state, setState = React.useState(false)

	local current
	if FFlagStreamNotificationDropdownSingleOwner then
		local ref = React.useRef(nil)
		if ref.current == nil then
			if FFlagStreamNotificationDropdownFocusedOwner then
				ref.current = HttpService:GenerateGUID(false)
			elseif props.isPrimary then
				ref.current = StreamNotificationStore.PrimaryBellId
			else
				ref.current = HttpService:GenerateGUID(false)
			end
		end
		current = ref.current
	end

	local currentState = state
	local signalState
	local isFocused = props.isFocused ~= false
	local isOpen = state
	if FFlagEnableNotificationsDeeplink then
		currentState = useSignalState(StreamNotificationStore.getStreamPresented)
		if FFlagStreamNotificationDropdownSingleOwner then
			signalState = useSignalState(StreamNotificationStore.getActiveBellId)
			if FFlagStreamNotificationDropdownFocusedOwner then
				isOpen = StreamNotificationStore.isBellActive(
					currentState,
					signalState,
					current,
					props.isPrimary,
					isFocused
				)
			else
				isOpen = StreamNotificationStore.isBellActive(currentState, signalState, current, props.isPrimary)
			end
		else
			isOpen = currentState
		end
	end
	if FFlagStreamNotificationDropdownFocusedOwner and not isFocused then
		isOpen = false
	end

	local dropdownEnabled = StreamNotificationDropdownExperimentation.getDropdownEnabled()
	local tokens = useTokens()

	local notificationCount = props.notificationCount and tonumber(props.notificationCount) or 0
	local layoutOrder = props.layoutOrder

	local xOffset = 44
	if props.compactWidth then
		xOffset = 34
	end

	if FFlagStreamNotificationDropdownFocusedOwner then
		React.useEffect(function()
			if isFocused then
				return
			end

			if FFlagEnableNotificationsDeeplink and signalState == current then
				if currentState then
					StreamNotificationStore.setActiveBellId(nil)
					StreamNotificationStore.setStreamPresented(false)
				else
					StreamNotificationStore.setActiveBellId(StreamNotificationStore.PrimaryBellId)
				end
			elseif not FFlagEnableNotificationsDeeplink and state then
				setState(false)
			end
		end, { signalState, current, isFocused, currentState, state })
	end

	local function readEntryPoint() -- 3 equivalent calls inferred from this helper
		if not FFlagStreamNotificationBellEntryPoint then
			return nil
		end
		return if FFlagSignalsNavP3bTopBar and props.getEntryPoint then props.getEntryPoint() else props.entryPoint
	end

	React.useEffect(function()
		if notificationCount > 0 then
			NotificationHelper.fireEvent(
				EventStream,
				analyticsConstants.Context.seen,
				analyticsConstants.EventNames.openCTAShown,
				{
					count = notificationCount,
					sendrVersion = constants.SENDRVersion,
					entryPoint = readEntryPoint(), -- inferred equivalent call
				}
			)
		end
	end, { notificationCount })

	local displayStreamNotifications = React.useMemo(function()
		if isOpen then
			return React.createElement(StreamNotifications2, {
				displayStream =
					if FFlagEnableNotificationsDeeplink then StreamNotificationStore.setStreamPresented else setState,

				displayOrder = if FFlagKeepSideSheetOpenBesideMenu then props.displayOrder else nil,
			})
		end

		return nil
	end, { isOpen, if FFlagKeepSideSheetOpenBesideMenu then props.displayOrder else nil })

	if FFlagPauseScrollAwayForNotificationsDropdown then
		local shouldRestrictStream = GetFFlagNotificationsComplianceShouldRestrictStream()
			and props.shouldRestrictStream
		local v = isOpen and dropdownEnabled and isAppNavEnabled() and not shouldRestrictStream
		React.useEffect(function()
			if v then
				return VisibilityControl.pause()
			end
			return nil
		end, { v })
	end

	if GetFFlagNotificationsComplianceShouldRestrictStream() and props.shouldRestrictStream then
		return nil
	end

	local badgeValue
	if GetIsFriendCommunicationRestricted() then -- inferred equivalent call
		badgeValue = nil
	elseif notificationCount > 0 then
		badgeValue = notificationCount
	end

	local function onBellActivated()
		StreamNotificationDropdownExperimentation.logExposure()
		ixpHelper.logUserLayerExposure(GetFStringNotificationsStreamNotificationUXLayer())

		if dropdownEnabled then
			if FFlagEnableNotificationsDeeplink then
				if FFlagStreamNotificationDropdownSingleOwner then
					StreamNotificationStore.setActiveBellId(if isOpen then nil else current)
				end

				StreamNotificationStore.setStreamPresented(not isOpen)
			else
				setState(not isOpen)
			end

			if isOpen then
				NotificationHelper.fireEvent(
					EventStream,
					analyticsConstants.Context.click,
					analyticsConstants.EventNames.closeContent,
					{ closeMethod = analyticsConstants.CloseMethod.bellIcon }
				)
			else
				NotificationHelper.fireEvent(
					EventStream,
					analyticsConstants.Context.click,
					analyticsConstants.EventNames.openContent,
					{
						countOfUnreadNotification = notificationCount,
						sendrVersion = constants.SENDRVersion,
						entryPoint = readEntryPoint(), -- inferred equivalent call
					}
				)
			end
		else
			if FFlagEnableNotificationsDeeplink then
				if FFlagStreamNotificationDropdownSingleOwner then
					StreamNotificationStore.setActiveBellId(current)
				end
				StreamNotificationStore.setStreamPresented(true)
			else
				setState(true)
			end

			NotificationHelper.fireEvent(
				EventStream,
				analyticsConstants.Context.click,
				analyticsConstants.EventNames.openContent,
				{
					countOfUnreadNotification = notificationCount,
					sendrVersion = constants.SENDRVersion,
					entryPoint = readEntryPoint(), -- inferred equivalent call
				}
			)
		end

		if props.onActivated then
			props.onActivated()
		end
	end

	local function onPopoverDismiss()
		if FFlagEnableNotificationsDeeplink then
			if FFlagStreamNotificationDropdownSingleOwner then
				StreamNotificationStore.setActiveBellId(nil)
			end
			StreamNotificationStore.setStreamPresented(false)
		else
			setState(false)
		end
		NotificationHelper.fireEvent(
			EventStream,
			analyticsConstants.Context.click,
			analyticsConstants.EventNames.closeContent,
			{ closeMethod = analyticsConstants.CloseMethod.backgroundOverlay }
		)
	end

	if FFlagEnableHeaderBarButtonsUpdate then
		local bellIcon = React.createElement(Foundation.View, {
			tag = "auto-xy radius-circle",
			LayoutOrder = layoutOrder or 3,
			ref = props.buttonRef,
			testId = props.testId,
		}, {
			IconButton = React.createElement(Foundation.IconButton, {
				ZIndex = 1,
				isCircular = true,
				icon = Foundation.Enums.IconName.Bell,
				onActivated = onBellActivated,
			}),
			Badge = if GetIsFriendCommunicationRestricted() then nil -- inferred equivalent call
				elseif notificationCount > 0 then React.createElement(Foundation.StatusIndicator, {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.fromScale(0.5, 0.5),
					ZIndex = 2,
					variant = Foundation.Enums.StatusIndicatorVariant.Emphasis,
					value = notificationCount,
					max = 99,
				})
				else nil,

			DisplayStreamNotifications = if not dropdownEnabled then displayStreamNotifications else nil,
		})

		if isAppNavEnabled() and dropdownEnabled then
			return (React.createElement(Popover.Root, { isOpen = isOpen }, {
				Anchor = React.createElement(Popover.Anchor, nil, { BellIcon = bellIcon }),
				Content = React.createElement(Popover.Content, {
					side = PopoverSide.Bottom,
					align = PopoverAlign.End,
					hasArrow = true,
					onPressedOutside = onPopoverDismiss,
					backgroundStyle = tokens.Color.Surface.Surface_200,
				}, { DisplayStreamNotifications = displayStreamNotifications }),
			}))
		end

		return bellIcon
	end

	if isAppNavEnabled() then
		local icon = if dropdownEnabled and isOpen then constants.Dropdown.BellIconOpen else iconscommonnotificationOff

		if dropdownEnabled then
			return (React.createElement(Popover.Root, { isOpen = isOpen }, {
				Anchor = React.createElement(Popover.Anchor, nil, {
					BellIcon = React.createElement(UtilityActionIcon, {
						icon = icon,
						onActivated = onBellActivated,
						badgeValue = badgeValue,
						buttonRef = props.buttonRef,
					}),
				}),
				Content = React.createElement(Popover.Content, {
					side = PopoverSide.Bottom,
					align = PopoverAlign.End,
					hasArrow = true,
					onPressedOutside = onPopoverDismiss,
					backgroundStyle = tokens.Color.Surface.Surface_200,
				}, { DisplayStreamNotifications = displayStreamNotifications }),
			}))
		end

		return (React.createElement(UtilityActionIcon, {
			icon = icon,
			onActivated = onBellActivated,
			badgeValue = badgeValue,
			buttonRef = props.buttonRef,
		}, { DisplayStreamNotifications = displayStreamNotifications }))
	end

	return (React.createElement(
		IconButton,
		{
			size = UDim2.new(0, xOffset, 1, 0),
			icon = iconscommonnotificationOff,
			iconSize = IconSize.Medium,
			layoutOrder = layoutOrder or 3,
			onActivated = onBellActivated,
			buttonRef = props.buttonRef,
		},
		{
			notificationBadge = if GetIsFriendCommunicationRestricted() then nil -- inferred equivalent call
				elseif notificationCount > 0 then React.createElement(Badge, {
					position = UDim2.new(0.5, 0, 0.5, 0),
					anchorPoint = Vector2.new(0, 1),
					value = notificationCount,
					badgeVariant = BadgeVariant.Alert,
				})
				else nil,
		},
		{ displayStreamNotifications }
	))
end

if GetFFlagNotificationsComplianceShouldRestrictStream() then
	fn = RoactAppPolicy.connect(function(p, _)
		return {
			shouldRestrictStream = p.getNotificationsCanReceiveStream() or false,
		}
	end)(fn)
end

return fn