local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local TopBarProvider = require(AppChat.TopBarProvider)
local ArgCheck = require(parent.ArgCheck)
local Roact = require(parent.Roact)
local RoactNavigation = require(parent.RoactNavigation)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local ChatLandingContainer = require(script.Parent.ChatLandingContainer)
local Logger = require(script.Parent.Logger)
local getCurrentRoute = require(script.Parent.Utils.getCurrentRoute)
local ChatSearchBox = require(script.Parent.ChatSearchBox)
local CheckAndOpenChatPushUpsell = require(script.Parent.CheckAndOpenChatPushUpsell)
local ChatLandingPrompts = require(script.Parent.ChatLandingPrompts)

local resetForSquadLobbyForCompactMode = require(AppChat.Utils.resetForSquadLobbyForCompactMode)

local GetFFlagEnableAppChatInExperience = require(parent.SharedFlags).GetFFlagEnableAppChatInExperience
local FFlagEnablePartyQuickStartButton = require(parent.SharedFlags).FFlagEnablePartyQuickStartButton

local GetFFlagEnablePushNotificationsUpsellModalChat = require(parent.SharedFlags).GetFFlagEnablePushNotificationsUpsellModalChat
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableHeaderBarButtonsUpdate = SharedFlags.FFlagEnableHeaderBarButtonsUpdate
local FFlagChatPushUpsellPromptsEnabled = SharedFlags.FFlagChatPushUpsellPromptsEnabled
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)

local FFlagAppChatIxpScreenExposure = require(AppChat.Flags.FFlagAppChatIxpScreenExposure)
local FFlagAppChatIxpParallelScreenLayers = require(AppChat.Flags.FFlagAppChatIxpParallelScreenLayers)

local FStringAppChatLandingConversationRowsIxpLayer = require(AppChat.Flags.FStringAppChatLandingConversationRowsIxpLayer)

local FStringAppChatLandingConversationListIxpLayer = require(AppChat.Flags.FStringAppChatLandingConversationListIxpLayer)
local FStringAppChatLandingPerformanceIxpLayer = require(AppChat.Flags.FStringAppChatLandingPerformanceIxpLayer)

local IXPNavigationUtils = require(AppChat.Utils.IXPNavigationUtils)

local ChatLandingScreen = Roact.PureComponent:extend("ChatLandingScreen")
ChatLandingScreen.defaultProps = { navigation = nil }

function ChatLandingScreen:navigationOptions()
	local navigation = self.navigation
	local screenProps = navigation.getScreenProps("navigateToRootStack", nil)

	local screenProps2 = navigation.getScreenProps("isInExperience", false)
	local v = if screenProps then true else false
	local v2 = GetFFlagEnableAppChatInExperience() and screenProps2
	local screenProps3
	if navigation.getScreenProps("wideMode", false) then
		screenProps3 = navigation.getScreenProps("appChatInnerPadding", 12)
	else
		screenProps3 = navigation.getScreenProps("appChatOuterPadding", 12)
	end

	if FFlagEnableHeaderBarButtonsUpdate then
		screenProps3 -= navigation.getScreenProps("topBarUtilityIconSideMargin", 0)
	end

	local headerText
	if UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTerminology() then
		headerText = { raw = "CommonUI.Features.Label.Chat", shouldLocalize = true }
	else
		headerText = { raw = "Feature.Squads.Label.Party", shouldLocalize = true }
	end

	return {
		headerText = headerText,
		backButtonEnabled = false,
		closeButtonEnabled = v2 and v,
		tabBarVisible = if not screenProps then true else nil,
		isRoot = true,
		isTitleLeftAligned = true,
		leftPaddingOverride = navigation.getScreenProps("appChatOuterPadding", 12),
		rightPaddingOverride = screenProps3,
		shouldBoldHeader = true,
	}
end

