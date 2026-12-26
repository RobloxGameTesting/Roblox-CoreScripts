local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local Constants = require(AppChat.Constants)
local EnumScreens = require(AppChat.EnumScreens)
local ChatTopBarBase = require(script.Parent.ChatTopBarBase)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local SearchTopBar = require(AppChat.Components.ChatLanding.SearchTopBar)
local ChatLandingSearchRow = require(script.Parent.ChatLandingSearchRow)
local useChatLandingSearchFade = require(script.Parent.useChatLandingSearchFade)
local getScrollAwayHeaderPosition = require(script.Parent.getScrollAwayHeaderPosition)
local SnoozeToastNotificationsButton = require(AppChat.Components.ChatLanding.SnoozeToastNotificationsButton)
local useChatLandingVisibility = require(AppChat.Hooks.useChatLandingVisibility)

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatLandingTelemetryEvents = require(AppChat.Components.ChatLanding.ChatLandingTelemetryEvents)
local StreamNotificationsBellIcon = require(parent.StreamNotifications).StreamNotificationsBellIcon
local useDisplayOrderAboveFriendsChat = require(AppChat.App.useDisplayOrderAboveFriendsChat)

local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images
local DomLocators = require(AppChat.Utils.DomLocators)

local SharedFlags = require(parent.SharedFlags)
local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FFlagAppChatFoundationSearchInput = require(AppChat.Flags.FFlagAppChatFoundationSearchInput)
local FFlagAppChatWideAlwaysVisibleSearchBox = require(AppChat.Flags.FFlagAppChatWideAlwaysVisibleSearchBox)
local FFlagAppChatSearchFadeMotion = require(AppChat.Flags.FFlagAppChatSearchFadeMotion)
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagEnableHeaderBarButtonsUpdate = SharedFlags.FFlagEnableHeaderBarButtonsUpdate
local FFlagStreamNotificationBellEntryPoint = SharedFlags.FFlagStreamNotificationBellEntryPoint
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local FFlagAppChatLandingNotifBtnTelemetry = require(AppChat.Flags.FFlagAppChatLandingNotifBtnTelemetry)
local ThemeBackground = require(parent.ThemeBackground)
local flyoutLeftHeader = require(parent.FlyoutSidePanel).Components.FlyoutLeftHeader
local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP

local function SearchTopBarWrapper()
	local topBarStore = GetTopBarStore(false)
	local setScreenTopBar = topBarStore.setScreenTopBar
	local result = topBarStore.getScreenTopBar(EnumScreens.ChatLanding)(false)

	local localization = useLocalization({
		searchPlaceholderText = "Feature.Chat.Label.SearchWord",
		cancelText = "Feature.Chat.Action.Cancel",
	})

	local onSelectCallback = React.useCallback(function()
		local closeInputBar = result.closeInputBar
		if closeInputBar then
			closeInputBar()
		end
	end, { result.closeInputBar })

	local resetOnMount = React.useCallback(function()
		setScreenTopBar(EnumScreens.ChatLanding, { shouldAutoFocusCenter = false })
	end, { setScreenTopBar })

	local cancelCallback = React.useCallback(function()
		setScreenTopBar(EnumScreens.ChatLanding, { shouldRenderCenter = false, filterText = "" })
	end, { setScreenTopBar })

	local textChangedCallback = React.useCallback(function(filterText)
		setScreenTopBar(EnumScreens.ChatLanding, { filterText = filterText })
	end, { setScreenTopBar })

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		filterBox = React.createElement(SearchTopBar, {
			initialInputText = result.filterText,
			cancelText = localization.cancelText,
			searchPlaceholderText = localization.searchPlaceholderText,
			captureFocusOnMount = result.shouldAutoFocusCenter,
			onSelectCallback = onSelectCallback,
			resetOnMount = resetOnMount,
			cancelCallback = cancelCallback,
			textChangedCallback = textChangedCallback,
		}),
	})
end

local function fn()
	return React.createElement(SearchTopBarWrapper)
end

local function withLocator(key: string, p: string, layoutOrder: number?, element)
	local children = { [key] = element }
	return React.createElement(Foundation.View, {
		tag = "row align-y-center size-0-full auto-x",
		LayoutOrder = layoutOrder,
		testId = DomLocators.chatLandingTopBarIconButton(p),
	}, children)
end

