local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)

local VerticalUserListSection = require(UserList.Components.VerticalUserList).VerticalUserListSection
local HorizontalUserList = require(UserList.Components.HorizontalUserList).HorizontalUserList
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)

local function UserListLayoutAdaptor(props)
	local v = if props.layoutMode == Enums.LayoutMode.Vertical then VerticalUserListSection else HorizontalUserList

	local clone = table.clone(props)
	clone.layoutMode = nil

	return React.createElement(v, clone)
end

return React.memo(UserListLayoutAdaptor)