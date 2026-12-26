local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local UserSearch = require(parent.UserSearch)
local UserSearchTile = UserSearch.UserSearchTile
local Analytics = UserSearch.Analytics.Analytics
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local SharedFlags = require(parent.SharedFlags)
local AppPage = require(parent.RobloxAppEnums).AppPage
local UnifiedLogging = require(parent.UnifiedLogging)

local findAnalyticsFieldInAncestors = SduiCoreSystem.findAnalyticsFieldInAncestors
local calculateRowPositionFields = UnifiedLogging.calculateRowPositionFields

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch
local FFlagLuaAppSearchPeopleUnifiedSchemaFields = SharedFlags.FFlagLuaAppSearchPeopleUnifiedSchemaFields

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local function SduiUserSearchTile(props)
	local dispatch = useDispatch()
	local userId = props.userId

	local analyticsFieldInAncestors = findAnalyticsFieldInAncestors("searchQuery", props.analyticsContext) or ""
	local analyticsFieldInAncestors2 = findAnalyticsFieldInAncestors("userSearchSessionId", props.analyticsContext)
	local analyticsFieldInAncestors3 = findAnalyticsFieldInAncestors("collectionId", props.analyticsContext)
	local analyticsFieldInAncestors4 = findAnalyticsFieldInAncestors("collectionPosition", props.analyticsContext)
	local appPage = if props.sduiContext then props.sduiContext.appPage else nil

	local fireAnalyticsEvent = React.useMemo(function()
		return Analytics({
			infoForAllEvents = {
				userSearchSessionId = analyticsFieldInAncestors2,
				sortPosition = analyticsFieldInAncestors4,
				sortId = analyticsFieldInAncestors3,
				pageContext = appPage,
			},
		}).fireAnalyticsEvent
	end, { analyticsFieldInAncestors2, analyticsFieldInAncestors4, analyticsFieldInAncestors3, appPage })

	local collectionData
	if props.analyticsContext and props.analyticsContext.getCollectionData then
		collectionData = props.analyticsContext.getCollectionData()
	end

	local rowPositionFields = calculateRowPositionFields(
		props.index,
		if collectionData then collectionData.itemsPerRow else nil,
		if collectionData then collectionData.startRowNumber else nil
	)

	local navigateToUserInfo = React.useCallback(function(data)
		local v = {
			name = AppPage.ProfilePlatform,
			detail = data.userId,
			extraProps = {
				profileType = "User",
				profilePeekViewProps = {
					resetPeekView = false,
					source = "PlayerSearch",
					contextualInfoType = data.contextualInfoType,
					contextualInfoDisplay = data.contextualInfoDisplay,
					analyticsProps =
						if analyticsFieldInAncestors2 then { userSearchSessionId = analyticsFieldInAncestors2 } else nil,
				},
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch, analyticsFieldInAncestors2 })

	if userId == nil or userId == "" then
		return nil
	end

	return React.createElement(UserSearchTile, {
		user = {
			id = userId,
			name = props.name or "",
			displayName = props.displayName or "",
			previousUsernames =
				if SharedFlags.FFlagUserSearchUsePreviousUsernameMatch then nil else props.previousUsernames or {},
			isPreviousUsernameMatch =
				if SharedFlags.FFlagUserSearchUsePreviousUsernameMatch then props.isPreviousUsernameMatch else nil,
		},

		index = props.index or 0,
		size = UDim2.fromScale(1, 1),
		searchParameters = { searchKeyword = analyticsFieldInAncestors },
		luaAppNavigation = { navigateToUserInfo = navigateToUserInfo },
		fireAnalyticsEvent = fireAnalyticsEvent,
		subpage = "UserSearchFeedItem",
		shouldUseCompactTiles = true,
		rowInSort = rowPositionFields.rowInSort,
		positionInRow = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then rowPositionFields.positionInRow else nil,
		feedRowNumber = if FFlagLuaAppSearchPeopleUnifiedSchemaFields then rowPositionFields.rowOnPage else nil,
	})
end

return React.memo(SduiUserSearchTile)