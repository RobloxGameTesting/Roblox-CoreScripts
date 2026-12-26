local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local EnumScreens = require(AppChat.EnumScreens)
local ArgCheck = require(parent.ArgCheck)
local Roact = require(parent.Roact)
local RoactNavigation = require(parent.RoactNavigation)
local Cryo = require(parent.Cryo)

local readingMessagesIsEnabled = require(script.Parent.Utils.readingMessagesIsEnabled)

local ChatConversationContainer = require(script.Parent.ChatConversationContainer)
local Logger = require(script.Parent.Logger)

local SharedFlags = require(parent.SharedFlags)
local FFlagAppChatMomentShareCardNavigation = SharedFlags.FFlagAppChatMomentShareCardNavigation
local FFlagAppChatIxpScreenExposure = require(AppChat.Flags.FFlagAppChatIxpScreenExposure)
local FFlagAppChatIxpParallelScreenLayers = require(AppChat.Flags.FFlagAppChatIxpParallelScreenLayers)
local FStringAppChatConversationComposerIxpLayer = require(AppChat.Flags.FStringAppChatConversationComposerIxpLayer)

local FStringAppChatConversationPerformanceIxpLayer = require(AppChat.Flags.FStringAppChatConversationPerformanceIxpLayer)
local FStringAppChatConversationMessagesIxpLayer = require(AppChat.Flags.FStringAppChatConversationMessagesIxpLayer)
local FFlagAppChatMomentShareCard = require(AppChat.Flags.FFlagAppChatMomentShareCard)

local IXPNavigationUtils = require(AppChat.Utils.IXPNavigationUtils)
local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)
local FFlagAppChatFixBackButtonOnRotation = require(AppChat.Flags.FFlagAppChatFixBackButtonOnRotation)
local canPopParentStack = require(AppChat.Utils.canPopParentStack)

local function getBackButtonConfig(navigation) -- 3 equivalent calls inferred from this helper
	local screenProps = navigation.getScreenProps("wideMode", false)
	if FFlagAppChatFixBackButtonOnRotation and canPopParentStack(navigation) then
		return true, false
	end
	return not screenProps, screenProps
end

local ChatConversationScreen = Roact.PureComponent:extend("ChatConversationScreen")
ChatConversationScreen.defaultProps = { navigation = nil }
function ChatConversationScreen:navigationOptions()
	local navigation = self.navigation
	local backButtonConfig, isRoot = getBackButtonConfig(navigation) -- inferred equivalent call

	return {
		tabBarVisible = false,
		lockIconEnabled = true,
		absorbInput = false,
		backButtonEnabled = backButtonConfig,
		isRoot = isRoot,
	}
end

