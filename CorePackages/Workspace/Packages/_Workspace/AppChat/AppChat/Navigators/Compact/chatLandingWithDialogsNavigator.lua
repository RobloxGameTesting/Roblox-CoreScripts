local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Roact = require(parent.Roact)
local RoactNavigation = require(parent.RoactNavigation)
local EnumScreens = require(AppChat.EnumScreens)
local SharedFlags = require(parent.SharedFlags)
local AppNavBar = require(parent.AppNavBar)

local memoize = require(parent.AppCommonLib).memoize

local ChatDetails = AppChat.Components.ChatDetails
local GenericDialogType = require(ChatDetails.Dialogs.GenericDialogType)
local EditChatGroupNameDialogScreen = require(ChatDetails.EditChatGroupNameDialog.EditChatGroupNameDialogScreen)
local LeaveGroupDialogScreen = require(ChatDetails.LeaveGroupDialog.LeaveGroupDialogScreen)
local ParticipantDialogScreenDeprecated = require(ChatDetails.ParticipantDialog.ParticipantDialogScreenDeprecated)
local RemoveUserDialogScreen = require(ChatDetails.RemoveUserDialog.RemoveUserDialogScreen)
local AbuseReportScreen = require(AppChat.Components.ChatAbuseReport.AbuseReportScreen)

local MessageContextMenuScreen = require(AppChat.Components.ChatConversation.MessageInteraction.MessageContextMenuScreen)
local SquadVoiceChangerOverlay = require(parent.Squads.SquadVoiceChangerOverlay)
local ChatLandingTelemetryLayer = require(AppChat.Telemetry.Layers.ChatLandingTelemetryLayer)
local ChatLandingTelemetryState = require(AppChat.Contexts.TelemetryState.ChatLandingTelemetryState)
local ChatConversationTelemetryLayer = require(AppChat.Telemetry.Layers.ChatConversationTelemetryLayer)
local ChatConversationTelemetryState = require(AppChat.Contexts.TelemetryState.ChatConversationTelemetryState)
local useGetAndSetRef = require(AppChat.Hooks.useGetAndSetRef)
local TrustedFriendsUpsellScreen = require(AppChat.Components.TrustedFriendsUpsell.TrustedFriendsUpsellScreen)
local GroupOSADialogScreen = require(AppChat.Components.OSA.GroupOSADialogScreen)

local ChatConversation = AppChat.Components.ChatConversation

local CreateUnfilteredChatPartialModalScreen = require(ChatConversation.PartialModal.CreateUnfilteredChatPartialModalScreen)
local LearnMorePartialModalScreen = require(ChatConversation.PartialModal.LearnMorePartialModalScreen)
local ConversationOverlayScreen = require(ChatConversation.PartialModal.ConversationOverlayScreen)
local makeDialogScreenTelemetryWrapper = require(AppChat.Navigators.makeDialogScreenTelemetryWrapper)

local configureTopBarWithNavigationOptions = require(AppChat.configureTopBarWithNavigationOptions)
local getChatLandingStackNavigator = require(script.Parent.getChatLandingStackNavigator)

local SquadVoiceAbuseReportScreen = require(parent.Squads.SquadVoiceAbuseReportScreen)
local SystemMenuTopBar = require(AppChat.Components.TopBar.SystemMenuTopBar)
local ChatConversationTopBar = require(AppChat.Components.TopBar.ChatConversationTopBar)
local ChatLandingTopBar = require(AppChat.Components.TopBar.ChatLandingTopBar)
local ChatTopBarBase = require(AppChat.Components.TopBar.ChatTopBarBase)
local SquadAddFriendsIconButton = require(AppChat.Components.Squads.SquadAddFriendsIconButton)
local Provider = require(AppChat.Contexts.ChatPagePadding.Provider)
local ChatDetailsTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDetailsTelemetryLayer)
local ChatDetailsTelemetryState = require(AppChat.Contexts.TelemetryState.ChatDetailsTelemetryState)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local BlockingModal = require(parent.SocialBlockingModal).BlockingModal

