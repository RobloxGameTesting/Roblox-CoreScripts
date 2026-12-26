local script2 = script
local parent = script:FindFirstAncestor("Groups").Parent

local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui
local FFlagEnableGroupOverviewPane = require(parent.SharedFlags).FFlagEnableGroupOverviewPane

return {
	useGroupsListData = require(script2.useGroupsListData),
	useMembersFollowersLabel = require(script2.useMembersFollowersLabel),
	useGroupsAnalytics = require(script2.useGroupsAnalytics),
	useFocusReturn = require(script2.useFocusReturn),
	useGroupHeaderBackAction = require(script2.useGroupHeaderBackAction),
	useWebViewReturn =
		if FFlagEnableGroupOverviewPane and FFlagEnableGroupSidebarSdui then require(script2.useWebViewReturn) else nil,

	useFocusSignal = require(script2.useFocusSignal),
}