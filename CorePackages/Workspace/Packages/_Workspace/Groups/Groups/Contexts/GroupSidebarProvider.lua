local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local GroupSidebarContext = require(script.Parent.GroupSidebarContext)
local createGroupSidebarState = require(Groups.Stores.createGroupSidebarState)
local FFlagEnableGroupSidebarSdui = require(parent.SharedFlags).FFlagEnableGroupSidebarSdui

local function GroupSidebarProvider(props)
	local resetKey = if FFlagEnableGroupSidebarSdui then props.resetKey else nil
	local groupSidebarState = React.useMemo(function()
		return createGroupSidebarState(
			props.initialGroupId,
			props.initialExpanded,
			props.revealGroupId,
			props.enterFrom
		)
	end, { resetKey, props.initialGroupId, props.initialExpanded, props.revealGroupId, props.enterFrom })
	React.useEffect(function()
		return groupSidebarState.dispose
	end, { groupSidebarState })
	return React.createElement(GroupSidebarContext.Provider, { value = groupSidebarState }, props.children)
end

return GroupSidebarProvider