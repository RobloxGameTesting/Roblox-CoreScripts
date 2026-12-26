local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local RoactNavigation = require(parent.RoactNavigation)
local EnumScreens = require(AppChat.EnumScreens)
local SharedFlags = require(parent.SharedFlags)

local ChatDetails = AppChat.Components.ChatDetails
local GenericDialogType = require(ChatDetails.Dialogs.GenericDialogType)
local EditChatGroupNameDialogScreen = require(ChatDetails.EditChatGroupNameDialog.EditChatGroupNameDialogScreen)
local LeaveGroupDialogScreen = require(ChatDetails.LeaveGroupDialog.LeaveGroupDialogScreen)
local ParticipantDialogScreenDeprecated = require(ChatDetails.ParticipantDialog.ParticipantDialogScreenDeprecated)
local RemoveUserDialogScreen = require(ChatDetails.RemoveUserDialog.RemoveUserDialogScreen)
local AbuseReportScreen = require(AppChat.Components.ChatAbuseReport.AbuseReportScreen)
local FFlagAppChatDisableAbsorbInputSelectable = require(AppChat.Flags.FFlagAppChatDisableAbsorbInputSelectable)

local MessageContextMenuScreen = require(AppChat.Components.ChatConversation.MessageInteraction.MessageContextMenuScreen)
local SquadVoiceChangerOverlay = require(parent.Squads.SquadVoiceChangerOverlay)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local ChatConversation = AppChat.Components.ChatConversation

local CreateUnfilteredChatPartialModalScreen = require(ChatConversation.PartialModal.CreateUnfilteredChatPartialModalScreen)
local LearnMorePartialModalScreen = require(ChatConversation.PartialModal.LearnMorePartialModalScreen)
local SquadVoiceAbuseReportScreen = require(parent.Squads.SquadVoiceAbuseReportScreen)
local ConversationOverlayScreen = require(ChatConversation.PartialModal.ConversationOverlayScreen)
local TrustedFriendsUpsellScreen = require(AppChat.Components.TrustedFriendsUpsell.TrustedFriendsUpsellScreen)
local GroupOSADialogScreen = require(AppChat.Components.OSA.GroupOSADialogScreen)
local makeDialogScreenTelemetryWrapper = require(AppChat.Navigators.makeDialogScreenTelemetryWrapper)
local isolatedAutoFocusNavigation = require(AppChat.Navigators.isolatedAutoFocusNavigation)

local BlockingModal = require(parent.SocialBlockingModal).BlockingModal

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled
local FFlagEnablePartyVoiceChangersInLua = SharedFlags.FFlagEnablePartyVoiceChangersInLua
local chatLandingStackNavigator = require(script.Parent.chatLandingStackNavigator)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)

local ChatLandingStackNavigatorConnector = Roact.Component:extend("ChatLandingStackNavigatorConnector")
ChatLandingStackNavigatorConnector.router = chatLandingStackNavigator.router

function ChatLandingStackNavigatorConnector:render()
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = if FFlagAppChatConsoleFocusFixes then nil else true,
	}, {
		ChatLandingStackNavigator = Roact.createElement(chatLandingStackNavigator, self.props),
	})
end

local list = {
	{ [EnumScreens.ChatLandingStack] = ChatLandingStackNavigatorConnector },
	{
		[GenericDialogType.EditChatGroupNameDialog] = {
			screen = isolatedAutoFocusNavigation(
				EditChatGroupNameDialogScreen,
				FocusNavigableSurfaceIdentifierEnum.PopUp
			),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[GenericDialogType.LeaveGroupDialog] = {
			screen = isolatedAutoFocusNavigation(
				makeDialogScreenTelemetryWrapper(LeaveGroupDialogScreen),
				FocusNavigableSurfaceIdentifierEnum.PopUp
			),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[GenericDialogType.ParticipantDialog] = {
			screen = isolatedAutoFocusNavigation(
				makeDialogScreenTelemetryWrapper(ParticipantDialogScreenDeprecated),
				FocusNavigableSurfaceIdentifierEnum.PopUp
			),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[GenericDialogType.RemoveUserDialog] = {
			screen = isolatedAutoFocusNavigation(RemoveUserDialogScreen, FocusNavigableSurfaceIdentifierEnum.PopUp),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[EnumScreens.CreateUnfilteredChatPartialModal] = {
			screen = isolatedAutoFocusNavigation(
				CreateUnfilteredChatPartialModalScreen,
				FocusNavigableSurfaceIdentifierEnum.PopUp
			),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[EnumScreens.LearnMorePartialModal] = {
			screen = isolatedAutoFocusNavigation(
				LearnMorePartialModalScreen,
				FocusNavigableSurfaceIdentifierEnum.PopUp
			),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
}

table.insert(list, {
	[EnumScreens.AppChatReportAbuse] = {
		screen = isolatedAutoFocusNavigation(AbuseReportScreen, FocusNavigableSurfaceIdentifierEnum.PopUp),
		navigationOptions = {
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})

table.insert(list, {
	[EnumScreens.BlockingModal] = {
		screen = isolatedAutoFocusNavigation(BlockingModal, FocusNavigableSurfaceIdentifierEnum.PopUp),
		navigationOptions = {
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})

table.insert(list, {
	[EnumScreens.MessageContextMenu] = {
		screen = isolatedAutoFocusNavigation(
			MessageContextMenuScreen,
			FocusNavigableSurfaceIdentifierEnum.ContextualMenu
		),
		navigationOptions = {
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})

if GetFFlagIsSquadEnabled() and GetFFlagEnableCrossExpVoice() then
	table.insert(list, {
		[EnumScreens.SquadVoiceReportAbuse] = {
			screen = isolatedAutoFocusNavigation(
				SquadVoiceAbuseReportScreen,
				FocusNavigableSurfaceIdentifierEnum.PopUp
			),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	})
end

table.insert(list, {
	[EnumScreens.ConversationOverlay] = {
		screen = isolatedAutoFocusNavigation(ConversationOverlayScreen, FocusNavigableSurfaceIdentifierEnum.PopUp),
		navigationOptions = {
			overlayEnabled = true,
			transparent = true,
			overlayTransparency = 0.5,
		},
	},
})
table.insert(list, {
	[EnumScreens.TrustedConnectionsUpsell] = {
		screen = isolatedAutoFocusNavigation(TrustedFriendsUpsellScreen, FocusNavigableSurfaceIdentifierEnum.PopUp),
		navigationOptions = {
			transparent = true,
			overlayTransparency = 0.5,
			overlayEnabled = true,
		},
	},
})
table.insert(list, {
	[EnumScreens.GroupOSADialog] = {
		screen = GroupOSADialogScreen,
		navigationOptions = {
			transparent = true,
			overlayTransparency = 0.5,
			overlayEnabled = true,
		},
	},
})

if FFlagEnablePartyVoiceChangersInLua then
	table.insert(list, {
		[EnumScreens.SquadVoiceChangers] = {
			screen = isolatedAutoFocusNavigation(SquadVoiceChangerOverlay, FocusNavigableSurfaceIdentifierEnum.PopUp),
			navigationOptions = {
				overlayEnabled = true,
				overlayTransparency = 0.5,
			},
		},
	})
end

return RoactNavigation.createRobloxStackNavigator(list, {
	defaultNavigationOptions =
		if FFlagAppChatDisableAbsorbInputSelectable then { absorbInputSelectable = false } else nil,

	mode = RoactNavigation.StackPresentationStyle.Overlay,
})