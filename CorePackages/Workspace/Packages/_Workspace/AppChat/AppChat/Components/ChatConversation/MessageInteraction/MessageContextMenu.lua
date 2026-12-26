local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local types = require(AppChat.types)
local Signal = require(parent.AppCommonLib).Signal
local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceType = RobloxAppEnums.DeviceType

local Logger = require(script.Parent.Logger)
local EventNames = require(AppChat.Analytics.EventNames)

local AppChatNetworking = require(parent.AppChatNetworking)

local UIBlox = require(parent.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local PeekView = require(parent.PeekView).PeekView
local PeekViewState = require(parent.PeekView).PeekViewState
local ContextualMenu = UIBlox.App.Menu.ContextualMenu
local MenuDirection = UIBlox.App.Menu.MenuDirection

local default = require(parent.ExternalContentSharingProtocol).ExternalContentSharingProtocol.default

local useStyle = UIBlox.Core.Style.useStyle
local useDeviceType = require(parent.RobloxAppHooks).useDeviceType
local useNavigation = require(parent.Navigation).useNavigation
local useLocalization = require(parent.Localization).Hooks.useLocalization
local GetReplyingToStore = require(AppChat.Stores.GetReplyingToStore)
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector
local useAnalytics = require(AppChat.Analytics.useAnalytics)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch

local getFFlagAppChatEnableManualTranslation = require(AppChat.Flags.getFFlagAppChatEnableManualTranslation)

local v = {
	message = nil,
	userOwnsMessage = false,

	inputBoxRef = React.createRef(),
	unitTestDeviceType = nil,
	unitTestScreenSize = nil,
}

if v.unitTestDeviceType ~= nil then
	Logger:error("Default unit test device type must ALWAYS BE NIL!")
	error("Default unit test device type was not nil.")
end

if v.unitTestScreenSize ~= nil then
	Logger:error("Default unit test screen size must ALWAYS BE NIL!")
	error("Default unit test screen size was not nil.")
end

function MessageContextMenu(p)
	local union = Cryo.Dictionary.union(v, p)
	local replyingToStore = GetReplyingToStore(false)

	local tokens = useStyle().Tokens

	local ref = React.useRef(Signal.new())

	local unitTestScreenSize = union.unitTestScreenSize or useLayerCollector().absoluteSize
	local navigation = useNavigation()
	local unitTestDeviceType = union.unitTestDeviceType or useDeviceType()
	local analytics = useAnalytics()

	local localization = useLocalization({
		replyText = "Feature.Chat.Action.Reply",
		copyText = "Feature.Chat.Action.Copy",
		editText = "Feature.Chat.Action.Edit",
		deleteText = "Feature.Chat.Action.Delete",
		reportText = "Feature.Chat.Action.Report",
		translateText = "Feature.Chat.Action.Translate",
	})

	local callback = React.useCallback(function(p)
		if analytics then
			analytics.fireAnalyticsEvent(p, {
				conversationId = if union.message then union.message.conversationId else nil,
				targetMessageSenderId = if union.message then union.message.senderTargetId else nil,
				targetMessageId = if union.message then union.message.id else nil,
				targetMessageSentAt =
					if union.message and union.message.sent then tostring(union.message.sent.dateTime) else nil,

				targetMessageLength = if union.message and union.message.content then #union.message.content else nil,
			})
		end
	end, { union.message })

	local ref2 = React.useRef(false)

	local callback2 = React.useCallback(function()
		if union.inputBoxRef and union.inputBoxRef.current then
			union.inputBoxRef.current:CaptureFocus()
		end
	end, { union.inputBoxRef })

	local callback3 = React.useCallback(function()
		navigation.goBack()
	end, { navigation and navigation.goBack })

	local callback4 = React.useCallback(function()
		ref.current:fire()
	end, { ref.current })

	local viewStateChanged = React.useCallback(function(p, _)
		if p == PeekViewState.Closed then
			callback3()
		end
	end, { callback3 })

	React.useEffect(function()
		callback(EventNames.ChatMessageMenuOpened)

		if union.inputBoxRef and union.inputBoxRef.current then
			ref2.current = union.inputBoxRef.current:IsFocused()
		end
	end, {})

	local callback5 = React.useCallback(function()
		if unitTestDeviceType == DeviceType.Phone then
			callback4()
		else
			callback3()
		end
	end, { unitTestDeviceType, callback4, callback3 })

	local onDismiss = React.useCallback(function()
		callback5()
		if ref2.current then
			callback2()
		end
	end, { callback5, ref2.current, callback2 })

	local onActivated = React.useCallback(
		function()
			callback(EventNames.ChatMessageMenuReplyBtnActivated)
			callback5()

			replyingToStore.setReplyingTo(union.message.id)

			callback2()
		end,
		{
			callback,
			callback5,
			replyingToStore,
			union.message,
			callback2,
		}
	)

	local onActivated2 = React.useCallback(function()
		callback(EventNames.ChatMessageMenuCopyBtnActivated)
		callback5()

		default:shareText({
			text = union.message.content,
			context = "AppChat-ChatConversation-MessageContextMenu",
		})
	end, {
		callback,
		callback5,
		union.message,
	})

	local onActivated3 = React.useCallback(function() end)

	local onActivated4 = React.useCallback(function() end)

	local onActivated5
	if getFFlagAppChatEnableManualTranslation() then
		local dispatch = useDispatch()
		onActivated5 = React.useCallback(
			function()
				callback5()
				dispatch(
					AppChatNetworking.rodux.TranslateUserMessage.API(union.message.conversationId, union.message.id)
				):catch(function(err)
					Logger:error("Error translating message: ", err)
				end)
			end,
			{
				union.message,
				callback5,
				dispatch,
			}
		)
	end

	local onActivated6 = React.useCallback(function() end)

	local buttonProps = React.useMemo(
		function()
			local list = {
				{
					icon = Images["icons/placeholder/placeholderOff"],
					text = localization.replyText,
					onActivated = onActivated,
				},
				{
					icon = Images["icons/actions/edit/copy"],
					text = localization.copyText,
					onActivated = onActivated2,
				},
			}

			if union.userOwnsMessage then
				table.insert(list, {
					icon = Images["icons/actions/edit/edit"],
					text = localization.editText,
					onActivated = onActivated3,
				})
				table.insert(list, {
					icon = Images["icons/actions/edit/delete"],
					iconColorOverride = tokens.Color.System.Alert.Color3,
					text = localization.deleteText,
					textColorOverride = tokens.Color.System.Alert.Color3,
					onActivated = onActivated4,
				})
			else
				if getFFlagAppChatEnableManualTranslation() then
					table.insert(list, {
						icon = Images["icons/placeholder/placeholderOff"],
						text = "Translate",
						onActivated = onActivated5,
					})
				end
				table.insert(list, {
					icon = Images["icons/placeholder/placeholderOff"],
					iconColorOverride = tokens.Color.System.Alert.Color3,
					text = localization.reportText,
					textColorOverride = tokens.Color.System.Alert.Color3,
					onActivated = onActivated6,
				})
			end

			return list
		end,
		{
			localization.replyText,
			localization.copyText,
			localization.editText,
			localization.deleteText,
			localization.reportText,
			localization.translateText,
			onActivated,
			onActivated2,
			onActivated3,
			onActivated4,
			if getFFlagAppChatEnableManualTranslation() then onActivated5 else nil,
			onActivated6,
			union.userOwnsMessage,
		}
	)

	local offset = #buttonProps * 56
	local borderCornerRadius, screenSize, vector2, udim, udim_2

	if unitTestDeviceType == DeviceType.Desktop or unitTestDeviceType == DeviceType.Tablet then
		borderCornerRadius = 20
		screenSize = unitTestScreenSize
		vector2 = Vector2.new(0.5, 0.5)
		udim = UDim.new(0.5, 0)
		udim_2 = UDim.new(0.5, 0)
	else
		borderCornerRadius = 0

		screenSize = Vector2.new(0, 0)
		vector2 = Vector2.new(0.5, 1)

		udim = UDim.new(0, offset)
		udim_2 = UDim.new(1, 0)
	end

	local element = React.createElement(ContextualMenu, {
		screenSize = screenSize,
		menuDirection = MenuDirection.Up,
		openPositionY = udim,
		anchorPointOverride = vector2,
		horizontalAlignment = Enum.HorizontalAlignment.Center,
		contextMenuWidthOverride = udim_2,
		borderCornerRadius = borderCornerRadius,
		buttonProps = buttonProps,
		isElementBackgroundVisible = true,
		isElementDividerVisible = true,
		open = true,

		onDismiss = onDismiss,
	})

	local element2 = React.createElement("ImageButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,

		[React.Event.Activated] = onDismiss,
	}, {
		PeekView = React.createElement(PeekView, {
			briefViewContentHeight = UDim.new(0, offset),
			fullViewContentHeight = UDim.new(1, -offset),
			mountAsFullView = false,
			mountAnimation = true,
			showDraggerInClosedState = false,

			closeSignal = ref.current,
			viewStateChanged = viewStateChanged,
		}, { element }),
	})

	if unitTestDeviceType == DeviceType.Desktop or unitTestDeviceType == DeviceType.Tablet then
		return element
	end
	return element2
end

return React.memo(MessageContextMenu)