local GetFFlagEnableCrossExpVoice = SharedFlags.GetFFlagEnableCrossExpVoice
local GetFFlagIsSquadEnabled = SharedFlags.GetFFlagIsSquadEnabled
local FFlagAppIaScrollAway = SharedFlags.FFlagAppIaScrollAway
local FFlagAppIaScrollAwayFixSocial = SharedFlags.FFlagAppIaScrollAwayFixSocial
local FFlagEnablePartyVoiceChangersInLua = SharedFlags.FFlagEnablePartyVoiceChangersInLua
local FFlagAppChatDisableAbsorbInputSelectable = require(AppChat.Flags.FFlagAppChatDisableAbsorbInputSelectable)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function AppChatNavigatorTelemetryProviders(props)
	local get, set = useGetAndSetRef({})
	local value = React.useCallback(function()
		local result = get()
		return {
			chatLandingListCount = result.chatLandingListCount,
			pendingConversationCount = result.pendingConversationCount,
			unfilteredConversationCount = result.unfilteredConversationCount,
			searchSessionId = result.searchSessionId,
			activeFilters = result.activeFilters,
		}
	end, { get })

	local get2, set2 = useGetAndSetRef({})
	local value2 = React.useCallback(function()
		local result = get2()
		return {
			conversationId = result.conversationId,
			moderationType = result.moderationType,
			userPendingStatus = result.userPendingStatus,
		}
	end, { get2 })

	local _children = props.children

	local get3, set3 = useGetAndSetRef({})
	local value3 = React.useCallback(function()
		local result = get3()
		return {
			participantsCount = result.participantsCount,
			isGroupOwner = result.isGroupOwner,
		}
	end, { get3, get2 })
	local value4 = React.useMemo(function()
		return {
			get = get3,
			set = set3,
		}
	end, { get3, set3 })
	local value5 = React.useMemo(function()
		return {
			get = get,
			set = set,
		}
	end, { get, set })
	local value6 = React.useMemo(function()
		return {
			get = get2,
			set = set2,
		}
	end, { get2, set2 })

	local children = React.createElement(
		ChatDetailsTelemetryState.Provider,
		{ value = value4 },
		React.createElement(ChatDetailsTelemetryLayer.Provider, { value = value3 }, props.children)
	)

	return React.createElement(ChatLandingTelemetryState.Provider, { value = value5 }, {
		React.createElement(ChatLandingTelemetryLayer.Provider, { value = value }, {
			React.createElement(ChatConversationTelemetryState.Provider, { value = value6 }, {
				React.createElement(ChatConversationTelemetryLayer.Provider, { value = value2 }, children),
			}),
		}),
	})
end

local ChatLandingStackNavigatorConnector = Roact.Component:extend("ChatLandingStackNavigatorConnector")
ChatLandingStackNavigatorConnector.router = getChatLandingStackNavigator(UserGameSettings.ReducedMotion).router

function ChatLandingStackNavigatorConnector:init()
	self.state = { shouldReduceMotion = UserGameSettings.ReducedMotion }

	self.getNavigator = memoize(function(p)
		local chatLandingStackNavigator = getChatLandingStackNavigator(p)

		ChatLandingStackNavigatorConnector.router = chatLandingStackNavigator.router
		return chatLandingStackNavigator
	end)

	function self.updateSettings()
		self:setState({ shouldReduceMotion = UserGameSettings.ReducedMotion })
	end
	self.reducedMotionConnection = UserGameSettings:GetPropertyChangedSignal("ReducedMotion")
		:Connect(self.updateSettings)
end

function ChatLandingStackNavigatorConnector:willUnmount()
	if self.reducedMotionConnection then
		self.reducedMotionConnection:Disconnect()
	end
end

local function getActiveRouteName(navigation) -- 1 equivalent call inferred from this helper
	local state = navigation and navigation.state
	if not state or not state.routes or not state.index then
		return nil
	end
	local route = state.routes[state.index]
	if not route then
		return nil
	end

	if route.routes and route.index then
		local route2 = route.routes[route.index]
		return route2 and route2.routeName or route.routeName
	end
	return route.routeName
end

