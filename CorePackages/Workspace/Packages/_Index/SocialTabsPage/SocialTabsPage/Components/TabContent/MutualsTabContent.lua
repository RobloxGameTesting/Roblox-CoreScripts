local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Loading = Foundation.Loading

local UserList = require(parent.UserList)
local UserListLayoutAdaptor = UserList.UserListLayoutAdaptor
local LayoutMode = UserList.Enums.LayoutMode
local EntityType = UserList.Enums.EntityType

local RowDataProvider = require(SocialTabsPage.Components.RowDataProvider)
local useSocialTabsContext = require(SocialTabsPage.Contexts.useSocialTabsContext)
local useMutualsList = require(SocialTabsPage.Hooks.useMutualsList)
local useSortedEntitiesByPresence = require(SocialTabsPage.Hooks.useSortedEntitiesByPresence)
local useUserListCTAs = require(SocialTabsPage.Hooks.useUserListCTAs)
local useCTAActionHandlers = require(SocialTabsPage.Hooks.useCTAActionHandlers)
local SocialTabsCtaConfig = require(SocialTabsPage.Common.SocialTabsCtaConfig)
local FFlagUserListCtaIntegrationEnabled = require(parent.SharedFlags).FFlagUserListCtaIntegrationEnabled

local function MutualsTabContent()
	local socialTabsContext = useSocialTabsContext()
	local profileId = socialTabsContext.profileId

	local mutualsList = useMutualsList(profileId)

	local result = React.useMemo(function()
		return Dash.map(mutualsList.mutualFriends, function(mutualFriend)
			return { id = mutualFriend.id, type = EntityType.User }
		end)
	end, { mutualsList.mutualFriends })

	local result2 = React.useMemo(function()
		return Dash.map(result, function(p)
			return p.id
		end)
	end, { result })

	local entities = useSortedEntitiesByPresence(result)

	local renderRow
	if not FFlagUserListCtaIntegrationEnabled then
		local userListCTAs = useUserListCTAs(result2)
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

	if mutualsList.isLoading and #result == 0 then
		return React.createElement(
			View,
			{ tag = "col align-x-center align-y-center size-full" },
			{ LoadingIndicator = React.createElement(Loading) }
		)
	end

	return React.createElement(
		View,
		{ tag = "col size-full padding-x-xlarge" },
		{
			MutualsList = React.createElement(UserListLayoutAdaptor, {
				entities = entities,
				layoutMode = LayoutMode.Vertical,
				isScrollEnabled = true,
				hasMore = mutualsList.hasMore,
				onLoadMore = if mutualsList.hasMore then mutualsList.loadMore else nil,
				renderRow = renderRow,
				ctaConfig = if FFlagUserListCtaIntegrationEnabled then SocialTabsCtaConfig.Mutuals else nil,
				rowSelectionConfig = SocialTabsCtaConfig.RowSelection,
			}),
		}
	)
end

return MutualsTabContent