local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local widgetHeader = require(parent.AvatarExperienceUIKit).WidgetComponents.WidgetHeader

local FlexLayout = require(AvatarExperienceSearch.Components.FlexLayout)
local SearchBar = require(AvatarExperienceSearch.Components.SearchBar)
local SearchEmptyState = require(AvatarExperienceSearch.Components.SearchEmptyState)
local SuggestedItemList = require(AvatarExperienceSearch.Components.SuggestedItemList)

local function mapTokens(p)
	return {
		backgroundColor = p.Color.Surface.Surface_0.Color3,
		backgroundTransparency = p.Color.Surface.Surface_0.Transparency,
		recentTermsPadding = p.Size.Size_400,
		recentTermsHeaderMargin = p.Size.Size_300,
		emptyStatePadding = p.Size.Size_1000,
	}
end

local function InventorySearchLandingPageView(props)
	local designTokens = useDesignTokens(mapTokens)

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

		rigidSlot = React.createElement(
			View,
			{ tag = "size-full-0 auto-xy padding-medium", LayoutOrder = 0 },
			{
				SearchBar = React.createElement(SearchBar, {
					text = props.initialQuery,
					placeholder = props.placeholder,
					showCancelButton = true,
					useTopBarInputBackground = true,
					autofocus = true,
					onCancel = props.onCancel,
					onClear = props.onClearQuery,
					onChange = props.onChangeQuery,
					onSubmit = props.onSubmitQuery,
					ref = props.searchBarRef,
					nextSelectionDown = props.firstRecentTermRef,
				}),
			}
		),

		flexSlot = if #props.recentTerms > 0
			then React.createElement(FlexLayout, {
				Size = UDim2.fromScale(1, 1),
				AutomaticSize = Enum.AutomaticSize.None,
				margin = if props.hasQuery then 0 else designTokens.recentTermsHeaderMargin,
				padding = {
					left = designTokens.recentTermsPadding,
					right = designTokens.recentTermsPadding,
				},
				flexDirection = Enum.FillDirection.Vertical,
				reverse = true,

				rigidSlot = React.createElement(
					View,
					{ tag = "size-full-0 auto-y" },
					{
						RecentSearchesHeader = if props.hasQuery
							then nil
							else React.createElement(widgetHeader, {
								titleText = props.recentSearchesTitle,
							}),
					}
				),
				flexSlot = React.createElement(SuggestedItemList, {
					items = props.recentTerms,
					firstSuggestedItemRef = props.firstRecentTermRef,
					nextSelectionUp = props.searchBarRef,
				}),
			})
			elseif props.shouldShowEmptyState then React.createElement(View, {
				tag = "size-full-0 auto-xy",
				padding = {
					top = UDim.new(0, designTokens.emptyStatePadding),
					left = UDim.new(0, designTokens.emptyStatePadding),
					right = UDim.new(0, designTokens.emptyStatePadding),
				},
			}, {
				SearchEmptyState = React.createElement(SearchEmptyState),
			})
			else nil,
	})
end

return InventorySearchLandingPageView