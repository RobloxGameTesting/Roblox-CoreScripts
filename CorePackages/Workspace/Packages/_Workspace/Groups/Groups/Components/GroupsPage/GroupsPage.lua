local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local useEffectOnce = RoactUtils.Hooks.useEffectOnce

local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui

local v
local useIsCompactTouch = if FFlagEnableGroupOverviewPane then require(Groups.Hooks.useIsCompactTouch) else nil

local Foundation = require(parent.Foundation)
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local AppBlox = require(parent.AppBlox)
local FullscreenPageWithSafeArea = AppBlox.FullscreenPageWithSafeArea

local GroupOverviewPane = if FFlagEnableGroupOverviewPane then require(Groups.Components.GroupOverviewPane) else nil

local GroupsList = require(Groups.Components.GroupsList)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local Hooks = require(Groups.Hooks)
local useGroupsListData = Hooks.useGroupsListData

local useGroupsAnalytics = require(Groups.Hooks.useGroupsAnalytics)
local EventNames = require(Groups.Analytics.EventNames)

local function GroupsPage(_)
	if FFlagEnableGroupSidebarSdui then
		v = v or require(Groups.Components.GroupSidebarPage)
		return React.createElement(v)
	end
	local groupsWrapperContext = useGroupsWrapperContext()
	local tokens = useTokens()
	local groupsListData = useGroupsListData(groupsWrapperContext.userId)
	local groupsAnalytics = useGroupsAnalytics()
	local isCompactTouch = false
	if FFlagEnableGroupOverviewPane then
		isCompactTouch = useIsCompactTouch()
	end

	useEffectOnce(function()
		groupsAnalytics.fireAnalyticsEvent(EventNames.GroupsListPageExposure)
	end, not groupsListData.isLoading and not groupsListData.loadFailure)

	local element = React.createElement(GroupsList, {
		layoutOrder = 1,
		groupsList = groupsListData.groupsList,
		canCreateGroup = groupsListData.canCreateGroup,
		isLoading = groupsListData.isLoading,
		loadFailure = groupsListData.loadFailure,
	})

	local groupsPageContent
	if FFlagEnableGroupOverviewPane and not isCompactTouch then
		groupsPageContent = React.createElement(
			View,
			{ testId = "GroupsPage.DesktopLayout", tag = "row size-full-full" },
			{
				Sidebar = React.createElement(View, {
					LayoutOrder = 1,
					Size = UDim2.new(0, 327, 1, 0),
					tag = "col padding-xlarge",
					testId = "GroupsPage.Sidebar",
				}, { GroupsList = element }),
				Divider = React.createElement(View, {
					LayoutOrder = 2,
					Size = UDim2.new(0, 1, 1, 0),
					backgroundStyle = tokens.Color.Surface.Surface_300,
					testId = "GroupsPage.Divider",
				}),
				MainPage = React.createElement(
					View,
					{ LayoutOrder = 3, tag = "fill size-0-full clip", testId = "GroupsPage.Overview" },
					{
						GroupOverviewPane = React.createElement(GroupOverviewPane, {
							groupId = groupsWrapperContext.groupId,
							source = groupsWrapperContext.groupOverviewPaneSource,
						}),
					}
				),
			}
		)
	else
		groupsPageContent = React.createElement(
			View,
			{ tag = "col size-full-full padding-x-xlarge padding-y-xxlarge", testId = "GroupsPage.SinglePane" },
			{ Content = element }
		)
	end

	return React.createElement(FullscreenPageWithSafeArea, {
		includeStatusBar = true,
		BackgroundColor3 = tokens.Color.Surface.Surface_0.Color3,
		BackgroundTransparency = tokens.Color.Surface.Surface_0.Transparency,
	}, { GroupsPageContent = groupsPageContent })
end

return GroupsPage