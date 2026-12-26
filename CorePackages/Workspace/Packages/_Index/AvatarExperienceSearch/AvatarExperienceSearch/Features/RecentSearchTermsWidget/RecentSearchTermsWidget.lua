local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local useTokens = require(parent.Foundation).Hooks.useTokens
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local WidgetHeader = AvatarExperienceUIKit.WidgetComponents.WidgetHeader
local WidgetLayout = AvatarExperienceUIKit.WidgetComponents.WidgetLayout

local SuggestedItemList = require(AvatarExperienceSearch.Components.SuggestedItemList)

local v = { widgetTitle = "Feature.Avatar.Label.SearchLandingPage.Title.RecentSearches" }

local function RecentSearchTermsWidget(props)
	local tokens = useTokens()
	local localization = useLocalization(v)

	return React.createElement(WidgetLayout, {
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromScale(1, 1),
		LayoutOrder = props.LayoutOrder,
		padding = {
			left = UDim.new(0, tokens.Size.Size_400),
			right = UDim.new(0, tokens.Size.Size_400),
		},
		headerSlot =
			if props.hasQuery then nil else React.createElement(WidgetHeader, {
				titleText = localization.widgetTitle,
			}),
		contentSlot = React.createElement(SuggestedItemList, {
			items = props.items,
			firstSuggestedItemRef = props.firstSuggestedItemRef,
			disableScroll = true,
		}),
	})
end

return RecentSearchTermsWidget