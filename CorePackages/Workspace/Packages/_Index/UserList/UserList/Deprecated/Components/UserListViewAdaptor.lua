local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local UserListPeekView = require(script.Parent.UserListPeekView)
local Enums = require(UserList.Common.Enums)
local AppFormFactor = Enums.AppFormFactor
local Foundation = require(parent.Foundation)
local View = Foundation.View
local useListFormFactor = require(UserList.Hooks.useListFormFactor)
local Types = require(UserList.Common.Types)

local v = {
	position = UDim2.fromScale(0, 0),
	size = UDim2.fromScale(1, 1),
	anchorPoint = Vector2.new(0, 0),
}

local function UserListViewAdaptor(props)
	local listFormFactor = useListFormFactor()
	local isCompact = listFormFactor.formFactor == AppFormFactor.Compact
	local hasWideModePeekViewLayout = not isCompact and props.wideModePeekViewLayout ~= nil
	local result = React.useMemo(function()
		if hasWideModePeekViewLayout then
			return props.wideModePeekViewLayout
		end
		return v
	end, { listFormFactor.formFactor, props.wideModePeekViewLayout })

	if not isCompact and not hasWideModePeekViewLayout then
		return nil
	end

	return React.createElement(View, {
		Size = result.size,
		Position = result.position,
		AnchorPoint = result.anchorPoint,
	}, {
		UserListPeekView = React.createElement(UserListPeekView, {
			users = props.users,
			title = props.title,
			onLoadMore = props.onLoadMore,
			onUserSelected = props.onUserSelected,
			hasMore = props.hasMore,
		}),
	})
end

return UserListViewAdaptor