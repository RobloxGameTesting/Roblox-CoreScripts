local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local AXCommon = require(parent.AXCommon)
local IxpUtils = require(parent.IxpUtils)
local RoactGamepad = require(parent.RoactGamepad)
local avatarScreen = require(parent.AvatarExperienceNavigation).Enums.AvatarScreen
local useTokens = require(parent.Foundation).Hooks.useTokens
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useNavigation = require(parent.Navigation).useNavigation
local CatalogItemCard = AXCommon.Components.CatalogItemCard.CatalogItemCard
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local ItemCardThumbnail = AvatarExperienceUIKit.ItemCardComponents.ItemCardThumbnail
local WidgetHeader = AvatarExperienceUIKit.WidgetComponents.WidgetHeader
local WidgetLayout = AvatarExperienceUIKit.WidgetComponents.WidgetLayout

local Carousel = require(AvatarExperienceSearch.Components.Carousel.Carousel)
local SearchLandingPageWidgetEnum = require(AvatarExperienceSearch.Enums.SearchLandingPageWidgetEnum)
local getRbxThumbType = AXCommon.Utils.getRbxThumbType

local useRecentlyViewedSearchItemsWidgetProps = require(AvatarExperienceSearch.Features.RecentlyViewedSearchItemsWidget.useRecentlyViewedSearchItemsWidgetProps)

local AXRecentlyViewedSearchItemsIXPTest = AXCommon.Experiments.AXRecentlyViewedSearchItemsIXPTest

local options = {
	widgetTitleSearchItems = "Feature.Avatar.Label.SearchLandingPage.Title.RecentlyViewedSearchItems",
	widgetTitleAllItems = "Feature.Avatar.Label.SearchLandingPage.Title.RecentlyViewedItems",
}

local function RecentlyViewedSearchItemsWidget(props)
	local navigation = useNavigation()
	local tokens = useTokens()
	local items = props.items or {}

	local localization = useLocalization(options)
	local testVariable = IxpUtils.readTestVariable(AXRecentlyViewedSearchItemsIXPTest.EnabledSaveInCatalog)

	local xOffset = props.itemWidth

	if props.itemsPerRow > 0 and #items > props.itemsPerRow then
		xOffset = math.floor(xOffset * 0.95)
	end

	local callback = React.useCallback(function()
		local children = {}
		for layoutOrder, item in items do
			local text = `RecentlyViewedSearchItemTile-{item.id}`
			local rbxThumbType = getRbxThumbType(item.itemType)
			local lowestPrice = item.lowestPrice or item.priceInRobux or nil
			if rbxThumbType ~= nil then
				children[text] = React.createElement(CatalogItemCard, {
					onActivated = item.onActivated,
					presentationSlot = React.createElement(RoactGamepad.Focusable.Frame, {
						Size = UDim2.fromScale(1, 1),
						ClipsDescendants = true,
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
					}, {
						CornerRadius = React.createElement("UICorner", {
							CornerRadius = UDim.new(0, tokens.Size.Size_600),
						}),
						Thumbnail = React.createElement(ItemCardThumbnail, {
							url = `rbxthumb://type={rbxThumbType}&id={item.id}&w=150&h=150`,
						}),
					}),
					priceLineContent = if item.priceStatus
						then { type = "text", text = item.priceStatus }
						elseif lowestPrice then { type = "price", price = lowestPrice or 0 }
						else nil,

					title = item.name,
					Size = UDim2.fromOffset(xOffset, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ref = if layoutOrder == 1 then props.firstSuggestedItemRef else nil,
					nextSelectionDown = props.nextSelectionDown,
					nextSelectionUp = props.nextSelectionUp,
					LayoutOrder = layoutOrder,
				})
			end
		end
		return children
	end, { items, props.firstSuggestedItemRef, props.nextSelectionDown, props.nextSelectionUp, xOffset })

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
		headerSlot = React.createElement(WidgetHeader, {
			titleText = if testVariable then localization.widgetTitleAllItems else localization.widgetTitleSearchItems,
			seeAllCallback = function()
				navigation.navigate(avatarScreen.SearchLandingFocusedWidgetPage, {
					widgetType = SearchLandingPageWidgetEnum.RecentlyViewedItems,
				})
			end,
			NextSelectionDown = props.firstSuggestedItemRef,
			NextSelectionUp = props.nextSelectionUp,
		}),
		contentSlot = React.createElement("Frame", {
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromScale(1, 0),
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, -tokens.Size.Size_600),
				PaddingRight = UDim.new(0, -tokens.Size.Size_600),
			}),
			RecentlyViewedSearchItemsWidgetContent = React.createElement(Carousel, {
				itemPadding = tokens.Size.Size_250,
				carouselMargin = tokens.Size.Size_600,
			}, (callback())),
		}),
	})
end

return RecentlyViewedSearchItemsWidget