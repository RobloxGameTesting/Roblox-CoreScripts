local FriendsMenu = script:FindFirstAncestor("FriendsMenu")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local Components = FriendsMenu.Components
local Context = FriendsMenu.Context
local Enums = FriendsMenu.Enums
local parent = FriendsMenu.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local FriendRow = require(Components.FriendRow)
local EmptyFriendsList = require(Components.EmptyFriendsList)
local FriendsListMsg = require(Components.FriendsListMsg)
local FriendsListContext = require(Context.FriendsListContext)
local FriendMenuType = require(Enums.FriendMenuType)
local friendsMenuModalType = require(FriendsMenu.friendsMenuModalType)
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView
local FFlagUpdateInvitesToUsePaginatedFriends = require(FriendsMenu.Flags.FFlagUpdateInvitesToUsePaginatedFriends)
local FFlagGameInviteLegacyListJoin = require(parent.SharedFlags).FFlagGameInviteLegacyListJoin
local FriendsMenuShareGameInviteLink = require(Components.FriendsMenuShareGameInviteLink)
local defineFastFlag = game:DefineFastFlag("EnableFriendsMenuShareGameInviteLink3", false)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local useAppPolicy = UniversalAppPolicy.useAppPolicy

local function FriendsMenuFriendsList(props)
	local friendsList = React.useContext(FriendsListContext)
	local friends = friendsList.friends
	local isFetchingFriends = friendsList.isFetchingFriends

	local isFetchingFriendsNames = isFetchingFriends or friendsList.friendsNames and friendsList.friendsNames.loading
	local isFriendsListFetchFailed = friendsList.isFriendsListFetchFailed
	local hasFriends = friendsList.hasFriends
	local ref = React.useRef(nil)
	local state, setState = React.useState(0)

	React.useEffect(
		function()
			if not UserInputService.GamepadEnabled or props.disableListFocus then
				return
			end
			local current = ref.current
			local screenGui
			if current then
				screenGui = current:FindFirstAncestorOfClass("ScreenGui")
				if screenGui and screenGui.Enabled and GuiService.SelectedCoreObject == nil then
					if not props.disableSelectionParentManagement then
						GuiService:AddSelectionParent(props.parentComponentName, current)
					end
					for _, button in ipairs(current:GetChildren()) do
						if button:IsA("ImageButton") and button.LayoutOrder == 1 then
							GuiService.SelectedCoreObject = button
						end
					end
				end
			end

			return function()
				if
					GuiService.SelectedCoreObject
					and screenGui
					and (
						GuiService.SelectedCoreObject.Parent == nil
						or screenGui:IsAncestorOf(GuiService.SelectedCoreObject)
					)
				then
					GuiService.SelectedCoreObject = nil
				end

				if not props.disableSelectionParentManagement then
					GuiService:RemoveSelectionGroup(props.parentComponentName)
				end
			end
		end,
		{
			friends,
			props.disableListFocus,
			props.disableSelectionParentManagement,
		}
	)

	local appPolicy = useAppPolicy(function(p)
		return p.getExperienceInviteShareLinkEnabled()
	end)

	local v = defineFastFlag
		and props.parentComponentName == "GameInviteModal"
		and game.GameId > 0
		and props.gameDetailsData
		and props.gameDetailsData.isCoreScript
		and props.gameDetailsData.serverType == "StandardServer"
		and appPolicy

	local children = React.useMemo(function()
		local children = {}
		children.RowListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		})
		for layoutOrder, friend in ipairs(friends) do
			children["User-" .. tostring(friend.id)] = React.createElement(FriendRow, {
				friend = friend,
				layoutOrder = layoutOrder,
				isFullRowActivatable = (UserInputService.GamepadEnabled or props.isFullRowActivatable) == true,
				menuType = props.menuType,
				sidePadding = props.sidePadding,
				backgroundTransparency = props.backgroundTransparency,
				isFetchingFriends = isFetchingFriends,
				isFetchingFriendsNames = isFetchingFriendsNames,
				renderJoinButton = if FFlagGameInviteLegacyListJoin then props.renderJoinButton else nil,
			})
		end
		return children
	end, if FFlagGameInviteLegacyListJoin then { friends, props.renderJoinButton } else { friends })

	local children2

	if isFriendsListFetchFailed then
		if v then
			children2 = {
				InviteLink = React.createElement(FriendsMenuShareGameInviteLink, { layoutOrder = 0 }),
				FriendsListMsg = React.createElement(FriendsListMsg, { msgType = "errorFriendsList" }),
			}
		else
			children2 = React.createElement(FriendsListMsg, { msgType = "errorFriendsList" })
		end
	elseif isFetchingFriends then
		children2 = children
		if v then
			children2.InviteLink = React.createElement(FriendsMenuShareGameInviteLink, { layoutOrder = 0 })
		end
	elseif hasFriends then
		if #friends > 0 then
			children2 = children
			if v then
				children2.InviteLink = React.createElement(FriendsMenuShareGameInviteLink, { layoutOrder = 0 })
			end
		elseif v then
			children2 = {
				InviteLink = React.createElement(FriendsMenuShareGameInviteLink, { layoutOrder = 0 }),
				FriendsListMsg = React.createElement(FriendsListMsg, { msgType = "noResultFriendsList" }),
			}
		else
			children2 = React.createElement(FriendsListMsg, { msgType = "noResultFriendsList" })
		end
	elseif v then
		children2 = {
			InviteLink = React.createElement(FriendsMenuShareGameInviteLink, { layoutOrder = 0 }),
			EmptyFriendsList = React.createElement(EmptyFriendsList),
		}
	else
		children2 = React.createElement(EmptyFriendsList)
	end

	return React.createElement(
		VerticalScrollView,
		{
			layoutOrder = props.layoutOrder,
			size = props.size,
			useAutomaticCanvasSize = true,
			canvasSizeY = UDim.new(1, 0),
			selectable = false,
			scrollingFrameRef = ref,
			[React.Change.CanvasPosition] = if FFlagUpdateInvitesToUsePaginatedFriends
				then function(scrollingFrame)
					local ratio = scrollingFrame.CanvasPosition.Y
						/ (scrollingFrame.AbsoluteCanvasSize.Y - scrollingFrame.AbsoluteWindowSize.Y)
					if ratio >= 0.8 and state < scrollingFrame.AbsoluteCanvasSize.Y then
						setState(scrollingFrame.AbsoluteCanvasSize.Y)
						friendsList.fetchMoreFriends()
					end
				end
				else nil,
		},
		children2
	)
end

return FriendsMenuFriendsList