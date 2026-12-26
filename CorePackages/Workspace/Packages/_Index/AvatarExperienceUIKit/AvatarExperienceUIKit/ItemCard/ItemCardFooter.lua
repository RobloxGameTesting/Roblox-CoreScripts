local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens

local ItemCardPriceLine = require(script.Parent.ItemCardPriceLine)
local ItemCardCreatorName = require(script.Parent.ItemCardCreatorName)
local ItemCardTitle = require(script.Parent.ItemCardTitle)
local FFlagAXItemCardComponentsMemo = require(parent.AvatarExperienceFlags).FFlagAXItemCardComponentsMemo
local FFlagAXItemCardTitleMaxLines = require(parent.AvatarExperienceFlags).FFlagAXItemCardTitleMaxLines

local function ItemCardFooter(props)
	local tokens = useTokens()
	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		ClipsDescendants = true,
	}, {
		ItemCardFooterLayout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, tokens.Gap.XSmall),
		}),
		ItemCardFooterInfo = if props.title or props.creatorName
			then React.createElement("Frame", {
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 1,
			}, {
				ItemCardFooterInfoLayout = React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, tokens.Gap.XXSmall),
				}),
				ItemCardFooterInfoTitle = if props.title
					then React.createElement(ItemCardTitle, {
						title = props.title,
						titleTextSize = props.titleTextSize,
						maxLines = if FFlagAXItemCardTitleMaxLines then props.titleMaxLines else nil,
						LayoutOrder = 1,
						TextXAlignment = props.TextXAlignment,
					})
					else nil,

				ItemCardFooterInfoCreatorName = if props.creatorName
					then React.createElement(ItemCardCreatorName, {
						name = props.creatorName,
						hasVerifiedBadge = props.creatorHasVerifiedBadge,
						LayoutOrder = 2,
						TextXAlignment = props.TextXAlignment,
					})
					else nil,
			})
			else nil,

		ItemCardFooterPrice = if props.priceLineContent
			then React.createElement(ItemCardPriceLine, { content = props.priceLineContent, LayoutOrder = 2 })
			else nil,
	})
end

return if FFlagAXItemCardComponentsMemo then React.memo(ItemCardFooter) else ItemCardFooter