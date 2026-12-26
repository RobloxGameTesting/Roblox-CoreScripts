local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent
local GroupsWrapperContext = require(script.Parent.GroupsWrapperContext)
local React = require(parent.React)

local function useGroupsWrapperContext()
	return React.useContext(GroupsWrapperContext)
end

return useGroupsWrapperContext