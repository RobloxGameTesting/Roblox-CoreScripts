local defineFastFlag = game:DefineFastFlag("BulkPurchaseHandleMissingFulfillmentGroupsKey", false)

local function getLineItemsFromPurchaseResponse(player)
	if defineFastFlag then
		if player.fulfillmentGroups and player.fulfillmentGroups[1] and player.fulfillmentGroups[1].lineItems then
			return player.fulfillmentGroups[1].lineItems
		end
		return {}
	end
	return if player.fulfillmentGroups[1] then player.fulfillmentGroups[1].lineItems else {}
end

return getLineItemsFromPurchaseResponse