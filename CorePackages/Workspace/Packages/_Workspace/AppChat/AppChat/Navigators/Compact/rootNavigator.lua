local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local RoactNavigation = require(parent.RoactNavigation)

local EnumScreens = require(AppChat.EnumScreens)
local ToastScreen = require(AppChat.Components.Toast.ToastScreen)

local FFlagAppChatDisableAbsorbInputSelectable = require(AppChat.Flags.FFlagAppChatDisableAbsorbInputSelectable)

local chatLandingWithDialogsNavigator = require(script.Parent.chatLandingWithDialogsNavigator)

local ChatLandingWithDialogsNavigatorConnector = Roact.Component:extend("ChatLandingWithDialogsNavigatorConnector")
ChatLandingWithDialogsNavigatorConnector.router = chatLandingWithDialogsNavigator.router

function ChatLandingWithDialogsNavigatorConnector:render()
	return Roact.createElement(chatLandingWithDialogsNavigator, self.props)
end

return RoactNavigation.createRobloxStackNavigator({
	{ ChatLandingWithDialogs = ChatLandingWithDialogsNavigatorConnector },
	{
		[EnumScreens.RoactChatToast] = {
			screen = ToastScreen,
			navigationOptions = {
				overlayEnabled = true,
				overlayTransparency = 1,
				absorbInput = false,
			},
		},
	},
}, {
	defaultNavigationOptions =
		if FFlagAppChatDisableAbsorbInputSelectable then { absorbInputSelectable = false } else nil,

	mode = RoactNavigation.StackPresentationStyle.Overlay,
})