local function ChatLandingTopBar(props)
	local screenName = props.screenName
	local navigation = props.navigation
	local screenProps = navigation.getScreenProps("isInExperience", false)
	local screenProps2 = navigation.getScreenProps("wideMode", false)
	local iconButtonWidth = Constants:GetIconButtonWidth(screenProps2)

	local topBarStore = GetTopBarStore(false)
	local setScreenTopBar = topBarStore.setScreenTopBar
	local screenTopBar = topBarStore.getScreenTopBar(screenName)
	local signalState = useSignalState(screenTopBar)

	local chatLandingVisibility = useChatLandingVisibility()
	local telemetry = useTelemetry(ChatLandingTelemetryLayer.Context)

	local displayOrder = if FFlagKeepSideSheetOpenBesideMenu then useDisplayOrderAboveFriendsChat() else nil

	local shouldRenderCenter = signalState.shouldRenderCenter

	local chatLandingSearchFade
	if FFlagAppChatSearchFadeMotion then
		chatLandingSearchFade = useChatLandingSearchFade(shouldRenderCenter == true)
	end

	local themeBackground = if FFlagAppChatSearchFadeMotion then ThemeBackground.useThemeBackground() else nil
	local rightHidden = signalState.rightHidden
	local headerText = signalState.headerText or { raw = "", shouldLocalize = false }

	local localization = useLocalization({
		headerText = headerText.shouldLocalize and headerText.raw or nil,
	})
	local titleText = headerText.shouldLocalize and localization.headerText or headerText.raw or ""

	local renderCenter = React.useCallback(function()
		return React.createElement(ChatLandingSearchRow, {
			exitVariant = screenProps2 and "Cancel" or "Chevron",
		})
	end, { screenProps2 })

	local renderCenter2
	if shouldRenderCenter then
		renderCenter2 = if FFlagAppChatFoundationSearchInput then renderCenter else fn
	end

	local onActivated = React.useCallback(function()
		setScreenTopBar(EnumScreens.ChatLanding, {
			shouldRenderCenter = true,
			shouldAutoFocusCenter = true,
			isSecondary = true,
		})
		telemetry.emit(ChatLandingTelemetryEvents.ChatLandingSearchBtnClicked, {})
	end, { telemetry, setScreenTopBar })

	local onActivated2 = React.useCallback(function()
		navigation.navigate(EnumScreens.CreateNewChat)
		telemetry.emit(ChatLandingTelemetryEvents.ChatLandingComposeBtnClicked, {})
	end, { telemetry, navigation })

	local callback = React.useCallback(function()
		telemetry.emit(ChatLandingTelemetryEvents.ChatLandingNotifBtnClicked, {})
	end, { telemetry })

	local callback2 = React.useCallback(function()
		return React.createElement(flyoutLeftHeader, {
			titleText = titleText,
			isFlyoutEntrypointEnabled = FlyoutSidePanelIXP.isFlyoutSidePanelEnabled(),
			isAlternateEntryPointEnabled = FlyoutSidePanelIXP.isAlternateEntryPointEnabled(),
		})
	end, { titleText })

	local topBarShowSearch = chatLandingVisibility.topBarShowSearch

	if FFlagAppChatWideAlwaysVisibleSearchBox and screenProps2 then
		topBarShowSearch = false
	end
	local topBarShowCreateChatGroup = chatLandingVisibility.topBarShowCreateChatGroup
	local topBarShowNotifications = chatLandingVisibility.topBarShowNotifications
	local topBarShowSnoozeNotifications = chatLandingVisibility.topBarShowSnoozeNotifications
	local notificationCount = chatLandingVisibility.notificationCount

	local callback3 = React.useCallback(
		function()
			if rightHidden then
				return nil
			end

			if FFlagEnableHeaderBarButtonsUpdate then
				return React.createElement(
					Foundation.View,
					{ tag = "row align-x-right align-y-center gap-xsmall auto-xy" },
					{
						filter = if topBarShowSearch
							then React.createElement(Foundation.IconButton, {
								size = Foundation.Enums.InputSize.Medium,
								isCircular = true,
								icon = Foundation.Enums.IconName.MagnifyingGlass,
								testId = if FFlagDebugAppChatEnableDomLocators
									then DomLocators.chatLandingTopBarIconButton("search")
									else nil,
								LayoutOrder = 1,

								onActivated = onActivated,
							})
							else nil,

						createNewChat = if topBarShowCreateChatGroup
							then React.createElement(Foundation.IconButton, {
								size = Foundation.Enums.InputSize.Medium,
								isCircular = true,
								icon = Foundation.Enums.IconName.PencilSquare,
								testId = if FFlagDebugAppChatEnableDomLocators
									then DomLocators.chatLandingTopBarIconButton("createChat")
									else nil,
								LayoutOrder = 2,

								onActivated = onActivated2,
							})
							else nil,

						notifications = if topBarShowNotifications
							then React.createElement(StreamNotificationsBellIcon, {
								notificationCount = notificationCount,
								layoutOrder = 3,
								entryPoint = if FFlagStreamNotificationBellEntryPoint then AppPage.Chat else nil,
								onActivated = if FFlagAppChatLandingNotifBtnTelemetry then callback else nil,

								testId = if FFlagDebugAppChatEnableDomLocators
									then DomLocators.chatLandingTopBarIconButton("notifications")
									else nil,

								displayOrder = displayOrder,
							})
							else nil,

						snoozeChatNotifications = if topBarShowSnoozeNotifications
							then React.createElement(SnoozeToastNotificationsButton, {
								layoutOrder = 4,
								size = UDim2.new(0, iconButtonWidth, 1, 0),
							})
							else nil,
					}
				)
			end

			local element
			if topBarShowSearch then
				element = React.createElement(IconButton, {
					size = UDim2.new(0, iconButtonWidth, 1, 0),
					icon = Images["icons/common/search"],
					layoutOrder = 1,
					onActivated = onActivated,
				})
			end

			local element2
			if topBarShowCreateChatGroup then
				element2 = React.createElement(IconButton, {
					size = UDim2.new(0, iconButtonWidth, 1, 0),
					icon = if GetFFlagIsSquadEnabled()
						then Images["icons/common/plus"]
						else Images["icons/actions/compose"],
					layoutOrder = 2,
					onActivated = onActivated2,
				})
			end

			local element3
			if topBarShowNotifications then
				element3 = React.createElement(StreamNotificationsBellIcon, {
					notificationCount = notificationCount,
					compactWidth = not screenProps2,
					layoutOrder = 3,
					entryPoint = if FFlagStreamNotificationBellEntryPoint then AppPage.Chat else nil,
					onActivated = if FFlagAppChatLandingNotifBtnTelemetry then callback else nil,
					displayOrder = displayOrder,
				})
			end

			return React.createElement(React.Fragment, nil, {
				filter = if FFlagDebugAppChatEnableDomLocators then nil else element,
				filterLocator = if element and FFlagDebugAppChatEnableDomLocators
					then withLocator("filter", "search", 1, element)
					else nil,

				createNewChat = if FFlagDebugAppChatEnableDomLocators then nil else element2,
				createNewChatLocator = if element2 and FFlagDebugAppChatEnableDomLocators
					then withLocator("createNewChat", "createChat", 2, element2)
					else nil,

				notifications = if FFlagDebugAppChatEnableDomLocators then nil else element3,
				notificationsLocator = if element3 and FFlagDebugAppChatEnableDomLocators
					then withLocator("notifications", "notifications", nil, element3)
					else nil,

				snoozeChatNotifications = if topBarShowSnoozeNotifications
					then React.createElement(SnoozeToastNotificationsButton, {
						layoutOrder = 4,
						size = UDim2.new(0, iconButtonWidth, 1, 0),
					})
					else nil,
			})
		end,
		{
			iconButtonWidth,
			notificationCount,
			onActivated2,
			onActivated,
			if FFlagAppChatLandingNotifBtnTelemetry then callback else false,
			rightHidden,
			topBarShowCreateChatGroup,
			topBarShowNotifications,
			topBarShowSearch,
			topBarShowSnoozeNotifications,
			screenProps2,
			displayOrder,
		}
	)

	local hideTitle = FlyoutSidePanelIXP.isFlyoutSidePanelEnabled() and not screenProps

	if
		FFlagAppChatSearchFadeMotion
		and chatLandingSearchFade
		and FFlagAppChatFoundationSearchInput
		and not screenProps2
	then
		local fadeProgress = chatLandingSearchFade.fadeProgress
		local screenProps3 = navigation.getScreenProps("topBarHeight", 0)

		return React.createElement(Foundation.View, {
			Size = UDim2.new(1, 0, 0, screenProps3),
			LayoutOrder = -1,
			ZIndex = if FFlagAppIaScrollAway then 2 else nil,
		}, {
			Background = if themeBackground == nil and FFlagAppIaScrollAway and not screenProps
				then React.createElement(Foundation.View, {
					tag = "size-full bg-surface-0",
					testId = "ChatLandingTopBar.Background",
					Position = getScrollAwayHeaderPosition(screenProps3, screenProps),
					ZIndex = 0,
				})
				else nil,

			DefaultBar = React.createElement(Foundation.View, {
				tag = "size-full",
				testId = "ChatLandingTopBar.DefaultBar",
				GroupTransparency = fadeProgress,
				Visible = fadeProgress:map(function(value: number)
					return value < 1
				end),
			}, {
				TopBar = React.createElement(ChatTopBarBase, {
					screenName = screenName,
					navigation = navigation,
					renderRight = if chatLandingSearchFade.isDefaultLayerRendered then callback3 else nil,
					renderLeft = if hideTitle then callback2 else nil,
					hideTitle = hideTitle,
				}),
			}),
			SearchBar = if chatLandingSearchFade.isSearchLayerRendered
				then React.createElement(Foundation.View, {
					tag = "size-full",
					testId = "ChatLandingTopBar.SearchBar",
					ZIndex = 2,
					GroupTransparency = fadeProgress:map(function(value: number)
						return 1 - value
					end),

					Visible = if shouldRenderCenter
						then true
						else fadeProgress:map(function(value: number)
							return value > 0
						end),
					ref = chatLandingSearchFade.searchLayerRef,
				}, {
					TopBar = React.createElement(ChatTopBarBase, {
						screenName = screenName,
						navigation = navigation,
						renderCenter = renderCenter,
					}),
				})
				else nil,
		})
	end

	return React.createElement(ChatTopBarBase, {
		screenName = screenName,
		navigation = navigation,
		renderRight = if shouldRenderCenter then nil else callback3,
		renderCenter = renderCenter2,
		renderLeft = if hideTitle then callback2 else nil,
		hideTitle = hideTitle,
	})
end

return ChatLandingTopBar