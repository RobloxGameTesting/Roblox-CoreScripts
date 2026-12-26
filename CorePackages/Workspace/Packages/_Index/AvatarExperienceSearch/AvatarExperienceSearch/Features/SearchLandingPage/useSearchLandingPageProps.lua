local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent
local React = require(parent.React)

local Dash = require(parent.Dash)
local DeviceOrientationMode = require(parent.RobloxAppEnums).DeviceOrientationMode
local IxpUtils = require(parent.IxpUtils)
local AXCommon = require(parent.AXCommon)

local debounce = require(AvatarExperienceSearch.Utils.debounce)
local normalizeKeyword = require(AvatarExperienceSearch.Utils.normalizeKeyword)
local RecentSearchTermsAppStorage = require(AvatarExperienceSearch.Utils.RecentSearchTermsAppStorage)

local Counter = require(AvatarExperienceSearch.Enums.Counter)
local Stat = require(AvatarExperienceSearch.Enums.Stat)
local SuggestedItemTypeEnum = require(AvatarExperienceSearch.Enums.SuggestedItemTypeEnum)
local SuggestedItemList = require(AvatarExperienceSearch.Components.SuggestedItemList)
local SuggestedItem = require(AvatarExperienceSearch.Components.SuggestedItem)
local SearchLandingPage = require(script.Parent.SearchLandingPage)
local Types = require(AvatarExperienceSearch.Store.Types)

local useRecentlyViewedSearchItemsWidgetProps = require(AvatarExperienceSearch.Features.RecentlyViewedSearchItemsWidget.useRecentlyViewedSearchItemsWidgetProps)

local useDesignTokens = require(parent.Style).useDesignTokens

local GetFIntAXMaxAutocompleteSearchTextLen = require(AvatarExperienceSearch.Flags.GetFIntAXMaxAutocompleteSearchTextLen)
local FFlagAXHideSearchTrendingChipsInAutocomplete = require(AvatarExperienceSearch.Flags.FFlagAXHideSearchTrendingChipsInAutocomplete)
local AXRecentlyViewedSearchItemsIXPTest = AXCommon.Experiments.AXRecentlyViewedSearchItemsIXPTest

local FFlagAXSearchAndCancelLogging = require(parent.AvatarExperienceFlags).FFlagAXSearchAndCancelLogging
local FFlagAXUnifiedAutocompleteEndpoint = require(parent.AvatarExperienceFlags).FFlagAXUnifiedAutocompleteEndpoint
local getAutocompleteQueryKey = require(AvatarExperienceSearch.Utils.getAutocompleteQueryKey)
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendUnifiedEventLog = AvatarExperienceAnalytics.sendUnifiedEventLog
local UnifiedEventLogEnums = AvatarExperienceAnalytics.UnifiedEventLogEnums
local UnifiedLoggingElementNameEnums = AvatarExperienceAnalytics.Enums.UnifiedLoggingElementNameEnums
local unifiedLoggingSurface = require(parent.AvatarExperienceNavigation).Enums.UnifiedLoggingSurface

local function getRecentSearchTerms(state: string)
	local terms = RecentSearchTermsAppStorage.findTermsForQuery(state)
	local recentSearchTerms = {}
	for _, text in terms do
		table.insert(recentSearchTerms, {
			text = text,
			type = SuggestedItemTypeEnum.Recent,
		})
	end

	return recentSearchTerms
end

local function getAutocompleteTermsForQueryFromState(state: string, autocompleteState)
	local key
	if FFlagAXUnifiedAutocompleteEndpoint then
		key = getAutocompleteQueryKey(state) or ""
	else
		key = normalizeKeyword(state)
	end
	local entry = autocompleteState[key]
	local searchQueries = {}
	if entry and entry.entries then
		for _, entry2 in entry.entries do
			table.insert(searchQueries, entry2.searchQuery)
		end
	end
	return searchQueries
end

local function getAutocompleteTerms(state: string, autocompleteState)
	local terms = RecentSearchTermsAppStorage.findTermsForQuery(state)
	local set = {}
	for _, term in terms do
		set[term:lower()] = true
	end
	local autocompleteTerms = getAutocompleteTermsForQueryFromState(state, autocompleteState)
	local autocompleteTerms2 = {}

	for _, text in autocompleteTerms do
		if not set[text:lower()] then
			table.insert(autocompleteTerms2, {
				text = text,
				type = SuggestedItemTypeEnum.Autocomplete,
			})
		end
	end

	return autocompleteTerms2
