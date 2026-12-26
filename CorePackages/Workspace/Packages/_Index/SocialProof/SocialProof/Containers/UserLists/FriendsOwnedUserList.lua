local SocialProof = script:FindFirstAncestor("SocialProof")
local parent = SocialProof.Parent

local React = require(parent.React)
local useEntityConnectionsPagination = require(SocialProof.Hooks.useEntityConnectionsPagination)
local UserList = require(parent.UserList)
local UserListViewAdaptor = UserList.Components.UserListViewAdaptor
local FFlagUserListUseSheet = require(parent.SharedFlags).FFlagUserListUseSheet
local UserListSheet = require(script.Parent.UserListSheet)
local Enums = require(SocialProof.Common.Enums)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps
local AppPage = require(parent.RobloxAppEnums).AppPage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local navigateBack = require(parent.NavigationRodux).Thunks.NavigateBack
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Constants = require(SocialProof.Common.Constants)

local v = {
	position = UDim2.fromScale(0.6, 0),
	size = UDim2.fromScale(0.4, 1),
	anchorPoint = Vector2.new(0, 0),
}

local v2 = {
	position = UDim2.fromScale(0.5, 0),
	size = UDim2.new(0, 640, 1, 0),
	anchorPoint = Vector2.new(0.5, 0),
}

local function FriendsOwnedUserList(_)
	local dispatch = useDispatch()
	local navigationProps = useNavigationProps(function(_, data)
		return {
			entityId = data.entityId,
			entityType = data.entityType,
			source = data.source,
		}
	end)

	local entityConnectionsPagination = useEntityConnectionsPagination({
		entityId = navigationProps.entityId,
		entityType = navigationProps.entityType,
		connectionType = Enums.ConnectionType.Friend,
		initialCursor = nil,
	})

	local wideModePeekViewLayout = React.useMemo(function()
		if navigationProps.source == "profile" then
			return v2
		end
		return v
	end, { navigationProps.source })

	local onLoadMore = React.useCallback(function()
		if entityConnectionsPagination.hasMore and not entityConnectionsPagination.isLoading then
			entityConnectionsPagination.fetchPage()
		end
	end, {
		entityConnectionsPagination.hasMore,
		entityConnectionsPagination.isLoading,
		entityConnectionsPagination.fetchPage,
	})

	local onUserSelected = React.useCallback(function(detail: string)
		local v = {
			name = AppPage.ProfilePlatform,
			detail = detail,
			extraProps = {
				profileType = Constants.PROFILE_TYPE,
				source = Constants.ITEM_DETAILS_PAGE_SOURCE,
			},
		}

		if FFlagUserListUseSheet then
			if FFlagSignalsNavP3Dispatch then
				navigationCommands.back(true)
				navigationCommands.down(navigationCommands.fromLegacyPage(v), true)
			else
				dispatch(navigateBack(true))
				dispatch(navigateDown(v, true))
			end
		elseif FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch })

	local localization = useLocalization({
		connectionsOwn = {
			"Feature.Friends.Label.FriendsOwn",
			numberOfConnections = entityConnectionsPagination.totalConnections,
		},
		singleConnectionOwns = "Feature.Friends.Label.FriendOwns",
	})

	local title
	if entityConnectionsPagination.totalConnections == 1 then
		title = localization.singleConnectionOwns
	else
		title = localization.connectionsOwn
	end

	if entityConnectionsPagination.totalConnections == 0 then
		return nil
	end

	if FFlagUserListUseSheet then
		return React.createElement(UserListSheet, {
			users = entityConnectionsPagination.userIds,
			title = title,
			onLoadMore = onLoadMore,
			onUserSelected = onUserSelected,
			hasMore = entityConnectionsPagination.hasMore,
		})
	end

	return React.createElement(UserListViewAdaptor, {
		users = entityConnectionsPagination.userIds,
		title = title,
		totalCount = entityConnectionsPagination.totalConnections,
		onLoadMore = onLoadMore,
		onUserSelected = onUserSelected,
		hasMore = entityConnectionsPagination.hasMore,
		wideModePeekViewLayout = wideModePeekViewLayout,
	})
end

return FriendsOwnedUserList