local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useDesignTokens = require(parent.Style).useDesignTokens
local UIBlox = require(parent.UIBlox)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType

local FullPagePrompt = require(BulkPurchaseApp.Components.FullPagePrompt)
local FullPagePromptTwoPanelLayout = require(BulkPurchaseApp.Components.FullPagePromptTwoPanelLayout)
local Divider = require(BulkPurchaseApp.Components.Divider)
local ItemListHeader = require(BulkPurchaseApp.Components.ItemListHeader)
local FullPagePromptScrollList = require(BulkPurchaseApp.Components.FullPagePromptScrollList)
local Box = require(BulkPurchaseApp.Components.Box)
local PriceBoxLine_DEPRECATED = require(BulkPurchaseApp.Components.PriceBoxLine_DEPRECATED)

local Style = require(parent.Style)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardComponents = AvatarExperienceUIKit.ItemCardComponents
local ItemCardThumbnail = ItemCardComponents.ItemCardThumbnail
local ItemList = require(BulkPurchaseApp.Components.ItemList)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local ItemStatusToItemStatusKey = require(BulkPurchaseApp.Enums.ItemStatusToItemStatusKey)
local ItemStatusKeyToLocalizationKey = require(BulkPurchaseApp.Enums.ItemStatusKeyToLocalizationKey)

local function toCardPropsWithId(props, id: string) -- 1 equivalent call inferred from this helper
	local clone = table.clone(props)
	clone.id = id
	return clone
end

local options = {
	heading = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.Heading",
	unsuccessfulHeading = "CoreScripts.BulkPurchasePrompt.CompletedPrompt.ErrorHeading",
	notice = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.Notice",
	itemListSuccessfulCount = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.ItemListSuccessfulCount",
	itemListUnsuccessfulCount = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.ItemListUnsuccessfulCount",
	itemListSuccessfulHeading = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.ItemListSuccessfulHeading",
	itemListUnsuccessfulHeading = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.ItemListUnsuccessfulHeading",
	robuxSpent = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.PriceBox.RobuxSpent",
	currentBalance = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.PriceBox.CurrentBalance",
	dismissCTA = "CoreScripts.BulkPurchasePrompt.PartialPurchaseCompletedPrompt.PriceBox.DismissCTA",
}

local function mapTokens(data)
	return {
		boxBackground = data.Color.Surface.Surface_100.Color3,
		boxPadding = data.Size.Size_600,
		boxCornerRadius = data.Radius.Medium,
		buttonMarginTop = data.Size.Size_400,
		buttonHeight = data.Size.Size_900,
		lineItemSpacing = data.Size.Size_100,
		noticeFontStyle = data.Typography.BodyLarge,
		noticeColorStyle = data.Color.Content.Muted,
		noticeMarginBottom = data.Size.Size_600,
		successColor = data.Color.System.Success,
		failureColor = data.Color.System.Alert,
	}
end

local function mapBulkPurchasePartialSuccessItemsToRowPresentation(items, localization, successColor, failureColor)
	local cardPropsWithIds = {}
	for _, item in items do
		local key = ItemStatusToItemStatusKey[item.status]
		local text = localization[key]
		local colorStyle
		if item.status == Enum.MarketplaceItemPurchaseStatus.Success then
			colorStyle = successColor
		else
			colorStyle = failureColor
		end

		local v = {
			type = "text",
			text = text,
			colorStyle = colorStyle,
		}
		local v2 = {
			presentationSlot = React.createElement(ItemCardThumbnail, { url = item.image }),
			title = item.name,
			priceLineContent = { v },
		}
		table.insert(cardPropsWithIds, toCardPropsWithId(v2, item.id)) -- inferred equivalent call
	end
	return cardPropsWithIds
end

local function BulkPurchasePartialSuccess(props)
	local designTokens = useDesignTokens(mapTokens)
	local localization = useLocalization(options)
	local localization2 = useLocalization(ItemStatusKeyToLocalizationKey)
	local state, setState = React.useBinding(Vector2.new(0, 0))
	local hasSuccessfulItems = #props.successfulItems > 0

	return React.createElement(
		FullPagePrompt,
		{
			onClose = props.onDismiss,
			title = if hasSuccessfulItems then localization.heading else localization.unsuccessfulHeading,
		},
		React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, designTokens.noticeMarginBottom),
		}),
		React.createElement(
			"Frame",
			{
				Size = UDim2.fromScale(1, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				[React.Change.AbsoluteSize] = function(guiObject)
					setState(guiObject.AbsoluteSize)
				end,
			},
			React.createElement(StyledTextLabel, {
				fontStyle = designTokens.noticeFontStyle,
				colorStyle = designTokens.noticeColorStyle,
				text = localization.notice,
				layoutOrder = 1,
				automaticSize = Enum.AutomaticSize.XY,
			})
		),
		React.createElement(FullPagePromptTwoPanelLayout, {
			LayoutOrder = 2,
			size = state:map(function(vector2: Vector2)
				return UDim2.new(1, 0, 1, -(vector2.Y + designTokens.noticeMarginBottom))
			end),
			startSlot = React.createElement(
				FullPagePromptScrollList,
				{ LayoutOrder = 1, size = React.createBinding(UDim2.fromScale(1, 1)) },
				React.createElement(ItemListHeader, {
					heading = localization.itemListUnsuccessfulHeading,
					itemCount = localization.itemListUnsuccessfulCount:gsub("{.*}", tostring(#props.unsuccessfulItems)),
					LayoutOrder = 1,
				}),
				React.createElement(ItemList, {
					items = mapBulkPurchasePartialSuccessItemsToRowPresentation(
						props.unsuccessfulItems,
						localization2,
						designTokens.successColor,
						designTokens.failureColor
					),
					LayoutOrder = 2,
				}),
				if hasSuccessfulItems then React.createElement(Divider, { LayoutOrder = 3 }) else nil,
				if hasSuccessfulItems then React.createElement(ItemListHeader, {
					heading = localization.itemListSuccessfulHeading,
					itemCount = localization.itemListSuccessfulCount:gsub("{.*}", tostring(#props.successfulItems)),
					LayoutOrder = 4,
				}) else nil,
				if hasSuccessfulItems then React.createElement(ItemList, {
					items = mapBulkPurchasePartialSuccessItemsToRowPresentation(
						props.successfulItems,
						localization2,
						designTokens.successColor,
						designTokens.failureColor
					),
					LayoutOrder = 5,
				}) else nil
			),

			endSlot = React.createElement(
				"Frame",
				{
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
				},
				React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, designTokens.buttonMarginTop),
				}),
				React.createElement(Box, {
					padding = designTokens.boxPadding,
					cornerRadius = UDim.new(0, designTokens.boxCornerRadius),
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = designTokens.boxBackground,
					BorderSizePixel = 0,
				}, {
					Layout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Top,
						Padding = UDim.new(0, designTokens.lineItemSpacing),
					}),
					RobuxSpent = React.createElement(PriceBoxLine_DEPRECATED, {
						text = localization.robuxSpent,
						amount = props.robuxSpent,
						highlight = true,
						LayoutOrder = 1,
					}),
					CurrentBalance = React.createElement(PriceBoxLine_DEPRECATED, {
						text = localization.currentBalance,
						amount = props.currentBalance,
						LayoutOrder = 2,
					}),
				}),
				React.createElement(Button, {
					text = localization.dismissCTA,
					onActivated = props.onDismiss,
					buttonType = ButtonType.PrimarySystem,
					size = UDim2.new(1, 0, 0, designTokens.buttonHeight),
				})
			),
		})
	)
end

return BulkPurchasePartialSuccess