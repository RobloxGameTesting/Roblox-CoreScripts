local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RoactNavigation = require(parent.RoactNavigation)
local Cryo = require(parent.Cryo)

local autoFocusNavigation = require(script.Parent.Parent.autoFocusNavigation)

local EnumScreens = require(AppChat.EnumScreens)
local ChatConversationScreen = require(AppChat.Components.ChatConversation.ChatConversationScreen)
local ChatDetailsScreen = require(AppChat.Components.ChatDetails.ChatDetailsScreen)
local SquadInviteFriendsScreen = require(AppChat.Components.Squads.SquadInviteFriendsScreen)
local SquadLobbyScreen = require(AppChat.Components.Squads.SquadLobbyScreen)

local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local FFlagAppChatDisableAbsorbInputSelectable = require(AppChat.Flags.FFlagAppChatDisableAbsorbInputSelectable)

local function instantTransitionConfig()
	return {
		transitionSpec = { frequency = 1_000_000, dampingRatio = 1 },
	}
end

local function conversationStackNavigator(navigationOptions, flag: boolean?)
	local list = {
		{
			[EnumScreens.ChatConversation] = {
				screen = ChatConversationScreen,
				navigationOptions = Cryo.Dictionary.join(
					{ backButtonEnabled = false, isRoot = true, lockIconEnabled = true, tabBarVisible = true },
					navigationOptions or {}
				),
			},
		},
		{
			[EnumScreens.ChatDetails] = {
				screen = autoFocusNavigation(ChatDetailsScreen),
				navigationOptions = navigationOptions or {},
			},
		},
	}

	if GetFFlagIsSquadEnabled() then
		table.insert(list, {
			[EnumScreens.SquadLobby] = {
				screen = autoFocusNavigation(SquadLobbyScreen.WideSquadLobbyScreen),
				navigationOptions = navigationOptions or {},
			},
		})

		table.insert(list, {
			[EnumScreens.SquadInviteFriends] = {
				screen = autoFocusNavigation(SquadInviteFriendsScreen),
				navigationOptions = navigationOptions or {},
			},
		})
	end

	local defaultNavigationOptions = { tabBarVisible = true }

	if FFlagAppChatDisableAbsorbInputSelectable then
		defaultNavigationOptions.absorbInputSelectable = false
	end

	return RoactNavigation.createRobloxStackNavigator(list, {
		defaultNavigationOptions = defaultNavigationOptions,
		transitionConfig = if flag then instantTransitionConfig else nil,
	})
end

return conversationStackNavigator