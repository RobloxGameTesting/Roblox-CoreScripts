local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps

local ComponentsSocialTabsPage = require(SocialTabsPage.Components.SocialTabsPage)
local SocialTabsPageRouter = require(script.Parent.SocialTabsPageRouter)

local useProfileDockedPanelWidth = require(parent.ProfilePlatformCommon).Hooks.useProfileDockedPanelWidth
local useIsProfileSplitDetail = require(parent.ProfilePlatformCommon).Hooks.useIsProfileSplitDetail
local useStatusBarHeight = require(parent.RobloxAppHooks).useStatusBarHeight
local FFlagSocialTabsPageSplitPaneLayout = require(parent.SharedFlags).FFlagSocialTabsPageSplitPaneLayout

local robloxSwitchNavigator = RoactNavigation.createRobloxSwitchNavigator(SocialTabsPageRouter, {
	resetOnBlur = false,
	keepVisitedScreensMounted = true,
	backBehavior = RoactNavigation.BackBehavior.None,
})

local function SocialTabsPageNavigatorComponent(props)
	local navigation = props.navigation

	local navigationProps = useNavigationProps(function(_, data)
		return {
			profileId = data.profileId,
			title = data.title,
			initialTabId = data.initialTabId,
			tabConfig = data.tabConfig,
			dockToProfilePanel = data.dockToProfilePanel,
		}
	end)

	local pageWidth = useProfileDockedPanelWidth(navigationProps.dockToProfilePanel)
	local isProfileSplitDetail = if FFlagSocialTabsPageSplitPaneLayout then useIsProfileSplitDetail() else false
	local statusBarHeight = if FFlagSocialTabsPageSplitPaneLayout then useStatusBarHeight() else 0

	local renderNavigator = React.useCallback(function()
		return React.createElement(robloxSwitchNavigator, { navigation = navigation })
	end, { navigation })

	return React.createElement(ComponentsSocialTabsPage, {
		renderNavigator = renderNavigator,
		tabConfig = navigationProps.tabConfig,
		profileId = navigationProps.profileId,
		title = navigationProps.title,
		initialTabId = navigationProps.initialTabId,
		pageWidth = pageWidth,
		fillContainer = if FFlagSocialTabsPageSplitPaneLayout and isProfileSplitDetail then true else nil,
		topInset = if FFlagSocialTabsPageSplitPaneLayout and isProfileSplitDetail then statusBarHeight else nil,
		hideBackButton = if FFlagSocialTabsPageSplitPaneLayout and isProfileSplitDetail then true else nil,
	})
end

local SocialTabsPageNavigator = React.PureComponent:extend("SocialTabsPageNavigatorClassWrapper")

function SocialTabsPageNavigator:render()
	return React.createElement(SocialTabsPageNavigatorComponent, self.props)
end

SocialTabsPageNavigator.router = robloxSwitchNavigator.router

return SocialTabsPageNavigator