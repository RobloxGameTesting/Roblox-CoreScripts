local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local RoactNavigation = require(parent.RoactNavigation)
local SocialExperiments = require(parent.SocialExperiments)

local SquadQuickStartExperimentation = SocialExperiments.SquadQuickStartExperimentation

local EnumScreens = require(AppChat.EnumScreens)

local ChatLandingScreenWithSwitchNavigator = require(AppChat.Components.ChatLanding.ChatLandingScreenWithSwitchNavigator)
local CreateNewChatScreen = require(AppChat.Components.CreateNewChat.CreateNewChatScreen)
local EditChatMembersScreen = require(AppChat.Components.EditChatMembers.EditChatMembersScreen)
local QuickStartSquadInviteFriendsScreen = require(AppChat.Components.Squads.QuickStartSquadInviteFriendsScreen)

local createOverlayTopBarStackNavigatorWithFocus = require(AppChat.Navigators.createOverlayTopBarStackNavigatorWithFocus)
local getFFlagAppChatRemoveDynamicRequires = require(AppChat.Flags.getFFlagAppChatRemoveDynamicRequires)
local FFlagEnablePartyQuickStartButton = require(parent.SharedFlags).FFlagEnablePartyQuickStartButton
local FFlagAppChatDisableAbsorbInputSelectable = require(AppChat.Flags.FFlagAppChatDisableAbsorbInputSelectable)

local function wrapScreenInOverlayNavigator(key, screen) -- 3 equivalent calls inferred from this helper
	return createOverlayTopBarStackNavigatorWithFocus({
		{ [key] = screen },
	})
end

local navigationOptions = {
	backButtonEnabled = true,
	tabBarVisible = true,
	overlayEnabled = true,
	overlayTransparency = 0.5,
	absorbInput = true,
}

local list = {
	{
		[EnumScreens.ChatLanding] = {
			screen = ChatLandingScreenWithSwitchNavigator,
			navigationOptions = if getFFlagAppChatRemoveDynamicRequires()
				then function()
					return { backButtonEnabled = false, tabBarVisible = true }
				end
				else {
					backButtonEnabled = false,
					tabBarVisible = true,
				},
		},
	},
	{
		CreateNewChatScreenWrapper = {
			screen = wrapScreenInOverlayNavigator(EnumScreens.CreateNewChat, CreateNewChatScreen), -- inferred equivalent call
			navigationOptions = navigationOptions,
		},
	},
	{
		EditChatMembersScreenWrapper = {
			screen = wrapScreenInOverlayNavigator(EnumScreens.EditChatMembers, EditChatMembersScreen), -- inferred equivalent call
			navigationOptions = navigationOptions,
		},
	},
}

if SquadQuickStartExperimentation.getPartyQuickStartChangesEnabled() and FFlagEnablePartyQuickStartButton then
	table.insert(list, {
		CreatePartyQuickStartWrapper = {
			screen = wrapScreenInOverlayNavigator( -- inferred equivalent call
				EnumScreens.QuickStartSquadInviteFriends,
				QuickStartSquadInviteFriendsScreen
			),

			navigationOptions = navigationOptions,
		},
	})
end

return RoactNavigation.createRobloxStackNavigator(list, {
	defaultNavigationOptions =
		if FFlagAppChatDisableAbsorbInputSelectable then { absorbInputSelectable = false } else nil,

	mode = RoactNavigation.StackPresentationStyle.Overlay,
})