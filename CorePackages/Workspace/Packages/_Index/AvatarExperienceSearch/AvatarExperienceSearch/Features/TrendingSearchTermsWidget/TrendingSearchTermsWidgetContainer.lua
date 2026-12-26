local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)

local TrendingSearchTermsWidget = require(script.Parent.TrendingSearchTermsWidget)
local useTrendingSearchTermsWidgetProps = require(script.Parent.useTrendingSearchTermsWidgetProps)

local function TrendingSearchTermsWidgetContainer(props)
	local trendingSearchTermsWidgetProps = useTrendingSearchTermsWidgetProps({
		onSubmitSearch = props.onSubmitSearch,
	})

	return React.createElement(TrendingSearchTermsWidget, {
		chips = trendingSearchTermsWidgetProps.chips,
		LayoutOrder = props.LayoutOrder,
	})
end

return TrendingSearchTermsWidgetContainer