local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local parent = FriendsMenu.Parent
local Context = FriendsMenu.Context

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox

local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)

local SelectedUsersContext = require(Context.SelectedUsersContext)

local function FriendsMenuCheckbox(props)
	local selectedUsers = React.useContext(SelectedUsersContext)

	local onActivated = React.useCallback(
		function()
			if selectedUsers.isFriendSelected(props.friend.id) then
				selectedUsers.removeFriend(props.friend.id)
			else
				selectedUsers.addFriend(props.friend.id, props.friend.displayName)
			end
		end,
		{
			selectedUsers.isFriendSelected(props.friend.id),
			selectedUsers.removeFriend,
			selectedUsers.addFriend,
			props.friend.id,
		}
	)

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.XY,
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, {
		CheckboxAlignment = React.createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		Button = React.createElement(Checkbox, {
			onActivated = onActivated,
			isChecked = selectedUsers.isFriendSelected(props.friend.id),
			label = "",
			isDisabled = props.isDisabled,
			Selectable = props.selectable,
		}),
	})
end

return FriendsMenuCheckbox