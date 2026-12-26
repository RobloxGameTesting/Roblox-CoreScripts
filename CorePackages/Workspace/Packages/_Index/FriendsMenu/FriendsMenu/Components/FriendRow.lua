local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local Components = FriendsMenu.Components
local parent = FriendsMenu.Parent
local Context = FriendsMenu.Context
local Enums = FriendsMenu.Enums

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Cryo = require(parent.Cryo)
local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableCommonFriendsMenu = SharedFlags.GetFFlagEnableCommonFriendsMenu
local GetFFlagFriendsMenuDummyLoadingFriendsFix = SharedFlags.GetFFlagFriendsMenuDummyLoadingFriendsFix
local FFlagGameInviteLegacyListJoin = SharedFlags.FFlagGameInviteLegacyListJoin

local Foundation = require(parent.Foundation)
local useCursor = Foundation.Hooks.useCursor

local FriendThumbnail = require(Components.FriendThumbnail)
local FriendsMenuButton = require(Components.FriendsMenuButton)
local FriendInfo = require(Components.FriendInfo)
local FriendsMenuCheckbox = require(Components.FriendsMenuCheckbox)
local context = if GetFFlagEnableCommonFriendsMenu()
	then require(Context.InviteCallbackContext)
	else require(Context.InviteFriendContext)

local SelectedUsersContext = require(Context.SelectedUsersContext)

local FriendMenuType = require(Enums.FriendMenuType)

local useStyle = UIBlox.Core.Style.useStyle
local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)

local udim = UDim2.new(1, 0, 0.5, 0)
local vector2 = Vector2.new(1, 0.5)

local function fn() end

local v = {
	sidePadding = 24,
	isFullRowActivatable = false,
	backgroundTransparency = nil,
}

local function FriendRow(p)
	local joined = Cryo.Dictionary.join(v, p)
	local isHoverRow, setIsHoverRow = React.useState(false)
	local style = useStyle()
	local theme = style.Theme
	local friend = joined.friend
	assert(friend, "friend should be non-nil. Silence type checker.")
	local context2 = React.useContext(context)
	local selectedUsers = React.useContext(SelectedUsersContext)
	local sidePadding = joined.sidePadding

	local cursor = useCursor(Foundation.Enums.CursorType.RoundedSlot)

	local autoButtonColor = joined.isFullRowActivatable and not joined.isFetchingFriends

	local onInvite = React.useCallback(
		function()
			if context2 and context2.inviteSingleFriend and not friend.isLoadingPlaceholder then
				context2.inviteSingleFriend(friend.id, joined.layoutOrder)
			end
		end,
		{
			context2,
			context2.inviteSingleFriend,
			friend.id,
			friend.isLoadingPlaceholder,
			joined.layoutOrder,
		}
	)

	local callback = React.useCallback(
		function()
			if selectedUsers.isFriendSelected(joined.friend.id) then
				selectedUsers.removeFriend(joined.friend.id, joined.friend.displayName)
			else
				selectedUsers.addFriend(joined.friend.id, joined.friend.displayName)
			end
		end,
		{
			selectedUsers.isFriendSelected,
			selectedUsers.removeFriend,
			selectedUsers.addFriend,
			joined.friend.id,
		}
	)

	local callback2 = React.useCallback(
		function()
			if not autoButtonColor or GetFFlagFriendsMenuDummyLoadingFriendsFix() and friend.isLoadingPlaceholder then
				return
			end

			if joined.menuType ~= FriendMenuType.MultiSelect then
				onInvite()
				return
			end

			callback()
		end,
		{
			autoButtonColor,
			joined.menuType,
			onInvite,
			callback,
			friend.isLoadingPlaceholder,
		}
	)

	return React.createElement("ImageButton", {
		Size = UDim2.new(1, 0, 0, 72),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = isHoverRow and theme.BackgroundOnHover.Color or theme.BackgroundDefault.Color,
		BackgroundTransparency = if isHoverRow then theme.BackgroundOnHover.Transparency
			elseif joined.backgroundTransparency then joined.backgroundTransparency
			else theme.BackgroundDefault.Transparency,
		BorderSizePixel = 0,
		LayoutOrder = joined.layoutOrder,
		SelectionImageObject = if joined.isFullRowActivatable then cursor else nil,
		[React.Event.MouseEnter] = function()
			if not joined.isFetchingFriends then
				setIsHoverRow(true)
			end
		end,
		[React.Event.MouseLeave] = function()
			setIsHoverRow(false)
		end,
		[React.Event.Activated] = if GetFFlagFriendsMenuDummyLoadingFriendsFix() and friend.isLoadingPlaceholder or not autoButtonColor
			then fn
			else callback2,

		AutoButtonColor = autoButtonColor,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 12),
		}),
		Padding = React.createElement("UIPadding", {
			PaddingRight = UDim.new(0, sidePadding),
			PaddingLeft = UDim.new(0, sidePadding),
			PaddingBottom = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8),
		}),
		ThumbnailAndPresenceWrapper = React.createElement(FriendThumbnail, {
			friend = friend,
			isHoverRow = isHoverRow,
			size = UDim2.new(0, 56, 0, 56),
			position = UDim2.new(0, 0, 0.5, 0),
			anchorPoint = Vector2.new(0, 0.5),
			isFetchingFriends = joined.isFetchingFriends,
			LayoutOrder = 1,
		}),

		UserInfo = if FFlagGameInviteLegacyListJoin and joined.renderJoinButton
			then React.createElement("Frame", {
				Size = UDim2.new(1, -134, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Horizontal,
					Padding = UDim.new(0, 12),
				}),
				FriendInfo = React.createElement(FriendInfo, {
					position = UDim2.new(0, 0, 0, 0),
					size = UDim2.fromScale(1, 0),
					friend = friend,
					isFetchingFriendsNames = joined.isFetchingFriendsNames,
					LayoutOrder = 1,
				}),
				JoinButton = joined.renderJoinButton(friend, 2),
			})
			else React.createElement(FriendInfo, {
				position = UDim2.new(0, 56, 0, 0),
				size = UDim2.new(1, -134, 0, 0),
				friend = friend,
				isFetchingFriendsNames = joined.isFetchingFriendsNames,
				LayoutOrder = 2,
			}),
		InviteButton = if joined.menuType == FriendMenuType.MultiSelect
			then React.createElement(FriendsMenuCheckbox, {
				size = UDim2.new(0, 66, 0, 36),
				position = udim,
				anchorPoint = vector2,
				friend = friend,
				isDisabled = joined.isFetchingFriends,
				layoutOrder = 3,
				selectable = if joined.isFullRowActivatable then false else nil,
			})
			else React.createElement(FriendsMenuButton, {
				size = UDim2.new(0, 66, 0, 36),
				position = udim,
				anchorPoint = vector2,
				friend = friend,
				onInvite = onInvite,
				isFullRowActivatable = joined.isFullRowActivatable,
				layoutOrder = 3,
			}),
	})
end

return FriendRow