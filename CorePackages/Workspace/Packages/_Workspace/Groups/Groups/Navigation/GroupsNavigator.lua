local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Navigation = require(parent.Navigation)
local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui
local FFlagEnableGroupHeader = require(parent.SharedFlags).FFlagEnableGroupHeader
local FFlagEnableCommunityVerificationModal = require(parent.ProfilePlatform.FFlagEnableCommunityVerificationModal)

local constants = require(Groups.Common.constants)
local GroupOverviewPane = require(Groups.Components.GroupOverviewPane)

local v
local GroupsPage = require(Groups.Components.GroupsPage)
local useGroupHeaderBackAction = require(Groups.Hooks.useGroupHeaderBackAction)
local GroupsRoutes = require(script.Parent.GroupsRoutes)
local useGroupOverviewRouteViewModel = require(script.Parent.useGroupOverviewRouteViewModel)
local getGroupsTransitionConfig = require(script.Parent.getGroupsTransitionConfig)

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local function renderGroupsPage(_)
	return React.createElement(GroupsPage)
end

local function GroupOverviewRoute(props)
	v = v or require(Groups.Components.GroupPageFrame)
	local navigation = props.navigation
	local param = navigation.getParam("groupId", nil)
	local param2 = navigation.getParam("source", nil)

	local groupOverviewRouteViewModel = useGroupOverviewRouteViewModel(param)

	return React.createElement(v, {
		groupId = groupOverviewRouteViewModel.groupId,
		locationTab = constants.OVERVIEW_LOCATION_TAB,
		enterFrom = param2,
		includeNavigationHeaderBar = true,
		onCloseActivated = navigation.goBack,
	}, {
		Pane = React.createElement(GroupOverviewPane, {
			groupId = param,
			source = param2,
		}),
	})
end

local function renderGroupOverviewPane(p)
	return React.createElement(GroupOverviewPane, { navigation = p.navigation })
end

local function CommunityVerificationModalRoute(props)
	local navigation = props.navigation

	local earlyIsFocused = Navigation.useEarlyIsFocused()
	local ref = useGroupHeaderBackAction("CommunityVerificationModalBack", earlyIsFocused, navigation.goBack)

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ref = ref,
	}, {
		FocusRoot = React.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			isAutoFocusRoot = true,
			isIsolated = true,
		}, {
			Alert = React.createElement(require(parent.ProfilePlatform.CommunityVerificationModal), {
				disabledReason = navigation.getParam("disabledReason", nil),
			}),
		}),
	})
end

local list = {
	{
		[GroupsRoutes.GroupsPage] = { screen = renderGroupsPage },
	},
	{
		[GroupsRoutes.GroupOverviewPane] = {
			screen = if FFlagEnableGroupHeader then GroupOverviewRoute else renderGroupOverviewPane,
			navigationOptions = { disableBackButton = false },
		},
	},
}

if FFlagEnableGroupHeader and FFlagEnableCommunityVerificationModal then
	table.insert(list, {
		[GroupsRoutes.CommunityVerificationModal] = {
			screen = CommunityVerificationModalRoute,
			navigationOptions = {
				overlayEnabled = true,
				transparent = true,
				overlayTransparency = 0.5,
				absorbInput = true,
			},
		},
	})
end

return RoactNavigation.createRobloxStackNavigator(list, {
	initialRouteName = GroupsRoutes.GroupsPage,
	keepVisitedScreensMounted = false,
	backBehavior = RoactNavigation.BackBehavior.History,

	transitionConfig = if FFlagEnableGroupSidebarSdui then getGroupsTransitionConfig else nil,
})