function ChatConversationScreen:init()
	if FFlagAppChatIxpScreenExposure then
		self.ixpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			"Party.ConversationPage"
		)
	else
		self.ixpSubscription = nil
	end

	if FFlagAppChatIxpScreenExposure and FFlagAppChatIxpParallelScreenLayers then
		self.composerIxpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			FStringAppChatConversationComposerIxpLayer
		)
	else
		self.composerIxpSubscription = nil
	end

	if FFlagAppChatIxpScreenExposure and FFlagAppChatIxpParallelScreenLayers then
		self.performanceIxpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			FStringAppChatConversationPerformanceIxpLayer
		)
	else
		self.performanceIxpSubscription = nil
	end

	if FFlagAppChatIxpScreenExposure and FFlagAppChatIxpParallelScreenLayers then
		self.messagesIxpSubscription = IXPNavigationUtils.registerExposureOnFocus(
			self.props.navigation,
			FStringAppChatConversationMessagesIxpLayer
		)
	else
		self.messagesIxpSubscription = nil
	end

	self.toastProps = nil
	self.inputBoxRef = Roact.createRef()

	self.lastHeaderText = nil
	self.lastIsPrivateConversation = nil

	local navigation = self.props.navigation
	local param = navigation.getParam and navigation.getParam("conversationId", nil)

	function self.navigateToConversationOverlay()
		Logger:info("Navigate To ConversationOverlay: {} from {screen}", param)
		local param2 = self.props.navigation.getParam and self.props.navigation.getParam("conversationId", nil)
		navigation.navigate(EnumScreens.ConversationOverlay, {
			conversationId = param2,
			isOverlay = true,
		})
	end

	function self.navigateToChatDetails()
		local param = self.props.navigation.getParam and self.props.navigation.getParam("conversationId", nil)
		Logger:info("Navigate To ChatDetails: {} from {screen}", param)
		navigation.navigate(EnumScreens.ChatDetails, {
			conversationId = param,
			isRooted = self.props.navigation.getParam("isRooted", false),
		})
	end

	local screenProps = navigation.getScreenProps("wideMode", false)
	local backButtonConfig, isRoot = getBackButtonConfig(navigation) -- inferred equivalent call

	GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatConversation, {
		navigateToChatDetails = self.navigateToChatDetails,
		conversationId = param,
		backButtonEnabled = backButtonConfig,
		isRoot = isRoot,
		leftPaddingOverride = if screenProps
			then navigation.getScreenProps("appChatInnerPadding", 12)
			else navigation.getScreenProps("appChatOuterPadding", 12),
		rightPaddingOverride = navigation.getScreenProps("appChatOuterPadding", 12),
	})

	function self.writeScreenTopBar()
		local param
		if self.props.navigation.getParam then
			param = self.props.navigation.getParam("conversationId", nil)
		end

		local screenProps = self.props.navigation.getScreenProps("wideMode", false)
		local backButtonConfig, isRoot = getBackButtonConfig(self.props.navigation) -- inferred equivalent call
		local state = {
			navigateToChatDetails = self.navigateToChatDetails,
			conversationId = param,
			backButtonEnabled = backButtonConfig,
			isRoot = isRoot,
			leftPaddingOverride = if screenProps
				then self.props.navigation.getScreenProps("appChatInnerPadding", 12)
				else self.props.navigation.getScreenProps("appChatOuterPadding", 12),
			rightPaddingOverride = self.props.navigation.getScreenProps("appChatOuterPadding", 12),
		}
		if self.lastHeaderText ~= nil then
			state.headerText = self.lastHeaderText
		end
		if self.lastIsPrivateConversation ~= nil then
			state.isPrivateConversation = self.lastIsPrivateConversation
		end
		GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatConversation, state)
	end

	function self.queueNavigationToToast(toastProps)
		if self.props.navigation.isFocused() then
			self.navigateToToast(toastProps)

			self.toastProps = nil
		else
			self.toastProps = toastProps
		end
	end

	function self.onDidFocus()
		self.writeScreenTopBar()

		self.setInputBarCloseCallback(self.releaseFocus)

		if self.toastProps then
			self.navigateToToast(self.toastProps)
			self.toastProps = nil
		end
	end

	function self.releaseFocus()
		if self.inputBoxRef and self.inputBoxRef:getValue() then
			self.inputBoxRef:getValue():ReleaseFocus()
		end
	end

	function self.onWillBlur()
		self.releaseFocus()

		self.setInputBarCloseCallback()
	end

	function self.navigateToToast(toastProps)
		Logger:info("Navigate To Toast from {screen}")

		self.props.navigation.navigate(
			EnumScreens.RoactChatToast,
			Cryo.Dictionary.union(toastProps, { isOverlay = true })
		)
	end

	function self.openViewProfile(p)
		local screenProps = self.props.navigation.getScreenProps("navigateToLuaAppPages", {})
		local screenProp = screenProps[EnumScreens.ViewUserProfile]
		if screenProp then
			Logger:info("Navigate To UserProfile from {screen}")

			screenProp(p, {})
		else
			Logger:warning("UserProfile page was not set in navigateToLuaAppPages screenProps")
		end
	end

	function self.openGameDetailsPage(p, p2)
		local screenProps = self.props.navigation.getScreenProps("navigateToLuaAppPages", {})
		local screenProp = screenProps[EnumScreens.GameDetail]

		if screenProp then
			Logger:info("Navigate To GameDetail from " .. tostring(p2))

			screenProp(p, p2)
		else
			Logger:warning("GameDetail page was not set in navigateToLuaAppPages screenProps")
		end
	end

	function self.getOpenMomentsImmersive()
		local screenProps = self.props.navigation.getScreenProps("navigateToLuaAppPages", {})
		return screenProps[EnumScreens.MomentsImmersive]
	end

	function self.navigateToChatConversation(conversationId)
		Logger:info("Navigate To Conversation: {} from {screen}", conversationId)
		self.props.navigation.navigate(EnumScreens.ChatConversation, { conversationId = conversationId })
	end

	function self.navigateToScreen(p, p2, isOverlay)
		Logger:info("Navigate To Screen: {} from {screen}", p)
		local navigation = self.props.navigation
		local param = navigation and navigation.getParam and navigation.getParam("conversationId", nil)

		if p2 then
			self.props.navigation.navigate(
				p,
				Cryo.Dictionary.union({
					conversationId = param,
					isOverlay = isOverlay,
				}, p2)
			)
		else
			self.props.navigation.navigate(p, { conversationId = param })
		end
	end

	function self.navigateBack()
		if self.props.navigation.isFocused() then
			self.props.navigation.goBack()
		end
	end

	function self.navigateToChatLanding()
		Logger:info("Navigate To ChatLanding from {screen}")
		local screenProps = self.props.navigation.getScreenProps("wideMode", false)
		if screenProps then
			self.props.navigation.navigate(EnumScreens.EmptyConversation)
		else
			self.props.navigation.navigate(EnumScreens.ChatLanding)
		end
	end

	function self.navigateToSquadLobby(conversationId)
		Logger:info("Navigate To SquadLobby from {screen}")
		self.props.navigation.navigate(EnumScreens.SquadLobby, { conversationId = conversationId })
	end

	function self.updateConversationTitle(raw)
		local v
		if raw then
			v = {
				raw = raw,
				shouldLocalize = false,
			}
		else
			v = { raw = "CommonUI.Features.Label.Chat", shouldLocalize = true }
		end
		self.lastHeaderText = v
		GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatConversation, { headerText = v })
	end

	function self.setInputBarCloseCallback(closeInputBar)
		GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatLanding, { closeInputBar = closeInputBar })
	end

	function self.getReadingMessagesIsEnabled()
		return readingMessagesIsEnabled(self.props.navigation)
	end

	function self.updatePrivateConversationTopBar(p)
		self.lastIsPrivateConversation = p
		GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatConversation, {
			isPrivateConversation = p,
		})
	end
