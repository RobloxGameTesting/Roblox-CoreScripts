local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local useStyle = require(parent.UIBlox).Core.Style.useStyle

local EnumScreens = require(AppChat.EnumScreens)
local configureTopBarWithNavigationOptions = require(AppChat.configureTopBarWithNavigationOptions)
local conversationStackNavigator = require(script.Parent.conversationStackNavigator)
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local ChatConversationTopBar = require(AppChat.Components.TopBar.ChatConversationTopBar)
local ChatTopBarBase = require(AppChat.Components.TopBar.ChatTopBarBase)
local SystemMenuTopBar = require(AppChat.Components.TopBar.SystemMenuTopBar)
local SquadAddFriendsIconButton = require(AppChat.Components.Squads.SquadAddFriendsIconButton)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local useChatWideModeFocus = require(AppChat.Contexts.ChatWideModeFocus.useChatWideModeFocus)

local v = {
	configureTopBar = configureTopBarWithNavigationOptions,
	createNewNavigator = conversationStackNavigator,
}

function ConversationStackNavigatorConnector(p)
	local props = Cryo.Dictionary.union(v, p)

	local style = useStyle()
	local chatWideModeFocus = useChatWideModeFocus()

	local state, setState = React.useState(UserGameSettings.ReducedMotion)

	React.useEffect(function()
		local reducedMotionChangedConnection = UserGameSettings:GetPropertyChangedSignal("ReducedMotion")
			:Connect(function()
				setState(UserGameSettings.ReducedMotion)
			end)
		return function()
			reducedMotionChangedConnection:Disconnect()
		end
	end, {})

	local newNavigator = React.useMemo(function()
		local newNavigator = props.createNewNavigator({
			cardColor3 = style.Theme.BackgroundDefault.Color,
			transparent = true,
		}, state)

		props.setRouter(newNavigator.router)
		return newNavigator
	end, { style.Theme.BackgroundDefault.Color, state, props.createNewNavigator, props.setRouter })

	local content
	if FFlagAppChatPerfTracking then
		AppChatPerfTracker.start(AppChatPerfTracker.Events.TopBarRenderInterval)
	end
	local navigationState = props.navigation and props.navigation.state

	local routeName = navigationState
		and navigationState.routes
		and navigationState.index
		and navigationState.routes[navigationState.index]
		and navigationState.routes[navigationState.index].routeName
		or nil

	if routeName == EnumScreens.ChatConversation then
		content = React.createElement(ChatConversationTopBar, {
			screenName = EnumScreens.ChatConversation,
			navigation = props.navigation,
		})
	elseif routeName == EnumScreens.ChatDetails then
		content = React.createElement(ChatTopBarBase, {
			screenName = EnumScreens.ChatDetails,
			navigation = props.navigation,
		})
	elseif routeName == EnumScreens.SquadLobby then
		content = React.createElement(ChatTopBarBase, {
			screenName = EnumScreens.SquadLobby,
			navigation = props.navigation,
			renderRight = function()
				return React.createElement(SquadAddFriendsIconButton, {
					navigation = props.navigation,
				})
			end,
		})
	elseif routeName == EnumScreens.SquadInviteFriends then
		content = React.createElement(SystemMenuTopBar, {
			screenName = EnumScreens.SquadInviteFriends,
			navigation = props.navigation,
		})
	end
	if not content then
		content = props.configureTopBar(props.navigation)
	end

	local screenProps = props.navigation.getScreenProps("topBarHeight", 0)

	return React.createElement(React.Fragment, nil, {
		layout = React.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
		topBar = if FFlagAppChatConsoleFocusFixes
			then React.createElement("Frame", {
				Size = UDim2.new(1, 0, 0, screenProps),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = -1,
				ref = chatWideModeFocus and chatWideModeFocus.conversationTopBarRef,
			}, { Content = content })
			else content,

		navigatorFrame = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, -screenProps),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ref = if FFlagAppChatConsoleFocusFixes and chatWideModeFocus
				then chatWideModeFocus.conversationPanelRef
				else nil,
		}, {
			navigator = React.createElement(newNavigator, props),
		}),
	})
end

local ConversationStackNavigatorConnector2 = React.PureComponent:extend("ConversationStackNavigatorConnectorWrapper")

ConversationStackNavigatorConnector2.router = conversationStackNavigator().router

function ConversationStackNavigatorConnector2:init()
	function self.setRouter(router)
		ConversationStackNavigatorConnector2.router = router
	end
end

function ConversationStackNavigatorConnector2:render()
	return React.createElement(
		ConversationStackNavigatorConnector,
		Cryo.Dictionary.join(self.props, { setRouter = self.setRouter })
	)
end

return ConversationStackNavigatorConnector2