end

local fn = debounce(function(p: string, callback)
	if callback then
		callback(p)
	end
end, 0.1)

local function useSearchLandingPageProps(data)
	local designTokens = useDesignTokens()

	local state, setState = React.useState(RecentSearchTermsAppStorage.getTerms())
	local state2, setState2 = React.useState("")

	local ref = React.useRef(os.clock())

	local testVariable
	if AXRecentlyViewedSearchItemsIXPTest.isEnabled() then
		testVariable = IxpUtils.readTestVariable(AXRecentlyViewedSearchItemsIXPTest.EnabledForUser)
	end

	local callback = React.useCallback(function(text: string): boolean
		local text2 = if FFlagAXUnifiedAutocompleteEndpoint then text else text:lower()
		local v = data.autocompleteState and data.autocompleteState[text2]
		if v and v.expirationTime then
			return tick() < v.expirationTime
		end
		return false
	end, { data.autocompleteState })

	local callback2 = React.useCallback(
		function(searchKeyword: string)
			local searchUuid = data.createSearchUuid()
			local v = {
				searchKeyword = searchKeyword,
				isKeywordSuggestionEnabled = true,
			}
			data.setSearchType(searchUuid)
			data.setSearchParameters(searchUuid, v)
			if data.deviceOrientation == DeviceOrientationMode.Portrait then
				data.setFullView()
			end

			data.navigateToSearch(searchUuid, v)
		end,
		{
			data.createSearchUuid,
			data.setSearchType,
			data.setSearchParameters,
			data.setFullView,
			data.deviceOrientation,
			data.navigateToSearch,
		}
	)

	local callback3 = React.useCallback(
		function(p: string, p2: number?)
			if data.sendCounter then
				data.sendCounter(Counter.SearchRecentTermRemoved)
				if p2 then
					local text = Counter.SearchRecentTermRemovedPosPrefix .. p2
					data.sendCounter(text)
				end
			end

			setState(RecentSearchTermsAppStorage.removeTerm(p))
		end,
		{
			data.searchBarRef,
			data.sendCounter,
		}
	)

	local onChangeSearchQuery = React.useCallback(
		function(p: string)
			setState2(p)

			if data.searchTelemetry then
				data.searchTelemetry.updateQuery(p)
			end

			local v
			if FFlagAXUnifiedAutocompleteEndpoint then
				v = getAutocompleteQueryKey(p)
			else
				v = normalizeKeyword(p, true)
			end

			if not v or v == "" or #v > GetFIntAXMaxAutocompleteSearchTextLen() or callback(v) then
				return
			end
			fn(v, data.fetchAutocompleteSuggestions)
		end,
		{
			data.autocompleteState,
			data.fetchAutocompleteSuggestions,
			callback,
			data.searchTelemetry,
		}
	)

	local onSubmitSearch = React.useCallback(function(value: string)
		if not value or Dash.trim(value) == "" then
			if data.sendCounter then
				data.sendCounter(Counter.SearchSubmitNoQuery)
			end
			return
		end

		if data.sendCounter then
			data.sendCounter(Counter.SearchSubmit)
			local v = (os.clock() - ref.current) * 1000
			if data.sendStats then
				data.sendStats(Stat.SearchTimeToSearchMs, v)
			end
		end

		RecentSearchTermsAppStorage.addTerm(value)
		callback2(value)
	end, { callback2, data.sendCounter })

	local onCancelSearch = React.useCallback(function()
		if FFlagAXSearchAndCancelLogging then
			sendUnifiedEventLog({
				action = UnifiedEventLogEnums.MarketplaceUnifiedAction.UI_ELEMENT_CLICK,
				elementName = UnifiedLoggingElementNameEnums.SEARCH_LANDING_CANCEL_BUTTON,
				surface = unifiedLoggingSurface.SEARCH_LANDING_PAGE,
			})
		end

		if data.sendCounter then
			data.sendCounter(Counter.SearchCancel)
		end

		if data.navigation then
			data.navigation.goBack()
		end
	end, { data.navigation, data.sendCounter })

	local onClearSearch = React.useCallback(
		function(p: string)
			setState2("")
			if data.searchTelemetry then
				data.searchTelemetry.sendClearEvent(p)
			end
			if data.sendCounter then
				data.sendCounter(Counter.SearchClear)
			end
		end,
		{
			data.sendCounter,
			data.searchTelemetry,
		}
	)

	local callback4 = React.useCallback(
		function(p: string, p2, p3: number)
			if data.sendCounter then
				local termSelected
				if p2 == SuggestedItemTypeEnum.Recent then
					termSelected = Counter.SearchRecentTermSelected
				else
					termSelected = Counter.SearchAutocompleteTermSelected
				end
				data.sendCounter(termSelected)

				if p2 == SuggestedItemTypeEnum.Recent and state2 == "" or state2 == nil then
					data.sendCounter(Counter.SearchRecentTermSelectedNoQuery)
				end

				local text = Counter.SearchSuggestedTermSelectedPosPrefix .. p3
				data.sendCounter(text)
			end

			if data.searchTelemetry and p2 == SuggestedItemTypeEnum.Autocomplete then
				data.searchTelemetry.sendAutocompleteTermClickedEvent(state2, p)
			end

			onSubmitSearch(p)
		end,
		{
			onSubmitSearch,
			data.sendCounter,
			state2,
			data.searchTelemetry,
		}
	)

	local suggestedSearchTerms = React.useMemo(function()
		local recentSearchTerms = getRecentSearchTerms(state2)
		local autocompleteTerms
		if data.autocompleteState then
			autocompleteTerms = getAutocompleteTerms(state2, data.autocompleteState)
		else
			autocompleteTerms = {}
		end

		local terms = {}

		for _, recentSearchTerm in recentSearchTerms do
			table.insert(terms, recentSearchTerm)
		end

		for _, autocompleteTerm in autocompleteTerms do
			table.insert(terms, autocompleteTerm)
		end

		for k, term in terms do
			function term.onActivate()
				callback4(term.text, term.type, k)
			end

			if term.type == SuggestedItemTypeEnum.Recent then
				function term.onRemove()
					callback3(term.text, k)
				end
			end
		end

		if AXRecentlyViewedSearchItemsIXPTest.isEnabled() and testVariable and state2 == "" then
			return Dash.slice(terms, 1, 5)
		end

		return terms
	end, { state2, state, data.autocompleteState, callback4, callback3 })

	local shouldShowEmptyState = #suggestedSearchTerms == 0 and state2 == ""

	local recentlyViewedSearchItemsWidgetProps
	if AXRecentlyViewedSearchItemsIXPTest.isEnabled() then
		IxpUtils.logExperimentExposure(AXRecentlyViewedSearchItemsIXPTest)
		if testVariable then
			recentlyViewedSearchItemsWidgetProps = useRecentlyViewedSearchItemsWidgetProps({
				fetchSearchRecentlyViewed = data.fetchSearchRecentlyViewed,
				toggleTryOn = data.toggleTryOn,
				catalogAnalytics = data.catalogAnalytics,
			})
			shouldShowEmptyState = shouldShowEmptyState and #recentlyViewedSearchItemsWidgetProps.items == 0
		end
	end

	local hasQuery = if AXRecentlyViewedSearchItemsIXPTest.isEnabled() then state2 ~= "" else nil
	if FFlagAXHideSearchTrendingChipsInAutocomplete then
		hasQuery = state2 ~= ""
	end

	return {
		padding = {
			top = data.statusBarHeight or 0,
			left = if AXRecentlyViewedSearchItemsIXPTest.isEnabled() then nil else designTokens.Size.Size_300,
			right = if AXRecentlyViewedSearchItemsIXPTest.isEnabled() then nil else designTokens.Size.Size_300,
		},
		onCancelSearch = onCancelSearch,
		onChangeSearchQuery = onChangeSearchQuery,
		onSubmitSearch = onSubmitSearch,
		onClearSearch = onClearSearch,
		shouldShowEmptyState = shouldShowEmptyState,
		hasQuery = hasQuery,
		searchBarRef = data.searchBarRef,
		firstSuggestedItemRef = data.firstSuggestedItemRef,
		suggestedSearchTerms = suggestedSearchTerms,
		recentlyViewedItems = if AXRecentlyViewedSearchItemsIXPTest.isEnabled() and recentlyViewedSearchItemsWidgetProps
			then recentlyViewedSearchItemsWidgetProps.items
			else nil,
	}
end

return useSearchLandingPageProps