end
function ChatConversationScreen:didUpdate(p)
	local param = p.navigation and p.navigation.getParam and p.navigation.getParam("conversationId", nil)
	local param2 = self.props.navigation
		and self.props.navigation.getParam
		and self.props.navigation.getParam("conversationId", nil)
	if param ~= param2 then
		self.lastHeaderText = nil
		self.lastIsPrivateConversation = nil
		GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatConversation, {
			conversationId = param2,
		})
	end
end

function ChatConversationScreen:render()
	local notNil = ArgCheck.isNotNil(self.props.navigation, "navigation in ChatConversationScreen")

	local openMomentsImmersive
	if FFlagAppChatMomentShareCard and FFlagAppChatMomentShareCardNavigation then
		openMomentsImmersive = self.getOpenMomentsImmersive()
	end

	local eventsAdapter = Roact.createElement(RoactNavigation.NavigationEvents, {
		onDidFocus = self.onDidFocus,
		onWillBlur = self.onWillBlur,
	})

	local param = notNil.getParam("conversationId", nil)
	local conversationId = param and tostring(param) or nil

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}, {
		container = Roact.createElement(ChatConversationContainer, {
			topBarHeight = notNil.getScreenProps("topBarHeight", 0),
			wideMode = notNil.getScreenProps("wideMode", false),
			openGameDetailsPage = self.openGameDetailsPage,
			openMomentsDeepLink = openMomentsImmersive,
			getReadingMessagesIsEnabled = self.getReadingMessagesIsEnabled,
			conversationId = conversationId,
			inputBoxRef = self.inputBoxRef,
			updateConversationTitle = self.updateConversationTitle,
			updatePrivateConversationTopBar = self.updatePrivateConversationTopBar,
			releaseInputBarFocus = self.releaseFocus,

			navigateBack = self.navigateBack,
			navigateToToast = self.queueNavigationToToast,
			openViewProfile = self.openViewProfile,
			navigateToChatConversation = self.navigateToChatConversation,
			navigateToChatLanding = self.navigateToChatLanding,
			navigateToScreen = self.navigateToScreen,
			navigateToSquadLobby = self.navigateToSquadLobby,
			navigateToConversationOverlay = self.navigateToConversationOverlay,
			navigation = self.props.navigation,
		}),
		eventsAdapter = eventsAdapter,
	})
end

function ChatConversationScreen:didMount()
	Logger:info("{screen} mounted")
	local navigation = self.props.navigation
	local screenProps = navigation.getScreenProps("wideMode", false)
	GetTopBarStore(false).setScreenTopBar(EnumScreens.ChatConversation, {
		leftPaddingOverride = if screenProps
			then navigation.getScreenProps("appChatInnerPadding", 12)
			else navigation.getScreenProps("appChatOuterPadding", 12),
		rightPaddingOverride = navigation.getScreenProps("appChatOuterPadding", 12),
	})
end

function ChatConversationScreen:willUnmount()
	GetTopBarStore(false).clearScreenTopBar(EnumScreens.ChatConversation)
	if self.ixpSubscription then
		self.ixpSubscription.remove()
	end
	if self.composerIxpSubscription then
		self.composerIxpSubscription.remove()
	end
	if self.performanceIxpSubscription then
		self.performanceIxpSubscription.remove()
	end
	if self.messagesIxpSubscription then
		self.messagesIxpSubscription.remove()
	end
end

return ChatConversationScreen