local BulkPurchaseApp = script:FindFirstAncestor("BulkPurchaseApp")

local Types = require(BulkPurchaseApp.Store.Types)
local PurchasableStateEnum = require(BulkPurchaseApp.Enums.PurchasableStateEnum)
local createPurchasableItem = require(script.Parent.createPurchasableItem)
local createOwnedItem = require(script.Parent.createOwnedItem)
local createUnpurchasableItem = require(script.Parent.createUnpurchasableItem)

local FFlagAXAddPlusUpsellToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddPlusUpsellToBulkPurchase)
local FFlagAXAddOffersToBulkPurchase = require(BulkPurchaseApp.Flags.FFlagAXAddOffersToBulkPurchase)

local function selectBulkPurchaseRequestState(data)
	local items = {}
	local ownedItems = {}
	local unpurchasableItems = {}
	if data.itemData then
		for _, v in data.itemData do
			if v.purchasableState == PurchasableStateEnum.Purchasable then
				table.insert(items, createPurchasableItem(v))
				if v.ownedCount and v.ownedCount > 0 then
					table.insert(ownedItems, createOwnedItem(v))
				end
			else
				table.insert(unpurchasableItems, createUnpurchasableItem(v))
			end
		end
	end

	return {
		totalCost = data.totalCost or 0,
		items = items,
		ownedItems = ownedItems,
		unpurchasableItems = unpurchasableItems,
		balance = data.balance or 0,
		discountInformation = data.discountInformation,
		offerData = if FFlagAXAddOffersToBulkPurchase then data.offerData else nil,
		disablePurchase = if FFlagAXAddPlusUpsellToBulkPurchase then data.disablePurchase else nil,
	}
end

return selectBulkPurchaseRequestState