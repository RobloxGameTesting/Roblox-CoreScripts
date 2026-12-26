local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local types = require(script.Parent.Parent.types)
local SharedFlags = require(parent.SharedFlags)

local FFlagHideLookDiscountPercentWithIneligibleItems = require(script.Parent.Parent.Flags.FFlagHideLookDiscountPercentWithIneligibleItems)
local FFlagPurchasePromptFetchCartPricingForLooks = SharedFlags.FFlagPurchasePromptFetchCartPricingForLooks
local FIntBlackbirdUpsellMinPriceForDiscountInclusive = SharedFlags.FIntBlackbirdUpsellMinPriceForDiscountInclusive
local FIntBlackbirdUpsellMaxPriceForDiscountInclusive = SharedFlags.FIntBlackbirdUpsellMaxPriceForDiscountInclusive

local function handleLooksProductInfoResult(player, options)
	if not player or not player.look or not player.look.items then
		return nil
	end

	local look = player.look
	local options2 = options or {}

	local set = {}
	for _, excludedAssetId in ipairs(options2.excludedAssetIds or {}) do
		set[tostring(excludedAssetId)] = true
	end
	local set2 = {}
	for _, excludedBundleId in ipairs(options2.excludedBundleIds or {}) do
		set2[tostring(excludedBundleId)] = true
	end

	local days = {}
	for _, timedOption in ipairs(options2.timedOptions or {}) do
		local itemType = timedOption.itemType
		local itemId = timedOption.itemId

		days[itemType .. ":" .. tostring(itemId)] = timedOption.days
	end

	local priceInRobux = 0
	local userBasePriceInRobux = 0
	local amountInRobuxes = {}

	local localizedDiscountAttributionsByDiscountCampaign = {}
	local flag = false
	local flag2 = false
	local collectibleItemIds = {}
	local cartPricingRequestedItems = {}

	for _, item in ipairs(look.items) do
		local id = tostring(item.id)

		if item.itemType == "Asset" and set[id] or item.itemType == "Bundle" and set2[id] then
			continue
		end

		local rentalDays = days[item.itemType .. ":" .. id]

		if FFlagPurchasePromptFetchCartPricingForLooks then
			local collectibleItemId = item.collectibleItemId or item.CollectibleItemId or item.collectible_item_id
			if type(collectibleItemId) == "string" and collectibleItemId ~= "" then
				table.insert(collectibleItemIds, collectibleItemId)
				local cartPricingRequestedItem = { collectibleItemId = collectibleItemId }
				if type(rentalDays) == "number" and rentalDays > 0 then
					cartPricingRequestedItem.rentalDays = rentalDays
				else
					cartPricingRequestedItem.isPermanent = true
				end
				table.insert(cartPricingRequestedItems, cartPricingRequestedItem)
			end
		end
		local v
		local discountInformation

		if rentalDays and item.timedOptions then
			local found = false
			for _, timedOption in ipairs(item.timedOptions) do
				if timedOption.days == rentalDays then
					v = timedOption.price or 0
					discountInformation = timedOption.discountInformation
					found = true
					break
				end
			end
			if not found then
				v = item.priceInRobux or 0
				discountInformation = item.discountInformation
			end
		else
			v = item.priceInRobux or 0
			discountInformation = item.discountInformation
		end

		priceInRobux += v

		local originalPrice = discountInformation and discountInformation.originalPrice or v

		local flag3 = originalPrice <= FIntBlackbirdUpsellMinPriceForDiscountInclusive
			or FIntBlackbirdUpsellMaxPriceForDiscountInclusive ~= 0
				and originalPrice >= FIntBlackbirdUpsellMaxPriceForDiscountInclusive

		if discountInformation and not flag3 then
			flag = true
		else
			flag2 = true
		end

		if discountInformation then
			userBasePriceInRobux += discountInformation.originalPrice or v
			for _, discount in ipairs(discountInformation.discounts or {}) do
				local discountCampaign = discount.discountCampaign
				if discountCampaign then
					amountInRobuxes[discountCampaign] = (amountInRobuxes[discountCampaign] or 0)
						+ (discount.robuxDiscountAmount or 0)
					if
						FFlagPurchasePromptFetchCartPricingForLooks
						and localizedDiscountAttributionsByDiscountCampaign[discountCampaign] == nil
					then
						local localizedDiscountAttribution = discount.localizedDiscountAttribution
						if localizedDiscountAttribution ~= "" then
							localizedDiscountAttributionsByDiscountCampaign[discountCampaign] = localizedDiscountAttribution
						end
					end
				end
			end
		else
			userBasePriceInRobux += v
		end
	end

	local v = FFlagHideLookDiscountPercentWithIneligibleItems and flag and flag2
	local priceDiscountDetails = {}
	if userBasePriceInRobux > 0 then
		for kind, amountInRobux in pairs(amountInRobuxes) do
			if amountInRobux > 0 then
				table.insert(priceDiscountDetails, {
					Type = kind,
					AmountInRobux = amountInRobux,
					Percent = if v then 0 else math.round(amountInRobux / userBasePriceInRobux * 100),
					LocalizedDiscountAttribution = if FFlagPurchasePromptFetchCartPricingForLooks
						then localizedDiscountAttributionsByDiscountCampaign[kind]
						else nil,
				})
			end
		end
	end

	local looks = {
		PriceInRobux = priceInRobux,
		UserBasePriceInRobux = userBasePriceInRobux,
		PriceDiscountDetails = priceDiscountDetails,
		IsForSale = true,
		Name = "Looks",
	}
	if FFlagPurchasePromptFetchCartPricingForLooks then
		if #collectibleItemIds > 0 then
			looks.CollectibleItemIds = collectibleItemIds
			looks.CollectibleItemId = collectibleItemIds[1]
		end
		if #cartPricingRequestedItems > 0 then
			looks.CartPricingRequestedItems = cartPricingRequestedItems
		end
	end
	return looks
end

return handleLooksProductInfoResult