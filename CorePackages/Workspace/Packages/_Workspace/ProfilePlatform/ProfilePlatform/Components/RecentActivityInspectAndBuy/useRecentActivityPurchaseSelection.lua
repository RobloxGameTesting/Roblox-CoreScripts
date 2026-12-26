local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)

local Types = require(ProfilePlatform.Common.Types)
local InspectAvatarUtils = require(ProfilePlatform.Components.InspectAvatar.InspectAvatarUtils)
local sendProfilePurchaseEvents = require(ProfilePlatform.Analytics.sendProfilePurchaseEvents)

local FFlagProfileUnifiedPurchaseLogging = require(ProfilePlatform.Flags.FFlagProfileUnifiedPurchaseLogging)

local isItemPurchasable = InspectAvatarUtils.isItemPurchasable
local getPriceStatus = InspectAvatarUtils.getPriceStatus
local PriceStatusEnum = InspectAvatarUtils.PriceStatusEnum

local function useRecentActivityPurchaseSelection(list)
	local selectedItems, setSelectedItems = React.useState({})
	local ref = React.useRef({})

	React.useEffect(function()
		if #list == 0 then
			return
		end
		local idSet = {}
		local flag = false
		for _, item in list do
			local id = item.id
			if isItemPurchasable(item) and not ref.current[id] then
				ref.current[id] = true
				idSet[id] = true
				flag = true
			end
		end
		if not flag then
			return
		end
		setSelectedItems(function(p)
			return Dash.join(p, idSet)
		end)
	end, { list })

	local onToggleItem = React.useCallback(function(key: string)
		setSelectedItems(function(dict)
			return Dash.join(dict, { [key] = not dict[key] })
		end)
	end, {})

	local purchaseData = React.useMemo(function()
		local lineItems = {}
		local purchasedItems = if FFlagProfileUnifiedPurchaseLogging then {} else nil
		local totalPrice = 0
		local count = 0
		for _, item in list do
			if not item.id then
				continue
			end
			local id = item.id
			if selectedItems[id] and isItemPurchasable(item) then
				local effectivePrice = InspectAvatarUtils.getEffectivePrice(item)
				local priceStatus = getPriceStatus(item)
				local productId
				if priceStatus == PriceStatusEnum.PurchaseFromResale and item.collectibleItemDetails then
					productId = item.collectibleItemDetails.collectibleLowestAvailableResaleProductId
						or item.collectibleProductId
				else
					productId = item.collectibleProductId
				end
				table.insert(lineItems, {
					collectibleProductId = productId,
					agreedPriceRobux = effectivePrice,
				})
				if FFlagProfileUnifiedPurchaseLogging and purchasedItems then
					table.insert(purchasedItems, {
						itemId = id,
						itemType = item.itemType,
						itemSubType = tonumber(item.itemSubType),
						priceInRobux = effectivePrice,
					})
				end
				totalPrice += effectivePrice
				count += 1
			end
		end
		return {
			lineItems = lineItems,
			totalPrice = totalPrice,
			count = count,
			purchasedItems = purchasedItems,
		}
	end, { list, selectedItems })

	return {
		selectedItems = selectedItems,
		onToggleItem = onToggleItem,
		purchaseData = purchaseData,
	}
end

return useRecentActivityPurchaseSelection