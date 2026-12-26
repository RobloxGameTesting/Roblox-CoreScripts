local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local Foundation = require(parent.Foundation)
local Responsive = require(parent.Responsive)

local EnumScreens = require(AppChat.EnumScreens)
local SystemMenuTopBar = require(AppChat.Components.TopBar.SystemMenuTopBar)
local configureTopBarWithNavigationOptions = require(AppChat.configureTopBarWithNavigationOptions)
local isolatedAutoFocusNavigation = require(AppChat.Navigators.isolatedAutoFocusNavigation)
local FFlagAppChatPerfTracking = require(AppChat.Flags.FFlagAppChatPerfTracking)
local AppChatPerfTracker = require(AppChat.Telemetry.AppChatPerfTracker)
local FFlagFixPaginatedChatMembersCutoff = require(AppChat.Flags.FFlagFixPaginatedChatMembersCutoff)

local function getActiveRouteName(navigation)
	local state = navigation and navigation.state
	if not state or not state.routes or not state.index then
		return nil
	end
	while state and state.routes and state.index do
		local route = state.routes[state.index]
		if not route then
			break
		end
		if route.routes and route.index then
			state = route
		else
			return route.routeName
		end
	end
	return nil
end

local function wrapInOverlay(robloxStackNavigator) -- 1 equivalent call inferred from this helper
	return function(props)
		local breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)
		local breakpointYOrSmaller = Responsive.useBreakpointYOrSmaller(Responsive.Keys.Small)
		local xOffset = if breakpointXOrSmaller then -24 else -360
		local yOffset = if breakpointYOrSmaller then -24 else -72
		local udim = UDim2.new(1, xOffset, 1, yOffset)

		local topBar
		if FFlagAppChatPerfTracking then
			AppChatPerfTracker.start(AppChatPerfTracker.Events.TopBarRenderInterval)
		end
		local activeRouteName = getActiveRouteName(props.navigation)

		if
			activeRouteName == EnumScreens.CreateNewChat
			or activeRouteName == EnumScreens.EditChatMembers
			or activeRouteName == EnumScreens.QuickStartSquadInviteFriends
		then
			topBar = React.createElement(SystemMenuTopBar, {
				screenName = activeRouteName,
				navigation = props.navigation,
			})
		end
		if not topBar then
			topBar = configureTopBarWithNavigationOptions(props.navigation)
		end

		return React.createElement(Foundation.View, {
			tag = "col position-center-center anchor-center-center radius-large clip bg-surface-0",
			Size = udim,
			sizeConstraint = {
				MaxSize = Vector2.new(1000, 800),
				MinSize = Vector2.new(0, 0),
			},
		}, {
			topBar = topBar,
			overlayContent = React.createElement(robloxStackNavigator, props),
		})
	end
end

local function createOverlayTopBarStackNavigatorWithFocus(p)
	local robloxStackNavigator = RoactNavigation.createRobloxStackNavigator(p, {
		defaultNavigationOptions = {
			isDialog = true,
			absorbInputSelectable = if FFlagFixPaginatedChatMembersCutoff then false else nil,
		},
	})

	local OverlayNavigatorConnector = React.PureComponent:extend("OverlayNavigatorConnector")
	OverlayNavigatorConnector.router = robloxStackNavigator.router

	local result = isolatedAutoFocusNavigation(
		wrapInOverlay(robloxStackNavigator), -- inferred equivalent call
		FocusNavigableSurfaceIdentifierEnum.PopUp
	)

	function OverlayNavigatorConnector:render()
		return React.createElement(result, self.props)
	end

	return OverlayNavigatorConnector
end

return createOverlayTopBarStackNavigatorWithFocus