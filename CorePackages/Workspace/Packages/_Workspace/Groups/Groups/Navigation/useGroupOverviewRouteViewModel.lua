local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)

local getGroupSduiPageConfig = require(Groups.Common.getGroupSduiPageConfig)
local useGroupsWrapperContext = require(Groups.Contexts.useGroupsWrapperContext)

local function useGroupOverviewRouteViewModel(p: string?)
	local groupsWrapperContext = useGroupsWrapperContext()
	local groupSduiPageConfig = React.useMemo(function()
		return getGroupSduiPageConfig.getGroupSduiPageConfig("overview", groupsWrapperContext.userId, p)
	end, { groupsWrapperContext.userId, p })

	return {
		groupId = if groupSduiPageConfig then groupSduiPageConfig.groupId else nil,
	}
end

return useGroupOverviewRouteViewModel