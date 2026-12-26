local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local IXPService = game:GetService("IXPService")

local BackHandlerContext = require(AppChat.Contexts.BackHandlerContext)
local EnumScreens = require(AppChat.EnumScreens)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local Roact = require(parent.Roact)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local RoactNavigation = require(parent.RoactNavigation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local SharedFlags = require(parent.SharedFlags)

local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local FFlagAppChatFixRootChatBackNavigation = SharedFlags.FFlagAppChatFixRootChatBackNavigation

local defineFastFlag = game:DefineFastFlag("AppChatFixRootChatBackNavigationIxpEnabled", false)

local defineFastString = game:DefineFastString("AppChatFixRootChatBackNavigationIxpLayer", "Party.LandingPage")

local GetTopBarStore = require(AppChat.Stores.GetTopBarStore)

local FFlagSignalsNavDeferProjection = SharedFlags.FFlagSignalsNavDeferProjection

local getIsChatVisibleNow =
	if FFlagSignalsNavDeferProjection then require(AppChat.Utils.getIsChatVisibleNow).getIsChatVisibleNow else nil

local FFlagAppChatFoundationHeaderBar = require(AppChat.Flags.FFlagAppChatFoundationHeaderBar)

local types = require(AppChat.types)

local function getActiveChildParams(state) -- 2 equivalent calls inferred from this helper
	local index = state.index
	local route = state.routes and state.routes[index]
	if route then
		return getActiveChildParams(route)
	end
	return state.params
end

local function getActiveChildNavigationOptions(navigation) -- 2 equivalent calls inferred from this helper
	local state = navigation.state
	local index = state.index
	local route = state.routes and state.routes[index]

	if route and route.routes then
		local childNavigation = navigation.getChildNavigation(route.key)
		return getActiveChildNavigationOptions(childNavigation)
	end
	return RoactNavigation.getActiveChildNavigationOptions(navigation)
end

local function getActiveConversationId(activeChildParams) -- 2 equivalent calls inferred from this helper
	if activeChildParams then
		if activeChildParams.conversation then
			return activeChildParams.conversation.id
		end
		return activeChildParams.conversationId
	end

	return nil
end

local function RoactChatStackNavigatorWithFocusNavigation(props)
	local callback = React.useCallback(
		InputHandlers.onRelease(function(object)
			if props.shouldSuppressNavigateBack(object) then
				object:cancel()
				return
			end

			if props.onNavigateBack() then
				object:cancel()
			end
		end),
		{ props.onNavigateBack, props.shouldSuppressNavigateBack }
	)

	local ref = ReactFocusNavigation.useEventHandler(FocusNavigationEventNameEnum.NavigateBack, callback)

	return Roact.createFragment({
		FocusNavigationContainer = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			ref = ref,
		}, {
			navigator = Roact.createElement(props.navigator, {
				navigation = props.navigation,

				screenProps = if FFlagAppChatFoundationHeaderBar then props.screenProps else nil,
			}),
		}),
	})
end

local function RoactChatStackNavigatorWithBackHandler(props)
	return Roact.createElement(BackHandlerContext.Provider, { value = props.registerBackHandler }, {
		FocusNavigation = Roact.createElement(RoactChatStackNavigatorWithFocusNavigation, {
			navigation = props.navigation,
			screenProps = if FFlagAppChatFoundationHeaderBar then props.screenProps else nil,
			navigator = props.navigator,
			onNavigateBack = props.onNavigateBack,
			shouldSuppressNavigateBack = props.shouldSuppressNavigateBack,
		}),
	})
end