function ChatLandingScreen:init()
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
		self.props.navigation.navigate(EnumScreens.ChatConversation, {
			conversationId = conversationId,
			navigatedWithFocus = false,
		})
		self.resetScreenTopBar()
	end

	function self.navigateToCreateChat()
		Logger:info("Navigate To CreateNewChat from {screen}")
		self.props.navigation.push(EnumScreens.CreateNewChat)
	end

	function self.navigateToToast(text)
		Logger:info("Navigate To Toast from {screen}")
		self.props.navigation.navigate(EnumScreens.RoactChatToast, text)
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
			resetForSquadLobbyForCompactMode(self.props.navigation, conversationId)
		else
			self.props.navigation.reset({
				RoactNavigation.Actions.navigate({ routeName = EnumScreens.ChatLanding }),
				RoactNavigation.Actions.navigate({
					routeName = EnumScreens.ChatConversation,
					params = { conversationId = conversationId },
				}),
				RoactNavigation.Actions.navigate({
					routeName = EnumScreens.SquadLobby,
					params = { conversationId = conversationId },
				}),
			}, 3)
		end
	end

	function self.setScreenTopBar(screenTopBar)
		GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatLanding, screenTopBar)
	end

	function self.resetScreenTopBar()
		local v = GetTopBarStore(false).getScreenTopBar(EnumScreens.ChatLanding)(false) or {}
		if v.filterText == "" and v.shouldRenderCenter then
			self.setScreenTopBar({ shouldRenderCenter = false, isSecondary = false })
		end
	end
end

function ChatLandingScreen:render()
	Logger:info("{screen} render")
	local notNil = ArgCheck.isNotNil(self.props.navigation, "navigation in ChatLandingScreen")
	local param = notNil and notNil.getParam("key", "") or ""
	local screenProps = notNil.getScreenProps("showSearchRow", true)
	local screenProps2 = notNil.getScreenProps("topBarHeight", 0)

	return Roact.createElement(TopBarProvider, {
		screenName = EnumScreens.ChatLanding,
		render = function(p)
			local screenTopBar = p.getScreenTopBar(EnumScreens.ChatLanding)
			ArgCheck.isType(screenTopBar, "table", "screenTopBar")

			local element = Roact.createElement(ChatLandingContainer, {
				isShowingFilterBox = screenTopBar.shouldRenderCenter or screenProps,
				filterText = screenTopBar.filterText,
				topBarHeight = notNil.getScreenProps("topBarHeight", 0),
				navigateToAddFriends = self.props.navigation.getScreenProps("navigateToAddFriends", {}),
				navigateToConversation = self.navigateToConversation,
				navigateToCreateChat = self.navigateToCreateChat,
				navigateToPrivacy = self.navigateToPrivacy,
				navigateToSquadLobby = self.navigateToSquadLobby,
				navigateToToast = self.navigateToToast,
				key = "ChatLanding" .. param,
			})

			if screenProps then
				return Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
				}, {
					UIListLayout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Vertical,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						VerticalFlex = Enum.UIFlexAlignment.Fill,
						Padding = UDim.new(0, 0),
					}),
					ChatSearchBox = Roact.createElement(ChatSearchBox, {
						height = screenProps2,
						initialText = screenTopBar.filterText,
						onFilter = function(filterText)
							p.setScreenTopBar(EnumScreens.ChatLanding, { filterText = filterText })
						end,
					}),
					element,
				})
			end

			if FFlagChatPushUpsellPromptsEnabled then
				local screenProps3 = notNil.getScreenProps("renderChatLandingPrompts", nil)
				if screenProps3 then
					return Roact.createFragment({
						element,
						ChatLandingPrompts = Roact.createElement(ChatLandingPrompts, {
							renderPrompts = screenProps3,
						}),
					})
				end
			end

			if GetFFlagEnablePushNotificationsUpsellModalChat() and not FFlagChatPushUpsellPromptsEnabled then
				return Roact.createFragment({
					element,
					CheckAndOpenChatPushUpsell = Roact.createElement(CheckAndOpenChatPushUpsell),
				})
			end
			return element
		end,
	})
end

function ChatLandingScreen:didMount()
	Logger:info("{screen} mounted")

	local navigation = self.props.navigation
	local screenProps = navigation.getScreenProps("navigateToRootStack", nil)
	local screenProps2 = navigation.getScreenProps("isInExperience", false)
	local v = if screenProps then true else false
	local v2 = GetFFlagEnableAppChatInExperience() and screenProps2
	local screenProps3
	if navigation.getScreenProps("wideMode", false) then
		screenProps3 = navigation.getScreenProps("appChatInnerPadding", 12)
	else
		screenProps3 = navigation.getScreenProps("appChatOuterPadding", 12)
	end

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
end

function ChatLandingScreen:willUnmount()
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
end

return ChatLandingScreen