function ChatLandingStackNavigatorConnector:render()
	local screenProps
	if FFlagAppIaScrollAway then
		screenProps = self.props.navigation.getScreenProps("isInExperience", false)
	end

	local v = FFlagAppIaScrollAway and not screenProps and AppNavBar.getScrollAwayEnabled()
	if FFlagAppIaScrollAwayFixSocial then
		local activeChildNavigationOptions = RoactNavigation.getActiveChildNavigationOptions(self.props.navigation)

		v = v and activeChildNavigationOptions.tabBarVisible
	end
	local topBar
	if FFlagAppChatPerfTracking then
		AppChatPerfTracker.start(AppChatPerfTracker.Events.TopBarRenderInterval)
	end
	local activeRouteName = getActiveRouteName(self.props.navigation) -- inferred equivalent call
	if activeRouteName == EnumScreens.CreateNewChat or activeRouteName == EnumScreens.EditChatMembers then
		topBar = Roact.createElement(SystemMenuTopBar, {
			screenName = activeRouteName,
			navigation = self.props.navigation,
		})
	elseif activeRouteName == EnumScreens.ChatConversation then
		topBar = Roact.createElement(ChatConversationTopBar, {
			screenName = EnumScreens.ChatConversation,
			navigation = self.props.navigation,
		})
	elseif activeRouteName == EnumScreens.ChatLanding then
		topBar = Roact.createElement(ChatLandingTopBar, {
			screenName = EnumScreens.ChatLanding,
			navigation = self.props.navigation,
		})
	elseif activeRouteName == EnumScreens.ChatDetails then
		topBar = Roact.createElement(ChatTopBarBase, {
			screenName = EnumScreens.ChatDetails,
			navigation = self.props.navigation,
		})
	elseif activeRouteName == EnumScreens.SquadLobby then
		topBar = Roact.createElement(ChatTopBarBase, {
			screenName = EnumScreens.SquadLobby,
			navigation = self.props.navigation,
			renderRight = function()
				return React.createElement(SquadAddFriendsIconButton, {
					navigation = self.props.navigation,
				})
			end,
		})
	elseif activeRouteName == EnumScreens.SquadInviteFriends then
		topBar = Roact.createElement(ChatTopBarBase, {
			screenName = EnumScreens.SquadInviteFriends,
			navigation = self.props.navigation,
		})
	elseif activeRouteName == EnumScreens.QuickStartSquadInviteFriends then
		topBar = Roact.createElement(ChatTopBarBase, {
			screenName = EnumScreens.QuickStartSquadInviteFriends,
			navigation = self.props.navigation,
		})
	end
	if not topBar then
		topBar = configureTopBarWithNavigationOptions(self.props.navigation)
	end
	local chatLandingStackNavigator = Roact.createElement(AppChatNavigatorTelemetryProviders, {}, {
		layout = if FFlagAppIaScrollAway and v
			then nil
			else Roact.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
		topBar = topBar,
		content = Roact.createElement(Provider, {
			value = {
				left = self.props.navigation.getScreenProps("appChatOuterPadding", 12),
				right = self.props.navigation.getScreenProps("appChatOuterPadding", 12),
			},
		}, {
			navigatorFrame = Roact.createElement("Frame", {
				Size = if FFlagAppIaScrollAway and v
					then UDim2.fromScale(1, 1)
					else UDim2.new(1, 0, 1, -self.props.navigation.getScreenProps("topBarHeight", 0)),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, {
				navigator = Roact.createElement(self.getNavigator(self.state.shouldReduceMotion), self.props),
			}),
		}),
	})
	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = if FFlagAppChatConsoleFocusFixes then nil else true,
	}, { ChatLandingStackNavigator = chatLandingStackNavigator })
end

local list = {
	{ [EnumScreens.ChatLandingStack] = ChatLandingStackNavigatorConnector },
	{
		[GenericDialogType.EditChatGroupNameDialog] = {
			screen = EditChatGroupNameDialogScreen,
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[GenericDialogType.LeaveGroupDialog] = {
			screen = makeDialogScreenTelemetryWrapper(LeaveGroupDialogScreen),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[GenericDialogType.ParticipantDialog] = {
			screen = makeDialogScreenTelemetryWrapper(ParticipantDialogScreenDeprecated),
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[GenericDialogType.RemoveUserDialog] = {
			screen = RemoveUserDialogScreen,
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[EnumScreens.CreateUnfilteredChatPartialModal] = {
			screen = CreateUnfilteredChatPartialModalScreen,
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
	{
		[EnumScreens.LearnMorePartialModal] = {
			screen = LearnMorePartialModalScreen,
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	},
}
table.insert(list, {
	[EnumScreens.AppChatReportAbuse] = {
		screen = AbuseReportScreen,
		navigationOptions = {
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})

table.insert(list, {
	[EnumScreens.BlockingModal] = {
		screen = BlockingModal,
		navigationOptions = {
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})
table.insert(list, {
	[EnumScreens.MessageContextMenu] = {
		screen = MessageContextMenuScreen,
		navigationOptions = {
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})

if GetFFlagIsSquadEnabled() and GetFFlagEnableCrossExpVoice() then
	table.insert(list, {
		[EnumScreens.SquadVoiceReportAbuse] = {
			screen = SquadVoiceAbuseReportScreen,
			navigationOptions = {
				backButtonEnabled = true,
				overlayEnabled = true,
			},
		},
	})
end

table.insert(list, {
	[EnumScreens.ConversationOverlay] = {
		screen = ConversationOverlayScreen,
		navigationOptions = {
			transparent = true,
			overlayTransparency = 0.5,
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})
table.insert(list, {
	[EnumScreens.TrustedConnectionsUpsell] = {
		screen = TrustedFriendsUpsellScreen,
		navigationOptions = {
			transparent = true,
			overlayTransparency = 0.5,
			backButtonEnabled = true,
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
			backButtonEnabled = true,
			overlayEnabled = true,
		},
	},
})

if FFlagEnablePartyVoiceChangersInLua then
	table.insert(list, {
		[EnumScreens.SquadVoiceChangers] = {
			screen = SquadVoiceChangerOverlay,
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