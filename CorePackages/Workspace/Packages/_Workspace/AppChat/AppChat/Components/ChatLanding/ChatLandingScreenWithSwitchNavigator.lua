local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ArgCheck = require(parent.ArgCheck)
local React = require(parent.React)
local Roact = require(parent.Roact)
local UIBlox = require(parent.UIBlox)
local RoactNavigation = require(parent.RoactNavigation)
local FocusBehaviors = require(parent.FocusBehaviors)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local EnumScreens = require(AppChat.EnumScreens)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatLandingTelemetryState = require(AppChat.Contexts.TelemetryState.ChatLandingTelemetryState)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local ChatConversationTelemetryState = require(AppChat.Contexts.TelemetryState.ChatConversationTelemetryState)
local ChatDetailsTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDetailsTelemetryLayer)
local ChatDetailsTelemetryState = require(AppChat.Contexts.TelemetryState.ChatDetailsTelemetryState)
local TopBarProvider = require(AppChat.TopBarProvider)

local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local FFlagAppChatIxpScreenExposure = require(AppChat.Flags.FFlagAppChatIxpScreenExposure)
local FFlagAppChatIxpParallelScreenLayers = require(AppChat.Flags.FFlagAppChatIxpParallelScreenLayers)

local FStringAppChatLandingConversationRowsIxpLayer = require(AppChat.Flags.FStringAppChatLandingConversationRowsIxpLayer)

local FStringAppChatLandingConversationListIxpLayer = require(AppChat.Flags.FStringAppChatLandingConversationListIxpLayer)
local FStringAppChatLandingPerformanceIxpLayer = require(AppChat.Flags.FStringAppChatLandingPerformanceIxpLayer)
local ChatLandingTopBar = require(AppChat.Components.TopBar.ChatLandingTopBar)
local conversationSwitchNavigator = require(AppChat.Navigators.Wide.conversationSwitchNavigator)
local ConversationStackNavigationFocusListener = require(script.Parent.ConversationStackNavigationFocusListener)

local IXPNavigationUtils = require(AppChat.Utils.IXPNavigationUtils)
local resetForSquadLobbyForWideMode = require(AppChat.Utils.resetForSquadLobbyForWideMode)
local ChatSearchBox = require(script.Parent.ChatSearchBox)
local ChatLandingSearchRow = require(AppChat.Components.TopBar.ChatLandingSearchRow)
local FFlagAppChatWideAlwaysVisibleSearchBox = require(AppChat.Flags.FFlagAppChatWideAlwaysVisibleSearchBox)
local FFlagAppChatFixInExpSearchRowLayoutOrder = require(AppChat.Flags.FFlagAppChatFixInExpSearchRowLayoutOrder)
local ChatLandingContainer = require(script.Parent.ChatLandingContainer)
local Logger = require(script.Parent.Logger)
local getCurrentRoute = require(script.Parent.Utils.getCurrentRoute)
local withStyle = UIBlox.Style.withStyle
local Provider = require(AppChat.Contexts.ChatPagePadding.Provider)
local Context = require(AppChat.Contexts.ChatWideModeFocus.Context)
local useGetAndSetRef = require(AppChat.Hooks.useGetAndSetRef)
local useIsChatSearchAllowed = require(AppChat.Hooks.useIsChatSearchAllowed)

local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableAppChatInExperience = SharedFlags.GetFFlagEnableAppChatInExperience
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local FFlagAppChatFoundationHeaderBar = require(AppChat.Flags.FFlagAppChatFoundationHeaderBar)

local function LeftContainerTelemetryProviders(props)
	local get, set = useGetAndSetRef({})
	local value = React.useCallback(function()
		local result = get()
		return {
			chatLandingListCount = result.chatLandingListCount,
			pendingConversationCount = result.pendingConversationCount,
			unfilteredConversationCount = result.unfilteredConversationCount,
			searchSessionId = result.searchSessionId,
			activeFilters = result.activeFilters,
		}
	end, { get })
	local value2 = React.useMemo(function()
		return {
			get = get,
			set = set,
		}
	end, { get, set })

	local isChatSearchAllowed = false
	if FFlagAppChatWideAlwaysVisibleSearchBox then
		isChatSearchAllowed = useIsChatSearchAllowed()
	end

	local children = if props.renderChildren then props.renderChildren(isChatSearchAllowed) else props.children

	return React.createElement(ChatLandingTelemetryState.Provider, { value = value2 }, {
		React.createElement(ChatLandingTelemetryLayer.Provider, { value = value }, children),
	})
end

