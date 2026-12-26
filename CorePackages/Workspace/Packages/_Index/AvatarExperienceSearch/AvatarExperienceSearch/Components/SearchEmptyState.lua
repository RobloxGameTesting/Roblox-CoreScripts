local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)

local useDesignTokens = require(parent.Style).useDesignTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local v = { emptyStateText = "Feature.Catalog.Search.LandingPage.Empty" }

local function mapTokens(p)
	return {
		backgroundColor = p.Color.Surface.Surface_0.Color3,
		backgroundTransparency = p.Color.Surface.Surface_0.Transparency,
		textColorGroup = p.Color.Content.Emphasis,
		textFontGroup = p.Typography.BodyLarge,
	}
end

local function SearchEmptyState(props)
	local localization = useLocalization(v)
	local designTokens = useDesignTokens(mapTokens)

	local text = props.text or localization.emptyStateText

	return React.createElement(StyledTextLabel, {
		fontStyle = designTokens.textFontGroup,
		colorStyle = designTokens.textColorGroup,
		text = text,
		textTruncate = Enum.TextTruncate.AtEnd,
		textXAlignment = Enum.TextXAlignment.Center,
		textYAlignment = Enum.TextYAlignment.Center,
		automaticSize = Enum.AutomaticSize.XY,
		size = UDim2.fromScale(1, 1),
	})
end

return SearchEmptyState