local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local AXCommon = require(parent.AXCommon)
local UIBlox = require(parent.UIBlox)
local useTokens = require(parent.Foundation).Hooks.useTokens
local IxpUtils = require(parent.IxpUtils)

local GridMetrics = UIBlox.App.Grid.GridMetrics

local SuggestedItemList = require(AvatarExperienceSearch.Components.SuggestedItemList)
local RecentSearchTermsWidget = require(AvatarExperienceSearch.Features.RecentSearchTermsWidget.RecentSearchTermsWidget)

local RecentlyViewedSearchItemsWidget = require(AvatarExperienceSearch.Features.RecentlyViewedSearchItemsWidget.RecentlyViewedSearchItemsWidget)

local useRecentlyViewedSearchItemsWidgetProps = require(AvatarExperienceSearch.Features.RecentlyViewedSearchItemsWidget.useRecentlyViewedSearchItemsWidgetProps)

local AXRecentlyViewedSearchItemsIXPTest = AXCommon.Experiments.AXRecentlyViewedSearchItemsIXPTest

local function SearchLandingPageWidgets(props)
	local tokens = useTokens()
	local state, setState = React.useState(0)

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local smallMetrics = React.useMemo(function()
		return GridMetrics.getSmallMetrics(math.max(state - tokens.Size.Size_400 * 2, 0), tokens.Size.Size_250)
	end, { state })

	local function fn(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end

	local layoutOrder = 1
	local layoutOrder2 = 2

	local testVariable = IxpUtils.readTestVariable(AXRecentlyViewedSearchItemsIXPTest.EnabledForUser)
	if testVariable and IxpUtils.readTestVariable(AXRecentlyViewedSearchItemsIXPTest.EnabledTopVariant) then
		layoutOrder = 2
		layoutOrder2 = 1
	end

	return React.createElement("ScrollingFrame", {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutomaticCanvasSize = Enum.AutomaticSize.XY,
		CanvasSize = UDim2.fromScale(1, 1),
		Size = UDim2.fromScale(1, 1),
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		[React.Change.AbsoluteSize] = fn,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Size.Size_600),
		}),
		UIPadding = React.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, tokens.Size.Size_1200),
		}),
		RecentSearchTermsWidget = if #props.suggestedSearchTerms > 0
			then React.createElement(RecentSearchTermsWidget, {
				hasQuery = props.hasQuery,
				items = props.suggestedSearchTerms,
				firstSuggestedItemRef = if layoutOrder == 1 then props.firstSuggestedItemRef else ref,

				searchBarRef = props.searchBarRef,
				LayoutOrder = layoutOrder,
			})
			else nil,

		RecentlyViewedSearchItemsWidget = if testVariable and not props.hasQuery and props.recentlyViewedItems and #props.recentlyViewedItems > 0
			then React.createElement(RecentlyViewedSearchItemsWidget, {
				items = props.recentlyViewedItems,
				firstSuggestedItemRef = if layoutOrder2 == 1 then props.firstSuggestedItemRef else ref2,

				nextSelectionDown = if layoutOrder2 == 1 then ref else props.searchBarRef,
				nextSelectionUp = if layoutOrder2 == 1 then props.searchBarRef else ref,

				itemWidth = smallMetrics.itemWidth,
				itemsPerRow = smallMetrics.itemsPerRow,
				LayoutOrder = layoutOrder2,
			})
			else nil,
	})
end

return SearchLandingPageWidgets