local function RightContainerTelemetryProviders(props)
	local get, set = useGetAndSetRef({})
	local value = React.useCallback(function()
		local result = get()
		return {
			conversationId = result.conversationId,
			moderationType = result.moderationType,
			userPendingStatus = result.userPendingStatus,
		}
	end, { get })

	local _children = props.children

	local get2, set2 = useGetAndSetRef({})
	local value2 = React.useCallback(function()
		local result = get2()
		return {
			participantsCount = result.participantsCount,
			isGroupOwner = result.isGroupOwner,
		}
	end, { get2, get })
	local value3 = React.useMemo(function()
		return {
			get = get2,
			set = set2,
		}
	end, { get2, set2 })
	local value4 = React.useMemo(function()
		return {
			get = get,
			set = set,
		}
	end, { get, set })

	local children = React.createElement(
		ChatDetailsTelemetryState.Provider,
		{ value = value3 },
		React.createElement(ChatDetailsTelemetryLayer.Provider, { value = value2 }, props.children)
	)

	return React.createElement(ChatConversationTelemetryState.Provider, { value = value4 }, {
		React.createElement(ChatConversationTelemetryLayer.Provider, { value = value }, children),
	})
end

local FFlagEnablePartyQuickStartButton = require(parent.SharedFlags).FFlagEnablePartyQuickStartButton

local ChatLandingScreenWithSwitchNavigator = Roact.PureComponent:extend("ChatLandingScreenWithSwitchNavigator")
ChatLandingScreenWithSwitchNavigator.router = conversationSwitchNavigator.router
ChatLandingScreenWithSwitchNavigator.defaultProps = { navigation = nil }

function ChatLandingScreenWithSwitchNavigator:init()
	if FFlagAppChatIxpScreenExposure then
		self.ixpSubscription = IXPNavigationUtils.registerExposureOnFocus(self.props.navigation, "Party.LandingPage")
	else
		self.ixpSubscription = nil
	end

	if FFlagAppChatIxpScreenExposure and FFlagAppChatIxpParallelScreenLayers then
		self.conversationRowsIxpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			FStringAppChatLandingConversationRowsIxpLayer
		)
	else
		self.conversationRowsIxpSubscription = nil
	end

	if FFlagAppChatIxpScreenExposure and FFlagAppChatIxpParallelScreenLayers then
		self.conversationListIxpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			FStringAppChatLandingConversationListIxpLayer
		)
	else
		self.conversationListIxpSubscription = nil
	end

	if FFlagAppChatIxpScreenExposure and FFlagAppChatIxpParallelScreenLayers then
		self.performanceIxpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			FStringAppChatLandingPerformanceIxpLayer
		)
	else
		self.performanceIxpSubscription = nil
	end

	function self.navigateToConversation(conversationId)
		Logger:info("Navigate To Conversation: {} from {screen}", conversationId)
		self.props.navigation.navigate(EnumScreens.ChatConversation, { conversationId = conversationId })
	end

	function self.navigateToCreateChat()
		Logger:info("Navigate To CreateNewChat from {screen}")
		self.props.navigation.navigate(EnumScreens.CreateNewChat)
	end

	function self.navigateToToast(text)
		Logger:info("Navigate To Toast from {screen}")
		self.props.navigation.navigate(EnumScreens.RoactChatToast, text)
	end

	function self.navigateToNotifications()
		local screenProps = self.props.navigation.getScreenProps("navigateToLuaAppPages", {})
		local screenProp = screenProps[EnumScreens.Notifications]
		if screenProp then
			Logger:info("Navigate To Notifications from {screen}")
			screenProp()
		else
			Logger:warning("Notifications page was not set in navigateToLuaAppPages screenProps")
		end
	end

	function self.navigateToPrivacy()
		local screenProps = self.props.navigation.getScreenProps("navigateToLuaAppPages", {})
		local screenProp = screenProps[EnumScreens.PrivacySettings]
		if screenProp then
			Logger:info("Navigate To PrivacySettings from {screen}")
			screenProp()
		else
			Logger:warning("PrivacySettings page was not set in navigateToLuaAppPages screenProps")
		end
	end

	function self.navigateToSquadLobby(conversationId)
		Logger:info("Navigate To SquadLobby from {screen}")
		local currentRoute = getCurrentRoute(self.props.navigation.state)
		if
			currentRoute
			and currentRoute.params
			and currentRoute.params.conversationId == conversationId
			and currentRoute.routeName == EnumScreens.ChatConversation
		then
			self.props.navigation.navigate(EnumScreens.SquadLobby, { conversationId = conversationId })
		elseif FFlagEnablePartyQuickStartButton then
			resetForSquadLobbyForWideMode(self.props.navigation, conversationId)
		else
			self.props.navigation.navigate(
				EnumScreens.ChatLanding,
				nil,
				RoactNavigation.StackActions.reset({
					index = 2,
					actions = {
						RoactNavigation.Actions.navigate({
							routeName = EnumScreens.ChatConversation,
							params = { conversationId = conversationId },
						}),
						RoactNavigation.Actions.navigate({
							routeName = EnumScreens.SquadLobby,
							params = { conversationId = conversationId },
						}),
					},
				})
			)
		end
	end

	function self.setScreenTopBar(screenTopBar)
		GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatLanding, screenTopBar)
	end
	self.leftContainerRef = Roact.createRef()
	self.rightContainerRef = Roact.createRef()
	self.conversationTopBarRef = Roact.createRef()
	self.conversationPanelRef = Roact.createRef()
	self.wideModeFocusValue = {
		conversationListRef = self.leftContainerRef,
		conversationTopBarRef = self.conversationTopBarRef,
		conversationPanelRef = self.conversationPanelRef,
	}
	self.focusNavigationService = ReactFocusNavigation.FocusNavigationService.new(ReactFocusNavigation.EngineInterface.CoreGui)
