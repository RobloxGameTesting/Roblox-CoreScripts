local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SocialExperiments = require(parent.SocialExperiments)

local SquadQuickStartExperimentation = SocialExperiments.SquadQuickStartExperimentation

local EnumScreens = require(AppChat.EnumScreens)
local ChatLandingScreen = require(AppChat.Components.ChatLanding.ChatLandingScreen)
local ChatConversationScreen = require(AppChat.Components.ChatConversation.ChatConversationScreen)
local ChatDetailsScreen = require(AppChat.Components.ChatDetails.ChatDetailsScreen)
local ChatDetailsNavigationOptions = require(AppChat.Components.ChatDetails.ChatDetailsNavigationOptions)
local CreateNewChatScreen = require(AppChat.Components.CreateNewChat.CreateNewChatScreen)
local EditChatMembersScreen = require(AppChat.Components.EditChatMembers.EditChatMembersScreen)
local SquadInviteFriendsScreen = require(AppChat.Components.Squads.SquadInviteFriendsScreen)
local SquadLobbyScreen = require(AppChat.Components.Squads.SquadLobbyScreen)
local QuickStartSquadInviteFriendsScreen = require(AppChat.Components.Squads.QuickStartSquadInviteFriendsScreen)
local GetFFlagIsSquadEnabled = require(parent.SharedFlags).GetFFlagIsSquadEnabled
local getFFlagAppChatRemoveDynamicRequires = require(AppChat.Flags.getFFlagAppChatRemoveDynamicRequires)
local FFlagEnablePartyQuickStartButton = require(parent.SharedFlags).FFlagEnablePartyQuickStartButton

local function getChatDetailsNavigationOptions(p)
	return ChatDetailsNavigationOptions.getNavigationOptions(p, { tabBarVisible = false })
end

local ChatLandingStackNavigatorScreens = {
	{
		[EnumScreens.ChatLanding] = {
			screen = ChatLandingScreen,
			navigationOptions = if getFFlagAppChatRemoveDynamicRequires()
				then function()
					return { isRoot = true, backButtonEnabled = false, tabBarVisible = true }
				end
				else {
					isRoot = true,
					backButtonEnabled = false,
					tabBarVisible = true,
				},
		},
	},
	{
		[EnumScreens.ChatConversation] = {
			screen = ChatConversationScreen,
			navigationOptions = {
				backButtonEnabled = true,
				tabBarVisible = false,
				lockIconEnabled = true,
				absorbInput = false,
			},
		},
	},
	{
		[EnumScreens.ChatDetails] = {
			screen = ChatDetailsScreen,
			navigationOptions = getChatDetailsNavigationOptions,
		},
	},
	{
		[EnumScreens.CreateNewChat] = {
			screen = CreateNewChatScreen,
			navigationOptions = {
				backButtonEnabled = true,
				tabBarVisible = false,
			},
		},
	},
	{
		[EnumScreens.EditChatMembers] = {
			screen = EditChatMembersScreen,
			navigationOptions = {
				backButtonEnabled = true,
				tabBarVisible = false,
			},
		},
	},
}

if GetFFlagIsSquadEnabled() then
	table.insert(ChatLandingStackNavigatorScreens, {
		[EnumScreens.SquadLobby] = {
			screen = SquadLobbyScreen.CompactSquadLobbyScreen,
			navigationOptions = {
				backButtonEnabled = true,
				tabBarVisible = false,
			},
		},
	})

	if SquadQuickStartExperimentation.getPartyQuickStartChangesEnabled() and FFlagEnablePartyQuickStartButton then
		table.insert(ChatLandingStackNavigatorScreens, {
			[EnumScreens.QuickStartSquadInviteFriends] = {
				screen = QuickStartSquadInviteFriendsScreen,
				navigationOptions = {
					backButtonEnabled = true,
					tabBarVisible = false,
				},
			},
		})
	end

	table.insert(ChatLandingStackNavigatorScreens, {
		[EnumScreens.SquadInviteFriends] = {
			screen = SquadInviteFriendsScreen,
			navigationOptions = {
				backButtonEnabled = true,
				tabBarVisible = false,
				headerText = if FFlagEnablePartyQuickStartButton
					then {
						raw = "Feature.Squads.Action.Add",
						shouldLocalize = true,
					}
					else nil,
			},
		},
	})
end

return ChatLandingStackNavigatorScreens