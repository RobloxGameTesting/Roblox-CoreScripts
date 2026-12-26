local HttpService = game:GetService("HttpService")

local UserSearch = script:FindFirstAncestor("UserSearch")
local parent = UserSearch.Parent

local React = require(parent.React)

local RobloxAppEnums = require(parent.RobloxAppEnums)
local AppPage = RobloxAppEnums.AppPage

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local FullscreenPageWithSafeArea = require(parent.AppBlox).FullscreenPageWithSafeArea

local useNavigation = require(parent.Navigation).useNavigation
local useLocalization = require(parent.Localization).Hooks.useLocalization
local socialPersonalizationSurfaceKeys = require(parent.SocialCommon).Enums.SocialPersonalizationSurfaceKeys

local UserSearchHeaderBar = require(UserSearch.Components.UserSearchHeaderBar)

local Analytics = require(UserSearch.Analytics)

local FFlagUserSearchResultsHeaderEnabled = require(parent.SharedFlags).FFlagUserSearchResultsHeaderEnabled
local EventNames = Analytics.EventNames
local useUserSearchAnalytics = Analytics.useUserSearchAnalytics

local friends_AddFriends_Search = socialPersonalizationSurfaceKeys.Friends_AddFriends_Search

local function UserSearchScreen(props)
	local renderUserSearchResults = props.renderUserSearchResults

	local navigation = useNavigation()

	local style = useStyle()
	local tokens = style.Tokens

	local param = navigation.getParam("searchKeyword")
	local param2 = navigation.getParam("shouldShowUserSearchLandingPage")
	local param3 = navigation.getParam("entryPoint")

	local localization
	if FFlagUserSearchResultsHeaderEnabled then
		localization = useLocalization({
			resultsHeaderTitle = "Feature.PlayerSearchResults.Heading.SearchResults",
		})
	end

	local resultsHeaderTitle = if FFlagUserSearchResultsHeaderEnabled then localization.resultsHeaderTitle else nil

	local param4 = if FFlagUserSearchResultsHeaderEnabled
		then navigation.getParam("personalizationSettingsSurfaceKey") or friends_AddFriends_Search
		else nil

	local ref = React.useRef(HttpService:GenerateGUID(false))
	local userSearchAnalytics = useUserSearchAnalytics({
		currentPage = param3,
		userSearchSessionId = ref.current,
	})

	React.useEffect(function()
		if param2 then
			userSearchAnalytics.fireAnalyticsEvent(EventNames.UserSearchBarOpen)
		end
	end, {})

	local onSubmitSearch = React.useCallback(function(p)
		navigation.replace(AppPage.UserSearch, {
			searchKeyword = p,
			entryPoint = param3,
			personalizationSettingsSurfaceKey = if FFlagUserSearchResultsHeaderEnabled then param4 else nil,
		})

		userSearchAnalytics.fireAnalyticsEvent(EventNames.UserSearchBarSubmit, { kwd = p })
	end, { param3, if FFlagUserSearchResultsHeaderEnabled then param4 else nil })

	local onBackClick = React.useCallback(function()
		navigation.pop()

		userSearchAnalytics.fireAnalyticsEvent(EventNames.UserSearchBarCancel)
	end, {})

	local userSearchPage = React.useMemo(
		function()
			return renderUserSearchResults({
				searchKeyword = param,
				shouldShowUserSearchLandingPage = param2,
				searchUuid = ref.current,
				resultsHeaderTitle = if FFlagUserSearchResultsHeaderEnabled then resultsHeaderTitle else nil,
				personalizationSettingsSurfaceKey = if FFlagUserSearchResultsHeaderEnabled then param4 else nil,
			})
		end,
		{
			param,
			param2,
			ref,
			if FFlagUserSearchResultsHeaderEnabled then resultsHeaderTitle else nil,
			if FFlagUserSearchResultsHeaderEnabled then param4 else nil,
		}
	)

	return React.createElement(FullscreenPageWithSafeArea, {
		includeStatusBar = true,
		BackgroundColor3 = style.Theme.BackgroundDefault.Color,
		BackgroundTransparency = style.Theme.BackgroundDefault.Transparency,
		buttonRef = props.containerRef,
	}, {
		UserSearchHeaderBar = React.createElement(UserSearchHeaderBar, {
			searchKeyword = param,
			focusOnSearchInput = param2,
			onSubmitSearch = onSubmitSearch,
			onBackClick = onBackClick,
			headerHeight = tokens.Size.Size_1200,
		}),
		PageContent = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 0, 0, tokens.Size.Size_1200),
			Size = UDim2.new(1, 0, 1, -tokens.Size.Size_1200),
		}, { UserSearchPage = userSearchPage }),
	})
end

return UserSearchScreen