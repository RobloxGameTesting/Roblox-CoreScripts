local GameInvite = script:FindFirstAncestor("GameInvite")
local parent = GameInvite.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local FriendsMenu = require(parent.FriendsMenu)
local UserList = require(parent.UserList)
local FFlagGameInviteInExpJoinCta = require(GameInvite.Flags.FFlagGameInviteInExpJoinCta)
local isGameInviteJoinForPioneerEnabled = require(parent.NotificationsCommon).isGameInviteJoinForPioneerEnabled
local FFlagUserListFixedRowHeightConfig = require(parent.SharedFlags).FFlagUserListFixedRowHeightConfig
local FFlagInviteFriendsListAddEmptyState = require(parent.SharedFlags).FFlagInviteFriendsListAddEmptyState

local useGameInviteJoinCard = require(script.Parent.useGameInviteJoinCard)

local VerticalUserList = UserList.VerticalUserList.VerticalUserList
local FriendsMenuShareGameInviteLink = FriendsMenu.FriendsMenuShareGameInviteLink
local EmptyFriendsList = FriendsMenu.EmptyFriendsList
local FriendsListMsg = FriendsMenu.FriendsListMsg

local configs = {
	disableRowActivation = true,
	showTrustedFriendIndicator = false,
	disableVirtualization = true,

	fixedRowHeight = if FFlagUserListFixedRowHeightConfig then true else nil,
}

local function GameInviteJoinCardPortal(props)
	local overlay = Foundation.Hooks.useOverlay()
	local joinCard = props.joinCard
	local cardComponent = joinCard.cardComponent
	if overlay == nil or cardComponent == nil then
		return nil
	end
	return ReactRoblox.createPortal({
		GameInviteJoinCard = React.createElement(cardComponent, {
			userId = joinCard.userId,
			onJoin = joinCard.join,
			onClose = joinCard.close,
		}),
	}, overlay)
end

local function renderEmptyState(emptyState: string) -- 1 equivalent call inferred from this helper
	if emptyState == "NoFriends" then
		return React.createElement(EmptyFriendsList)
	end
	return React.createElement(FriendsListMsg, {
		msgType = emptyState == "LoadFailed" and "errorFriendsList" or "noResultFriendsList",
	})
end

local function GameInviteFriendsListView(props)
	return React.createElement(Foundation.View, {
		tag = "col",
		testId = "GameInviteFriendsListView",
		Size = props.size,
		LayoutOrder = props.layoutOrder,
	}, {
		ShareGameInviteLink = if props.showShareGameInviteLink
			then React.createElement(FriendsMenuShareGameInviteLink, { layoutOrder = 1 })
			else nil,

		Rows = React.createElement(
			Foundation.View,
			{ tag = "col fill size-full-0 padding-x-xxlarge", testId = "GameInviteFriendsListRows", LayoutOrder = 2 },
			{
				List = if FFlagInviteFriendsListAddEmptyState and props.emptyState
					then renderEmptyState(props.emptyState) -- inferred equivalent call
					else React.createElement(VerticalUserList, {
						entities = props.entities,
						isScrollEnabled = true,
						renderRow = props.renderRow,
						onRowSelected = props.onRowSelected,
						onEndReached = props.onEndReached,
						configs = configs,
						ctaConfig = if FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled
							then props.ctaConfig
							else nil,
					}),
			}
		),

		JoinCard = if (FFlagGameInviteInExpJoinCta or isGameInviteJoinForPioneerEnabled) and props.joinCard and props.joinCard.userId
			then React.createElement(GameInviteJoinCardPortal, { joinCard = props.joinCard })
			else nil,
	})
end

return GameInviteFriendsListView