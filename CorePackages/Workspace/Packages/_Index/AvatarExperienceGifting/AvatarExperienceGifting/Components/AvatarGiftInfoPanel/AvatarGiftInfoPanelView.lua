local AvatarExperienceGifting = script:FindFirstAncestor("AvatarExperienceGifting")
local parent = AvatarExperienceGifting.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Gifting = require(parent.Gifting)
local InfoTooltip = Gifting.Components.InfoTooltip

local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View
local IconName = Foundation.Enums.IconName
local getIconRichText = Foundation.Utility.getIconRichText
local useTokens = Foundation.Hooks.useTokens

local function robuxText(priceText: string): string -- 2 equivalent calls inferred from this helper
	return `{getIconRichText(IconName.Robux)} {priceText}`
end

local function AvatarGiftInfoPanelView(props)
	local tokens = useTokens()
	local priceText = props.priceText
	local originalPriceText = props.originalPriceText
	local pricingNote = props.pricingNote
	local thumbnailSize = props.thumbnailSize or tokens.Size.Size_1600

	return React.createElement(View, {
		tag = "col align-x-center gap-small size-full-0 auto-y padding-large radius-large bg-shift-100",
		testId = "AvatarGiftInfoPanelView",
		LayoutOrder = props.LayoutOrder,
	}, {
		Thumbnail = React.createElement(Image, {
			Image = props.thumbnailUrl,
			Size = UDim2.fromOffset(thumbnailSize, thumbnailSize),
			tag = "aspect-1-1",
			testId = "avatar-gift-info-panel-thumbnail",
			LayoutOrder = 1,
		}),
		Details = React.createElement(
			View,
			{ tag = "col align-x-center gap-xsmall size-full-0 auto-y", LayoutOrder = 2 },
			{
				Title = React.createElement(Text, {
					tag = "size-full-0 auto-y text-title-medium text-wrap text-align-x-center content-emphasis",
					Text = props.itemName,
					testId = "avatar-gift-info-panel-title",
					LayoutOrder = 1,
				}),
				Price = if priceText
					then React.createElement(
						View,
						{ tag = "row align-x-center align-y-center gap-small auto-xy", LayoutOrder = 2 },
						{
							Current = React.createElement(Text, {
								tag = "auto-xy text-title-large text-no-wrap content-emphasis",
								Text = robuxText(priceText), -- inferred equivalent call
								RichText = true,
								testId = "avatar-gift-info-panel-price",
								LayoutOrder = 1,
							}),
							Original = if originalPriceText
								then React.createElement(Text, {
									tag = "auto-xy text-body-medium text-no-wrap content-muted",
									Text = `<s>{robuxText(originalPriceText)}</s>`, -- inferred equivalent call
									RichText = true,
									testId = "avatar-gift-info-panel-original-price",
									LayoutOrder = 2,
								})
								else nil,
						}
					)
					else nil,

				PricingNote = if pricingNote
					then React.createElement(InfoTooltip, {
						text = pricingNote.text,
						tooltipTitle = pricingNote.tooltipTitle,
						tooltipText = pricingNote.tooltipText,
						testId = "avatar-gift-info-panel-pricing",
						LayoutOrder = 3,
					})
					else nil,

				Caption = if props.captionText
					then React.createElement(Text, {
						tag = "size-full-0 auto-y text-caption-small text-wrap text-align-x-center content-default",
						Text = props.captionText,
						testId = "avatar-gift-info-panel-caption",
						LayoutOrder = 4,
					})
					else nil,
			}
		),
	})
end

return React.memo(AvatarGiftInfoPanelView)