end

function ChatLandingScreenWithSwitchNavigator:render()
	Logger:info("{screen} render")
	local notNil = ArgCheck.isNotNil(self.props.navigation, "navigation in ChatLandingScreenWithSwitchNavigator")
	local param = notNil and notNil.getParam("key", "") or ""
	local screenProps = notNil.getScreenProps("showSearchRow", true)
	local screenProps2 = notNil.getScreenProps("topBarHeight", 0)
	local screenProps3 = notNil.getScreenProps("isInExperience", false)

	return withStyle(function(p)
		local function renderChildren(flag: boolean)
			local v = FFlagAppChatWideAlwaysVisibleSearchBox and not screenProps3 and flag
			local v2 = screenProps or v
			return {
				LeftContainer = Roact.createElement(TopBarProvider, {
					screenName = EnumScreens.ChatLanding,
					render = function(p2)
						local screenTopBar = p2.getScreenTopBar(EnumScreens.ChatLanding)
						ArgCheck.isType(screenTopBar, "table", "screenTopBar")

						local shouldRenderCenter = screenTopBar.shouldRenderCenter or v2

						local filterBox
						if v2 then
							if v then
								filterBox = Roact.createElement(ChatLandingSearchRow, {
									hasExit = false,
									height = screenProps2,
									paddingHorizontal = notNil.getScreenProps("appChatOuterPadding", 12),
									LayoutOrder = 0,
									testId = "ChatInlineSearch",
									reportFocusAsSearchEntry = true,
								})
							else
								filterBox = Roact.createElement(ChatSearchBox, {
									height = screenProps2,
									initialText = screenTopBar.filterText,
									onFilter = function(filterText)
										p2.setScreenTopBar(EnumScreens.ChatLanding, {
											filterText = filterText,
										})
									end,
									layoutOrder = if FFlagAppChatFixInExpSearchRowLayoutOrder then 0 else nil,
								})
							end
						end

						return Roact.createElement("Frame", {
							Size = UDim2.new(0.37, 0, 1, 0),
							Position = UDim2.new(0, 0, 0, 0),
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							SelectionGroup = if FFlagAppChatConsoleFocusFixes then true else nil,
							SelectionBehaviorDown =
								if FFlagAppChatConsoleFocusFixes then Enum.SelectionBehavior.Stop else nil,

							SelectionBehaviorUp =
								if FFlagAppChatConsoleFocusFixes then Enum.SelectionBehavior.Stop else nil,

							[Roact.Ref] = self.leftContainerRef,
						}, {
							layout = Roact.createElement("UIListLayout", {
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							leftTopBar = Roact.createElement(ChatLandingTopBar, {
								screenName = EnumScreens.ChatLanding,
								navigation = notNil,
							}),
							filterBox = filterBox,
							content = Roact.createElement(Provider, {
								value = {
									left = notNil.getScreenProps("appChatOuterPadding", 12),
									right = notNil.getScreenProps("appChatInnerPadding", 12),
								},
							}, {
								ChatLanding = Roact.createElement("Frame", {
									BorderSizePixel = 0,
									Size = UDim2.new(
										1,
										0,
										1,
										-notNil.getScreenProps("topBarHeight", 0) - (if v2 then screenProps2 else 0)
									),
									LayoutOrder = 2,
									BackgroundTransparency = p.Tokens.Color.None.Transparency,
								}, {
									Roact.createElement(ChatLandingContainer, {
										isShowingFilterBox = shouldRenderCenter,
										filterText = screenTopBar.filterText,
										navigateToConversation = self.navigateToConversation,
										navigateToCreateChat = self.navigateToCreateChat,
										navigateToPrivacy = self.navigateToPrivacy,
										navigateToSquadLobby = self.navigateToSquadLobby,
										navigateToToast = self.navigateToToast,
										navigateToAddFriends = self.props.navigation.getScreenProps(
											"navigateToAddFriends",
											{}
										),
										key = "ChatLanding" .. param,
									}),
								}),
							}),
						})
					end,
				}),
			}
		end

		local children = {
			LeftContainerProviders = Roact.createElement(LeftContainerTelemetryProviders, {
				renderChildren = renderChildren,
			}),
			Border = Roact.createElement("Frame", {
				BackgroundColor3 = p.Theme.Divider.Color,
				BackgroundTransparency = p.Theme.Divider.Transparency,
				BorderSizePixel = 0,
				Position = UDim2.new(0.37, 0, 0, 0),
				Size = UDim2.new(0, 1, 1, 0),
			}),
			RightContainerProviders = Roact.createElement(RightContainerTelemetryProviders, {}, {
				RightContainer = Roact.createElement("Frame", {
					Size = UDim2.new(0.63, -1, 1, 0),
					Position = UDim2.new(0.37, 1, 0, 0),
					ClipsDescendants = true,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					[Roact.Ref] = self.rightContainerRef,
					SelectionGroup = if FFlagAppChatConsoleFocusFixes then true else nil,
					SelectionBehaviorDown = if FFlagAppChatConsoleFocusFixes then Enum.SelectionBehavior.Stop else nil,
					SelectionBehaviorUp = if FFlagAppChatConsoleFocusFixes then Enum.SelectionBehavior.Stop else nil,
				}, {
					Content = Roact.createElement(Provider, {
						value = {
							left = notNil.getScreenProps("appChatInnerPadding", 12),
							right = notNil.getScreenProps("appChatOuterPadding", 12),
						},
					}, {
						ConversationSwitchNavigator = Roact.createElement(conversationSwitchNavigator, {
							navigation = notNil,
							screenProps = if FFlagAppChatFoundationHeaderBar then self.props.screenProps else nil,
						}),
					}),
				}),
			}),
		}
		return React.createElement(Context.Provider, { value = self.wideModeFocusValue }, {
			FocusListener = Roact.createElement(ConversationStackNavigationFocusListener, {
				navigation = notNil,
				leftContainerRef = self.leftContainerRef,
				rightContainerRef = self.rightContainerRef,
				conversationTopBarRef = self.conversationTopBarRef,
				conversationPanelRef = self.conversationPanelRef,
			}, children),
		})
	end)
end

function ChatLandingScreenWithSwitchNavigator:didMount()
	Logger:info("{screen} mounted")

	local navigation = self.props.navigation
	local screenProps = navigation.getScreenProps("navigateToRootStack", nil)
	local screenProps2 = navigation.getScreenProps("isInExperience", false)
	local v = if screenProps then true else false
	local v2 = GetFFlagEnableAppChatInExperience() and screenProps2
	local screenProps3 = navigation.getScreenProps("appChatInnerPadding", 12)

	if SharedFlags.FFlagEnableHeaderBarButtonsUpdate then
		screenProps3 -= navigation.getScreenProps("topBarUtilityIconSideMargin", 0)
	end

	local headerText
	if UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() then
		headerText = { raw = "CommonUI.Features.Label.Chat", shouldLocalize = true }
	else
		headerText = { raw = "Feature.Squads.Label.Party", shouldLocalize = true }
	end

	self.setScreenTopBar({
		shouldRenderCenter = false,
		filterText = "",
		headerText = headerText,
		backButtonEnabled = false,
		closeButtonEnabled = v2 and v,
		isRoot = true,
		isTitleLeftAligned = true,
		leftPaddingOverride = navigation.getScreenProps("appChatOuterPadding", 12),
		rightPaddingOverride = screenProps3,
		shouldBoldHeader = true,
	})
	if self.focusNavigationService then
		self.focusNavigationService:registerFocusBehavior(self.leftContainerRef.current, FocusBehaviors.mostRecent())
		self.focusNavigationService:registerFocusBehavior(self.rightContainerRef.current, FocusBehaviors.mostRecent())
	end
end

function ChatLandingScreenWithSwitchNavigator:willUnmount()
	if self.ixpSubscription then
		self.ixpSubscription.remove()
	end
	if self.conversationRowsIxpSubscription then
		self.conversationRowsIxpSubscription.remove()
	end
	if self.conversationListIxpSubscription then
		self.conversationListIxpSubscription.remove()
	end
	if self.performanceIxpSubscription then
		self.performanceIxpSubscription.remove()
	end
	self.focusNavigationService:teardown()
end

return ChatLandingScreenWithSwitchNavigator