local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local formatNumber = require(parent2.Utility.formatNumber)

local React = require(parent3.React)

local Foundation = require(parent3.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Text = Foundation.Text
local Image = Foundation.Image
local View = Foundation.View
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius

local VirtualItemBadgeType = require(parent2.Enums.VirtualItemBadgeType)

local ModelViewport = require(parent2.Generic.ModelViewport)
local YellowBadge = require(parent2.Generic.YellowBadge)

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent3.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useRobuxText = require(parent2.Generic.Hooks.useRobuxText)

local FFlagUnifiedPurchaseFlowMarketplaceUIImprovements = require(parent2.Parent.SharedFlags).FFlagUnifiedPurchaseFlowMarketplaceUIImprovements
local FFlagUnifiedPurchaseAddSkeleton = require(parent2.Parent.SharedFlags).FFlagUnifiedPurchaseAddSkeleton

local FFlagEnableUnifiedPurchaseFlowForDevSubs = require(parent2.Parent.SharedFlags).FFlagEnableUnifiedPurchaseFlowForDevSubs

local GetFFlagDiscountInfoForSubscriptionPurchaseModalLua = require(parent2.Parent.SharedFlags).GetFFlagDiscountInfoForSubscriptionPurchaseModalLua

local FFlagLuaAppsEnablePromptVIPServerPurchase = require(parent2.Parent.SharedFlags).FFlagLuaAppsEnablePromptVIPServerPurchase
local FFlagLuaAppAddTestIdsForArrow = require(parent2.Parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow
local testId = FFlagLuaAppAddTestIdsForArrow and "--iap-product-details-name" or nil
local testId2 = FFlagLuaAppAddTestIdsForArrow and "--iap-product-details-price" or nil
local testId3 = FFlagLuaAppAddTestIdsForArrow and "--iap-product-details-icon" or nil
local default = require(parent3.LoggingProtocol).default
local VirtualItemBadgeCounter = require(parent2.Generic.Events.VirtualItemBadgeCounter)
local VirtualItemBadgeShownCounter = VirtualItemBadgeCounter.VirtualItemBadgeShownCounter

local function withMaxLength(itemName: string): string -- 1 equivalent call inferred from this helper
	if #itemName > 50 then
		return itemName:sub(1, 50) .. "..."
	end
	return itemName
end

local PricingTypes = require(parent2.ProductPurchase.PricingTypes)

return function(props)
	local fFlagDiscountInfo = GetFFlagDiscountInfoForSubscriptionPurchaseModalLua()
	local itemPrice = props.itemPrice
	local v = if itemPrice then itemPrice.priceInRobux else props.itemRobuxCost

	local localization = useLocalization({ Popular = "IAPExperience.RobuxUpsell.Text.PopularItem" })

	local priceSuffix = props.priceSuffix

	local tokens = useTokens()
	local v2 = if props.isPortrait then 128 else 72
	local robuxText
	if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then
		robuxText = useRobuxText(v)
	end
	local robuxText2 = useRobuxText(if itemPrice then itemPrice.basePriceInRobux else props.itemRobuxCost)
	local v3 = itemPrice and itemPrice.basePriceInRobux > itemPrice.priceInRobux

	local v4
	if FFlagLuaAppsEnablePromptVIPServerPurchase and props.includePriceSuffixOnOriginal ~= nil then
		v4 = props.includePriceSuffixOnOriginal
	else
		v4 = fFlagDiscountInfo
	end

	if props.isCompact then
		v2 *= 0.7
	end

	local itemIcon
	if props.model ~= nil then
		itemIcon = React.createElement(ModelViewport, {
			model = props.model,
			Position = UDim2.fromOffset(5, 5),
			Size = UDim2.fromOffset(v2, v2),
		})
	elseif FFlagUnifiedPurchaseAddSkeleton and props.itemIcon == nil and props.isLoading then
		itemIcon = React.createElement(Skeleton, {
			LayoutOrder = 1,
			Size = UDim2.fromOffset(v2, v2),
			radius = Radius.Circle,
		})
	else
		itemIcon = React.createElement(Image, {
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 5, 0, 5),
			Size = UDim2.new(0, v2, 0, v2),
			ScaleType = Enum.ScaleType.Stretch,
			Image = if props.itemIcon then props.itemIcon else "icons/status/imageunavailable",
			testId = testId3,
			imageStyle = {
				Transparency = if props.itemIcon then nil else tokens.Color.Content.Default.Transparency,
			},
		})
	end

	local itemBadge = if props.badgeType and props.badgeType == VirtualItemBadgeType.Popular
		then React.createElement(YellowBadge, {
			LayoutOrder = 3,
			Text = localization.Popular,
			Icon = "icons/menu/fire_fill",
		})
		else nil

	React.useEffect(function()
		if not itemBadge then
			return
		end

		default:logRobloxTelemetryCounter(VirtualItemBadgeShownCounter, 1, {
			badgeType = props.badgeType,
		})
	end, {})
	local tag = props.isCompact and "auto-xy text-align-x-left text-wrap text-title-small content-emphasis"
		or "auto-xy text-align-x-left text-wrap text-title-medium content-emphasis"

	local tag2 = props.isCompact and "auto-xy text-align-x-left text-wrap text-title-small content-emphasis"
		or "auto-xy text-align-x-left text-wrap text-title-medium content-emphasis"

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
		tag = "auto-y row gap-small align-y-center align-x-left",
	}, {
		ItemIcon = itemIcon,
		ItemDetailsFrame = React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(1, -v2 - 6, 0, 0),
			tag = "col auto-y gap-small",
		}, {
			ItemName = if FFlagUnifiedPurchaseAddSkeleton and props.isLoading and props.itemName == nil
				then React.createElement(Skeleton, {
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, 0.3),
					radius = Radius.Circle,
					tag = "position-bottom-center",
				})
				else React.createElement(Text, {
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0, 0),
					Text = withMaxLength(props.itemName), -- inferred equivalent call
					tag = tag,
					testId = testId,
				}),
			ItemSubtitle = props.subtitleView,
			ItemDetails = if FFlagUnifiedPurchaseAddSkeleton and props.isLoading and v == nil
				then React.createElement(Skeleton, {
					LayoutOrder = if props.subtitleView then 3 else 2,
					Size = UDim2.fromScale(0.4, 0.3),
					radius = Radius.Circle,
				})
				else React.createElement(
					View,
					{
						LayoutOrder = if props.subtitleView then 3 else 2,
						tag = props.isPortrait and "auto-xy col gap-small align-y-center"
							or fFlagDiscountInfo and v3 and "row align-y-center gap-small auto-xy clip"
							or "auto-xy row gap-small align-y-center",
					},
					{
						ItemCost = if FFlagLuaAppsEnablePromptVIPServerPurchase and props.priceText
							then React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.priceText,
								tag = tag2,
								RichText = true,
								testId = testId2,
							})
							elseif v
							then (if FFlagUnifiedPurchaseFlowMarketplaceUIImprovements then React.createElement(Text, {
								LayoutOrder = 1,
								Text = robuxText
									.. (if priceSuffix and priceSuffix ~= "" then "" .. priceSuffix else ""),
								tag = tag2,
								RichText = true,
								testId = testId2,
							}) else React.createElement(Text, {
								LayoutOrder = 1,
								Text = utf8.char(57346) .. " " .. formatNumber(
									LocalizationService.RobloxLocaleId,
									v
								) .. (if priceSuffix and priceSuffix ~= "" then "" .. priceSuffix else ""),
								tag = "auto-xy text-align-x-left text-wrap text-title-medium content-emphasis",
								testId = testId2,
							}))
							elseif FFlagEnableUnifiedPurchaseFlowForDevSubs and props.itemDisplayPrice
							then React.createElement(Text, {
								LayoutOrder = 1,
								Text = props.itemDisplayPrice
									.. (if priceSuffix and priceSuffix ~= "" then "" .. priceSuffix else ""),
								tag = tag2,
								testId = testId2,
							})
							else nil,

						OriginalPrice = if v3 and robuxText2
							then React.createElement(Text, {
								LayoutOrder = 2,
								Text = "<s>" .. robuxText2
									.. (if v4 and priceSuffix and priceSuffix ~= "" then priceSuffix else "") .. "</s>",
								tag = "auto-xy text-align-x-left text-wrap text-body-small content-default",
								RichText = true,
							})
							else nil,

						ItemBadge = itemBadge,
					}
				),
		}),
	})
end