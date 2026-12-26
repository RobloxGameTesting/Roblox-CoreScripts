local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)

local useDesignTokens = require(parent.Style).useDesignTokens
local AXCommon = require(parent.AXCommon)
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local FFlagAXAddSearchTrendingChips = require(parent.AvatarExperienceFlags).FFlagAXAddSearchTrendingChips
local FFlagAXHideSearchTrendingChipsInAutocomplete = require(AvatarExperienceSearch.Flags.FFlagAXHideSearchTrendingChipsInAutocomplete)

local FFlagAXUnifiedAutocompleteExposureLogging = require(parent.AvatarExperienceFlags).FFlagAXUnifiedAutocompleteExposureLogging

local FlexLayout = require(AvatarExperienceSearch.Components.FlexLayout)
local SearchBar = require(AvatarExperienceSearch.Components.SearchBar)
local SearchViewExposureLogger = require(AvatarExperienceSearch.Components.SearchViewExposureLogger)
local SuggestedItemList = require(AvatarExperienceSearch.Components.SuggestedItemList)
local SearchEmptyState = require(AvatarExperienceSearch.Components.SearchEmptyState)

local SearchLandingPageWidgets = require(AvatarExperienceSearch.Features.SearchLandingPageWidgets.SearchLandingPageWidgets)

local TrendingSearchTermsWidgetContainer = require(AvatarExperienceSearch.Features.TrendingSearchTermsWidget.TrendingSearchTermsWidgetContainer)

local AXRecentlyViewedSearchItemsIXPTest = AXCommon.Experiments.AXRecentlyViewedSearchItemsIXPTest

local function mapTokens(p)
	return {
		backgroundColor = p.Color.Surface.Surface_0.Color3,
		backgroundTransparency = p.Color.Surface.Surface_0.Transparency,
		itemListPadding = p.Size.Size_400,
		searchBarPadding = if AXRecentlyViewedSearchItemsIXPTest.isEnabled() then p.Size.Size_400 else p.Size.Size_300,
		emptyStatePadding = p.Size.Size_1000,
		spaceBetweenSearchAndList = p.Size.Size_200,
	}
end

local function SearchLandingPage(props)
	local designTokens = useDesignTokens(mapTokens)

	if AXRecentlyViewedSearchItemsIXPTest.isEnabled() then
		local navigationFocus = useNavigationFocus()

		React.useEffect(function()
			if navigationFocus and props.searchBarRef and props.searchBarRef.current then
				props.searchBarRef.current:CaptureFocus()
			end
		end, { navigationFocus })
	end

	local hasSuggestedSearchTerms = #props.suggestedSearchTerms > 0

	local v = FFlagAXAddSearchTrendingChips
	if FFlagAXHideSearchTrendingChipsInAutocomplete then
		v = v and not props.hasQuery
	end

	return React.createElement(FlexLayout, {
		BorderSizePixel = 0,
		BackgroundColor3 = designTokens.backgroundColor,
		BackgroundTransparency = designTokens.backgroundTransparency,
		Size = UDim2.fromScale(1, 1),
		AutomaticSize = Enum.AutomaticSize.XY,
		margin = 0,
		padding = props.padding,
		flexDirection = Enum.FillDirection.Vertical,
		reverse = true,

		rigidSlot = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = 0,
		}, {
			SearchBarFramePadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, designTokens.searchBarPadding),
				PaddingBottom = UDim.new(0, designTokens.searchBarPadding),
				PaddingLeft = UDim.new(0, designTokens.searchBarPadding),
				PaddingRight = UDim.new(0, designTokens.searchBarPadding),
			}),
			Layout = if FFlagAXAddSearchTrendingChips
				then React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, designTokens.spaceBetweenSearchAndList),
				})
				else nil,

			SearchBar = React.createElement(SearchBar, {
				showCancelButton = true,
				autofocus = true,
				onCancel = props.onCancelSearch,
				onClear = props.onClearSearch,
				onChange = props.onChangeSearchQuery,
				onSubmit = props.onSubmitSearch,
				ref = props.searchBarRef,
				nextSelectionDown = props.firstSuggestedItemRef,
			}),
			SearchViewExposureLogger =
				if FFlagAXUnifiedAutocompleteExposureLogging then React.createElement(SearchViewExposureLogger) else nil,

			TrendingSearchTermsWidget = if v
				then React.createElement(TrendingSearchTermsWidgetContainer, {
					onSubmitSearch = props.onSubmitSearch,
					LayoutOrder = 1,
				})
				else nil,
		}),

		flexSlot = if not AXRecentlyViewedSearchItemsIXPTest.isEnabled() and hasSuggestedSearchTerms
			then React.createElement("Frame", {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				Size = UDim2.fromScale(1, 1),
				LayoutOrder = 1,
			}, {
				Padding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, designTokens.itemListPadding),
					PaddingRight = UDim.new(0, designTokens.itemListPadding),
				}),
				SuggestedItemList = React.createElement(SuggestedItemList, {
					items = props.suggestedSearchTerms,
					firstSuggestedItemRef = props.firstSuggestedItemRef,
					nextSelectionUp = props.searchBarRef,
				}),
			})
			elseif props.shouldShowEmptyState then React.createElement("Frame", {
				BorderSizePixel = 0,
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				Size = UDim2.fromScale(1, 0),
			}, {
				EmptyStatePadding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, designTokens.emptyStatePadding),
					PaddingLeft = UDim.new(0, designTokens.emptyStatePadding),
					PaddingRight = UDim.new(0, designTokens.emptyStatePadding),
				}),
				SearchEmptyState = React.createElement(SearchEmptyState),
			})
			elseif AXRecentlyViewedSearchItemsIXPTest.isEnabled() then React.createElement(SearchLandingPageWidgets, {
				hasQuery = props.hasQuery,
				suggestedSearchTerms = props.suggestedSearchTerms,
				recentlyViewedItems = props.recentlyViewedItems,
				searchBarRef = props.searchBarRef,
				firstSuggestedItemRef = props.firstSuggestedItemRef,
			})
			else nil,
	})
end

return SearchLandingPage