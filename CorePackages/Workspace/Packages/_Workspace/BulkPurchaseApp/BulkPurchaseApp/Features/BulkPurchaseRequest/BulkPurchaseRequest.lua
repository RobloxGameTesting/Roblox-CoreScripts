local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")
local parent = BulkPurchaseApp.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationRoactContext = require(parent.Localization).LocalizationRoactContext
local useDesignTokens = require(parent.Style).useDesignTokens
local UIBlox = require(parent.UIBlox)

local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FullPagePrompt = require(BulkPurchaseApp.Components.FullPagePrompt)
local PriceBox = require(BulkPurchaseApp.Components.PriceBox)
local LineItemLayout = require(BulkPurchaseApp.Components.LineItemLayout)
local FullPagePromptTwoPanelLayout = require(BulkPurchaseApp.Components.FullPagePromptTwoPanelLayout)
local Divider = require(BulkPurchaseApp.Components.Divider)
local FullPagePromptScrollList = require(BulkPurchaseApp.Components.FullPagePromptScrollList)
local FFlagFixVP8143 = require(BulkPurchaseApp.Flags.FFlagFixVP8143)
local FFlagBulkPurchaseEnablePurchaseOptions = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseEnablePurchaseOptions)
local FFlagAXAddPlusUpsellToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddPlusUpsellToBulkPurchase)
local FFlagAXAddOffersToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddOffersToBulkPurchase)
local FFlagBulkPurchaseTestPurchaseHint = require(BulkPurchaseApp.Flags.FFlagBulkPurchaseTestPurchaseHint)

local ItemList = require(BulkPurchaseApp.Components.ItemList)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local RobloxSubscriptionPurchaseApp = require(parent.RobloxSubscriptionPurchaseApp)
local ItemStatusKeyToLocalizationKey = require(BulkPurchaseApp.Enums.ItemStatusKeyToLocalizationKey)
local Types = require(BulkPurchaseApp.Store.Types)

local BulkPurchaseRequestItem = require(script.Parent.BulkPurchaseRequestItem)
local BulkPurchaseRequestOwnedItem = require(script.Parent.BulkPurchaseRequestOwnedItem)
local BulkPurchaseRequestUnpurchasableItem = require(script.Parent.BulkPurchaseRequestUnpurchasableItem)

local ItemPresentationMapper = require(script.Parent.ItemPresentationMapper)
local mapItemsToRowPresentation = ItemPresentationMapper.mapItemsToRowPresentation
local mapOwnedItemsToRowPresentation = ItemPresentationMapper.mapOwnedItemsToRowPresentation
local mapUnpurchasableItemsToRowPresentation = ItemPresentationMapper.mapUnpurchasableItemsToRowPresentation

local options = {
	heading = "CoreScripts.BulkPurchasePrompt.RequestPrompt.Heading",
	listHeading = "CoreScripts.BulkPurchasePrompt.RequestPrompt.ItemListPurchaseHeading",
	itemCount = "CoreScripts.BulkPurchasePrompt.RequestPrompt.ItemListPurchaseCount",
	itemOwned = "CoreScripts.BulkPurchasePrompt.RequestPrompt.ItemOwned",
}