return function(navigator, callback, event, p)
	local RoactChatStackNavigator = Roact.PureComponent:extend("RoactChatStackNavigator")

	RoactChatStackNavigator.defaultProps = {
		navigation = nil,
		parameters = nil,
		setActiveConversationId = function() end,
		setBackButtonEnabled = function() end,
		setTabBarVisible = function() end,
		notificationCount = 0,
	}

	function RoactChatStackNavigator:init()
		self.backButtonConnection = nil
		self.backHandler = nil
		self.suppressNextButtonBRelease = false
		function self.registerBackHandler(backHandler)
			self.backHandler = backHandler

			return function()
				if self.backHandler == backHandler then
					self.backHandler = nil
				end
			end
		end

		function self.shouldSuppressNavigateBack(object): boolean
			if not self.suppressNextButtonBRelease then
				return false
			end

			self.suppressNextButtonBRelease = false
			return object.eventData ~= nil and object.eventData.KeyCode == Enum.KeyCode.ButtonB
		end

		function self.onBackButtonPressed(): boolean
			if self.backHandler then
				self.backHandler()
				return true
			end

			local activeChildNavigationOptions = getActiveChildNavigationOptions(self.props.navigation) -- inferred equivalent call
			if callback and activeChildNavigationOptions.isRoot then
				if defineFastFlag then
					IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
				end
				self.props.navigation.navigate(EnumScreens.EmptyConversation)
				callback()

				if not FFlagAppChatFixRootChatBackNavigation and p and self.props.chatIsVisible then
					p.showExitDialog()
				end

				return false
			end
			self.props.navigation.pop()
			return true
		end

		function self.onDirectBackButtonPressed()
			self.suppressNextButtonBRelease = self.backHandler ~= nil

			return self.onBackButtonPressed()
		end
	end

	function RoactChatStackNavigator:willUpdate(p)
		local activeChildParams = getActiveChildParams(self.props.navigation.state) -- inferred equivalent call
		local activeChildParams2 = getActiveChildParams(p.navigation.state) -- inferred equivalent call
		local activeConversationId = getActiveConversationId(activeChildParams) -- inferred equivalent call
		local activeConversationId2 = getActiveConversationId(activeChildParams2) -- inferred equivalent call

		if activeConversationId ~= activeConversationId2 then
			self.props.setActiveConversationId(activeConversationId2)
		end

		local v = if FFlagSignalsNavDeferProjection then getIsChatVisibleNow() else p.chatIsVisible
		if not v then
			return
		end

		local state = p.navigation.state
		local route = state.routes[state.index]
		local activeChildNavigationOptions = getActiveChildNavigationOptions(p.navigation) -- inferred equivalent call
		local topBarStore = GetTopBarStore(false)
		local result = topBarStore.getScreenTopBar(route.routeName)()
		if result.backButtonEnabled ~= nil then
			self.props.setBackButtonEnabled(result.backButtonEnabled)
		end

		if activeChildNavigationOptions and activeChildNavigationOptions.tabBarVisible ~= nil then
			self.props.setTabBarVisible(activeChildNavigationOptions.tabBarVisible)
		end
	end

	function RoactChatStackNavigator:didMount()
		if event and callback then
			self.backButtonConnection = event:connect(self.onDirectBackButtonPressed)
		end

		local parameters = self.props.parameters
		local conversationId = parameters and parameters.conversationId
		if conversationId then
			self.props.navigation.navigate(EnumScreens.ChatConversation, { conversationId = conversationId })
		end
	end

	function RoactChatStackNavigator:willUnmount()
		self.props.setActiveConversationId(nil)
		self.backHandler = nil
		self.suppressNextButtonBRelease = false
		if self.backButtonConnection then
			self.backButtonConnection:disconnect()
		end
	end

	function RoactChatStackNavigator:render()
		local navigation = self.props.navigation
		return Roact.createElement(RoactChatStackNavigatorWithBackHandler, {
			navigation = navigation,
			screenProps = if FFlagAppChatFoundationHeaderBar then self.props.screenProps else nil,
			navigator = navigator,
			onNavigateBack = self.onBackButtonPressed,
			registerBackHandler = self.registerBackHandler,
			shouldSuppressNavigateBack = self.shouldSuppressNavigateBack,
		})
	end

	RoactChatStackNavigator.router = navigator.router

	return RoactChatStackNavigator
end