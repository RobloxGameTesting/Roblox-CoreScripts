local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Loading = Foundation.Loading
local useLocalization = require(parent.Localization).Hooks.useLocalization

local UserList = require(parent.UserList)
local UserListLayoutAdaptor = UserList.UserListLayoutAdaptor
local LayoutMode = UserList.Enums.LayoutMode
local EntityType = UserList.Enums.EntityType

local SocialTabsEmptyState = require(SocialTabsPage.Components.SocialTabsEmptyState)
local RowDataProvider = require(SocialTabsPage.Components.RowDataProvider)
local useSocialTabsContext = require(SocialTabsPage.Contexts.useSocialTabsContext)
local useFriendsList = require(SocialTabsPage.Hooks.useFriendsList)
local useUserListCTAs = require(SocialTabsPage.Hooks.useUserListCTAs)
local useCTAActionHandlers = require(SocialTabsPage.Hooks.useCTAActionHandlers)
local SocialTabsCtaConfig = require(SocialTabsPage.Common.SocialTabsCtaConfig)
local TextKeys = require(SocialTabsPage.Common.TextKeys)
local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled

local function FriendsTabContent()
	local socialTabsContext = useSocialTabsContext()
	local profileId = socialTabsContext.profileId
	local title = socialTabsContext.title

	local friendsList = useFriendsList({ targetUserId = profileId })
	local friends = friendsList.friends
	local loading = friendsList.loading
	local hasMore = friendsList.hasMore
	local fetchMore = friendsList.fetchMore

	local localization = useLocalization({
		emptyText = {
			TextKeys.NoFriendsYet,
			name = title or "",
		},
	})

	local entities = React.useMemo(function()
		return Dash.map(friends, function(friend)
			return { id = tostring(friend.id), type = EntityType.User }
		end)
	end, { friends })

	local result = React.useMemo(function()
		return Dash.map(entities, function(entity)
			return entity.id
		end)
	end, { entities })

	local renderRow
	if not FFlagUserListCtaIntegrationEnabled then
		local userListCTAs = useUserListCTAs(result)
		local actionHandlers = useCTAActionHandlers()

		renderRow = React.useCallback(function(createRow, entity, _: number)
			return React.createElement(RowDataProvider, {
				createRow = createRow,
				entity = entity,
				ctaResult = userListCTAs[entity.id],
				actionHandlers = actionHandlers,
			})
		end, { userListCTAs, actionHandlers })
	end

	if loading and #entities == 0 then
		return React.createElement(
			View,
			{ tag = "col align-x-center align-y-center size-full" },
			{ LoadingIndicator = React.createElement(Loading) }
		)
	end

	if not loading and #entities == 0 then
		return (React.createElement(SocialTabsEmptyState, { text = localization.emptyText }))
	end

	return React.createElement(
		View,
		{ tag = "col size-full padding-x-xlarge" },
		{
			FriendsList = React.createElement(UserListLayoutAdaptor, {
				entities = entities,
				layoutMode = LayoutMode.Vertical,
				isScrollEnabled = true,
				hasMore = hasMore,
				onLoadMore = if hasMore then fetchMore else nil,
				renderRow = renderRow,
				ctaConfig = if FFlagUserListCtaIntegrationEnabled then SocialTabsCtaConfig.Friends else nil,
				rowSelectionConfig = SocialTabsCtaConfig.RowSelection,
			}),
		}
	)
end

return FriendsTabContent