local function BulkPurchaseRequest(props)
	local localization = useLocalization(options)
	local localizationRoact = React.useContext(LocalizationRoactContext)
	local defaultFocusBehavior, ref = ReactFocusNavigation.useDefaultFocusBehavior()

	local v = if FFlagFixVP8143
		then React.useCallback(function(current)
			if typeof(props.purchaseButtonRef) == "table" then
				props.purchaseButtonRef.current = current
			end
			if typeof(defaultFocusBehavior) == "function" then
				defaultFocusBehavior(current)
			elseif typeof(defaultFocusBehavior) == "table" then
				defaultFocusBehavior.current = current
			end
		end, { props.purchaseButtonRef })
		else nil

	local designTokens = useDesignTokens()
	local fontStyle = {
		LineHeight = designTokens.Typography.BodyLarge.LineHeight,
		Font = designTokens.Typography.TitleLarge.Font,
		FontSize = designTokens.Typography.BodyLarge.FontSize,
		LetterSpacing = designTokens.Typography.BodyLarge.LetterSpacing,
	}
	local emphasis = designTokens.Color.Content.Emphasis

	local state, setState = React.useBinding(Vector2.new(0, 0))

	local localization2 = useLocalization(ItemStatusKeyToLocalizationKey)
	local success = designTokens.Color.System.Success
	local alert = designTokens.Color.System.Alert

	local items = mapItemsToRowPresentation(
		props.items,
		if FFlagBulkPurchaseEnablePurchaseOptions then localizationRoact else nil
	)
	local items2 = {}
	local mappedOwnedItems = mapOwnedItemsToRowPresentation(props.ownedItems, emphasis, localization)

	local mappedUnpurchasableItems = mapUnpurchasableItemsToRowPresentation(
		props.unpurchasableItems,
		localization2,
		success,
		alert
	)
	table.move(mappedOwnedItems, 1, #mappedOwnedItems, #items2 + 1, items2)
	table.move(
		mappedUnpurchasableItems,
		1,
		#mappedUnpurchasableItems,
		#items2 + 1,
		items2
	)

	local flag = #items2 > 0

	return React.createElement(
		FullPagePrompt,
		{ onClose = props.onClose, title = localization.heading, ref = ref },
		React.createElement(FullPagePromptTwoPanelLayout, {
			size = React.createBinding(UDim2.fromScale(1, 1)),
			startSlot = React.createElement(
				"Frame",
				{
					BorderSizePixel = 0,
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
				},
				React.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = UDim.new(0, designTokens.Size.Size_600),
				}),
				React.createElement(
					"Frame",
					{
						BorderSizePixel = 0,
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						LayoutOrder = 1,
						[React.Change.AbsoluteSize] = function(guiObject)
							setState(guiObject.AbsoluteSize)
						end,
					},
					React.createElement("UIPadding", {
						PaddingRight = UDim.new(0, designTokens.Size.Size_250),
					}),
					React.createElement(LineItemLayout, {
						startSlot = React.createElement(StyledTextLabel, {
							fontStyle = fontStyle,
							colorStyle = emphasis,
							text = localization.listHeading,
						}),
						endSlot = React.createElement(StyledTextLabel, {
							fontStyle = fontStyle,
							colorStyle = emphasis,
							text = localization.itemCount:gsub("{.*}", tostring(#props.items)),
						}),
						LayoutOrder = 1,
					})
				),
				React.createElement(
					FullPagePromptScrollList,
					{
						LayoutOrder = 2,
						size = state:map(function(vector2: Vector2)
							return UDim2.new(1, 0, 1, -(vector2.Y + designTokens.Size.Size_600))
						end),
					},
					React.createElement(ItemList, { items = items }),
					if flag then React.createElement(Divider) else nil,
					if flag then React.createElement(ItemList, { items = items2 }) else nil
				)
			),

			endSlot = React.createElement(PriceBox, {
				currentBalance = props.currentBalance,
				totalCost = props.totalCost,
				discountInformation = props.discountInformation,
				missingRobux = props.currentBalance - props.totalCost < 0,
				onAccept = props.onAccept,
				buttonRef = if FFlagFixVP8143 then v else defaultFocusBehavior,
				isDisabled = props.isDisabled,
				shouldShowBlackbirdUpsellBanner =
					if FFlagAXAddPlusUpsellToBulkPurchase then props.shouldShowBlackbirdUpsellBanner else nil,

				blackbirdUpsellBannerProductInfo =
					if FFlagAXAddPlusUpsellToBulkPurchase then props.blackbirdUpsellBannerProductInfo else nil,

				onBlackbirdUpsellActivated =
					if FFlagAXAddPlusUpsellToBulkPurchase then props.onBlackbirdUpsellActivated else nil,

				offerData = if FFlagAXAddOffersToBulkPurchase then props.offerData else nil,
				toggleOfferSelected = if FFlagAXAddOffersToBulkPurchase then props.toggleOfferSelected else nil,
				isTestPurchase = if FFlagBulkPurchaseTestPurchaseHint then props.isTestPurchase else nil,
			}),
		})
	)
end

return BulkPurchaseRequest