local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local ChipGroup = Foundation.ChipGroup
local ChipGroupVariant = Foundation.Enums.ChipGroupVariant
local ChipSize = Foundation.Enums.ChipSize
local Text = Foundation.Text
local View = Foundation.View
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXSearchTrendingChipLogging = AvatarExperienceFlags.FFlagAXSearchTrendingChipLogging

local useTrendingSearchTermsWidgetProps = require(script.Parent.useTrendingSearchTermsWidgetProps)

local v = { title = "Feature.Catalog.Label.Trending" }

local function TrendingSearchTermsWidget(props)
	local localization = useLocalization(v)

	if not props.chips or #props.chips == 0 then
		return nil
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,

		tag = {
			["size-full-0 auto-y padding-y-small col gap-medium"] = true,
			clip = FFlagAXSearchTrendingChipLogging,
		},
		testId = "TrendingSearchTermsWidget",
	}, {
		Title = React.createElement(Text, {
			Text = localization.title,
			LayoutOrder = 1,
			tag = "size-full-0 auto-y text-heading-small text-align-x-left text-truncate-end content-emphasis",
			testId = "TrendingSearchTermsWidget--title",
		}),
		ChipGroup = React.createElement(ChipGroup, {
			chips = props.chips,
			size = ChipSize.Medium,
			variant = ChipGroupVariant.Row,
			LayoutOrder = 2,
			testId = "TrendingSearchTermsWidget--chips",
		}),
	})
end

return TrendingSearchTermsWidget