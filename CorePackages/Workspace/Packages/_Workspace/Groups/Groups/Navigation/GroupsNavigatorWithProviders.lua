local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)

local GroupsPage = require(Groups.Components.GroupsPage)
local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui

local v
local fn
local GroupsNavigator = if FFlagEnableGroupOverviewPane then require(script.Parent.GroupsNavigator) else nil
local GroupsRoutes = if FFlagEnableGroupOverviewPane then require(script.Parent.GroupsRoutes) else nil
local useIsCompactTouch = if FFlagEnableGroupOverviewPane then require(Groups.Hooks.useIsCompactTouch) else nil
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)
local initializeGroupsAnalytics = require(Groups.Analytics.initializeGroupsAnalytics)
local GroupsAnalyticsContext = require(Groups.Analytics.GroupsAnalyticsContext)

local function GroupsWithContext(props)
	local groupsWrapperContext = useGroupsWrapperContext()
	if FFlagEnableGroupSidebarSdui then
		v = v or require(Groups.Contexts.GroupSidebarProvider)
		fn = fn or require(Groups.Common.getGroupSduiPageConfig).isValidGroupId
	end
	if FFlagEnableGroupOverviewPane then
		local isCompactTouch = useIsCompactTouch()
		local ref = React.useRef(nil)
		React.useEffect(
			function()
				if groupsWrapperContext.groupId == nil then
					ref.current = nil
					return
				end

				if groupsWrapperContext.expandedBranch then
					return
				end

				if props.navigation and isCompactTouch and ref.current ~= groupsWrapperContext.groupId then
					ref.current = groupsWrapperContext.groupId
					props.navigation.navigate(GroupsRoutes.GroupOverviewPane, {
						groupId = groupsWrapperContext.groupId,
						source = groupsWrapperContext.groupOverviewPaneSource,
					})
				end
			end,
			{
				groupsWrapperContext.groupId,
				groupsWrapperContext.groupOverviewPaneSource,
				groupsWrapperContext.expandedBranch,
				props.navigation,
				isCompactTouch,
			}
		)
	end

	local value = React.useMemo(function()
		local result = initializeGroupsAnalytics()
		result.updateInfoForAllEvents({ userId = groupsWrapperContext.userId })
		return result
	end, { groupsWrapperContext.userId })

	local initialExpanded = if FFlagEnableGroupSidebarSdui
		then React.useMemo(function()
			if not fn(groupsWrapperContext.groupId) then
				return nil
			end
			local set = { [`group:{groupsWrapperContext.groupId}`] = true }
			if groupsWrapperContext.expandedBranch == "posts" then
				set[`forums:{groupsWrapperContext.groupId}`] = true
			end
			return set
		end, { groupsWrapperContext.expandedBranch, groupsWrapperContext.groupId })
		else nil

	local children
	if FFlagEnableGroupOverviewPane then
		children = {
			GroupsContent = React.createElement(GroupsNavigator, props),
		}
	else
		children = {
			GroupsPage = React.createElement(GroupsPage, props),
		}
	end

	return React.createElement(
		GroupsAnalyticsContext.Provider,
		{ value = value },
		if FFlagEnableGroupSidebarSdui then React.createElement(v, {
			resetKey = `{groupsWrapperContext.userId}:{groupsWrapperContext.groupId or "primary"}:{groupsWrapperContext.expandedBranch or ""}`,

			initialGroupId = if groupsWrapperContext.expandedBranch then nil else groupsWrapperContext.groupId,
			initialExpanded = initialExpanded,
			revealGroupId = groupsWrapperContext.groupId,
			enterFrom = groupsWrapperContext.enterFrom,
		}, children) else children
	)
end

if not FFlagEnableGroupOverviewPane then
	return GroupsWithContext
end

local GroupsNavigatorWithProviders = React.PureComponent:extend("GroupsNavigatorWithProviders")

function GroupsNavigatorWithProviders:render()
	return React.createElement(GroupsWithContext, self.props)
end

GroupsNavigatorWithProviders.router = GroupsNavigator.router

return GroupsNavigatorWithProviders