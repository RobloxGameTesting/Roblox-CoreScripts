local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local useConvertedItemData = require(AvatarExperienceInspectAndBuy.Hooks.useConvertedItemData)
local useItemStatusLocalization = require(AvatarExperienceInspectAndBuy.Hooks.useItemStatusLocalization)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local BuyActionBar = require(AvatarExperienceInspectAndBuy.Components.Common.BuyActionBar)
local Foundation = require(parent.Foundation)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local itemDetailsUtils = require(AvatarExperienceInspectAndBuy.Utils.itemDetailsUtils)
local isCollectible = itemDetailsUtils.isCollectible
local calculatePurchaseStatusForItem = itemDetailsUtils.calculatePurchaseStatusForItem
local getPriceInRobux = itemDetailsUtils.getPriceInRobux
local formatNumber = require(AvatarExperienceInspectAndBuy.Utils.formatNumber)
local useRobloxPlusUpsell = require(AvatarExperienceInspectAndBuy.Hooks.useRobloxPlusUpsell)
local FFlagAXIaBPlusExclusiveUpsell = require(parent.AvatarExperienceFlags).FFlagAXIaBPlusExclusiveUpsell

local function usePurchaseButtonProps(data)
	local convertedItemData = useConvertedItemData(data.selectedItem)
	local priceStatus = getPriceStatus(convertedItemData)
	local itemStatusLocalization = useItemStatusLocalization(convertedItemData)

	local robloxPlusUpsell = if FFlagAXIaBPlusExclusiveUpsell then useRobloxPlusUpsell(convertedItemData) else nil

	local purchaseButtonProps = React.useMemo(function()
		return {
			purchaseButtonText = data.purchaseButtonText,
			onPurchase = data.onBulkPurchase,
			isDisabled = data.isDisabled,
			showRobuxIcon = false,
			variant = Foundation.Enums.ButtonVariant.Emphasis,
		}
	end, { data })

	local purchaseButtonProps2 = React.useMemo(function()
		if robloxPlusUpsell then
			return {
				purchaseButtonText = robloxPlusUpsell.text,
				isDisabled = false,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				onPurchase = robloxPlusUpsell.onActivated,
				fitText = true,
				testId = "--economy-avatar-experience-button-item-details-get-roblox-plus",
			}
		end

		local isFree = priceStatus == PriceStatus.Free
			or priceStatus == PriceStatus.PurchaseFromRoblox
			or priceStatus == PriceStatus.PurchaseFromResale

		return {
			purchaseButtonText = itemStatusLocalization[priceStatus],
			isDisabled = not isFree,
			variant =
				if not isFree then Foundation.Enums.ButtonVariant.Standard else Foundation.Enums.ButtonVariant.Emphasis,
			onPurchase = function()
				if convertedItemData then
					local collectible = isCollectible(convertedItemData)
					local purchaseStatusForItem = calculatePurchaseStatusForItem(convertedItemData, priceStatus)
					data.onPromptPurchase(
						convertedItemData.id,
						convertedItemData.itemType,
						purchaseStatusForItem.collectibleItemId,
						purchaseStatusForItem.collectibleLowestAvailableResaleProductId,
						purchaseStatusForItem.collectibleLowestAvailableResaleItemInstanceId,
						purchaseStatusForItem.collectibleLowestResalePrice,
						collectible
					)
				end
			end,
		}
	end, { data, priceStatus, convertedItemData, robloxPlusUpsell })

	if data.selectedItem then
		return {
			purchaseButtonProps = purchaseButtonProps2,
			priceLabel = {
				leftLabel = data.localizedStrings.total or "",
				priceInRobux = formatNumber(getPriceInRobux(convertedItemData, priceStatus)),
			},
			priceStatus = priceStatus,
		}
	end
	return {
		purchaseButtonProps = purchaseButtonProps,
		priceLabel = {
			leftLabel = data.localizedStrings.totalItems or "",
			priceInRobux = data.formattedTotalPrice,
		},
	}
end

return usePurchaseButtonProps