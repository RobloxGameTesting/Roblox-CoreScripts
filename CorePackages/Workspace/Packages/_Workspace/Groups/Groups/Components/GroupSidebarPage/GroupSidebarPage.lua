local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local React = require(parent.React)
local GroupSidebarPageView = require(script.Parent.GroupSidebarPageView)
local useGroupSidebarPageViewModel = require(script.Parent.useGroupSidebarPageViewModel)

local function GroupSidebarPage()
	local groupSidebarPageViewModel = useGroupSidebarPageViewModel()
	return React.createElement(GroupSidebarPageView, groupSidebarPageViewModel)
end

return GroupSidebarPage