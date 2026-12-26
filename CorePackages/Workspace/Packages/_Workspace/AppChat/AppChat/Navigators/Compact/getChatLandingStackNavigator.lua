local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RoactNavigation = require(parent.RoactNavigation)
local chatLandingStackNavigatorScreens = require(script.Parent.chatLandingStackNavigatorScreens)

local FFlagAppChatDisableAbsorbInputSelectable = require(AppChat.Flags.FFlagAppChatDisableAbsorbInputSelectable)

local function instantTransitionConfig()
	return {
		transitionSpec = { frequency = 1_000_000, dampingRatio = 1 },
	}
end

local function getChatLandingStackNavigator(flag)
	return RoactNavigation.createRobloxStackNavigator(chatLandingStackNavigatorScreens, {
		defaultNavigationOptions =
			if FFlagAppChatDisableAbsorbInputSelectable then { absorbInputSelectable = false } else nil,

		transitionConfig = if flag then instantTransitionConfig else nil,
	})
end
return getChatLandingStackNavigator