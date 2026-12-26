local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local Signals = require(parent.Signals)
local tutils = require(parent.tutils)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local PurchaseItemsErrorStatusMap = require(AvatarExperienceCatalog.Enums.PurchaseItemsErrorStatusMap)
local Cryo = require(parent.Cryo)
local SharedFlags = require(parent.SharedFlags)
local itemTileEnums = require(parent.UIBlox).Tile.ItemTileEnums

local getTryOnItemReducerKey = AvatarExperienceCommon.Utils.getTryOnItemReducerKey
local Constants = AvatarExperienceCommon.Constants

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS
local FFlagAXMISWithBlackbird = SharedFlags.FFlagAXMISWithBlackbird
local FFlagAXMISSmallUIChanges = AvatarExperienceFlags.FFlagAXMISSmallUIChanges
local FFlagAXMISWithOffers = AvatarExperienceFlags.FFlagAXMISWithOffers
local FFlagAXGifting = AvatarExperienceFlags.FFlagAXGifting

local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local getItemPurchaseActionType = AvatarExperienceCommon.Utils.getItemPurchaseActionType
local ItemPurchaseActionTypeEnum = AvatarExperienceCommon.Enums.ItemPurchaseActionTypeEnum

local function getItemRestrictionFromItemData(itemData): string? -- 1 equivalent call inferred from this helper
	local tileRestrictionsMap = if itemData then itemData.tileRestrictionsMap else nil
	if tileRestrictionsMap then
		if tileRestrictionsMap[itemTileEnums.Restriction.Limited] then
			return "Limited"
		end

		if
			tileRestrictionsMap[itemTileEnums.Restriction.LimitedUnique]
			or tileRestrictionsMap[itemTileEnums.Restriction.Collectible]
		then
			return "Collectible"
		end
	end
	return nil
end

local _ = {
	UNKNOWN = "UNKNOWN",
	PENDING = "PENDING",
	RESERVED = "RESERVED",
	SUCCEEDED = "SUCCEEDED",
	FAILED = "FAILED",
}

local function getItemCartData(data, flag: boolean?)
	if data.itemId == Constants.AVATAR_BLOCKY_DEFAULT_BUNDLE_ID then
		return {
			itemId = data.itemId,
			collectibleItemId = FFlagAXMISWithOffers and "n/a" or nil,
			itemType = data.itemType,
			itemSubType = "1",
			ordering = data.ordering,
			creatorName = if FFlagAXMISSmallUIChanges then nil else "Roblox",
			creatorVerified = if FFlagAXMISSmallUIChanges then nil else true,
			collectibleProductId = data.itemId,
			status = PurchaseItemsErrorStatusMap.ALREADY_OWNED,
			priceInRobux = 0,
			name = "Default Body",
			isOwned = true,
		}
	end

	local itemData = data.itemData
	local collectibleItemId = data.collectibleItemId
	local collectibleItemInfo = data.collectibleItemInfo
	local resellableInstances = data.resellableInstances

	local fieldCount = if resellableInstances then tutils.fieldCount(resellableInstances) else 0
	local itemPurchaseActionType = getItemPurchaseActionType(
		itemData,
		collectibleItemInfo,
		fieldCount,
		not (flag and collectibleItemId)
	)

	local isPurchaseFromResale = itemPurchaseActionType == ItemPurchaseActionTypeEnum.PurchaseFromResale
	local priceInRobux = if isPurchaseFromResale then itemData.lowestResalePrice else itemData.priceInRobux

	local productId
	if collectibleItemInfo then
		productId = if isPurchaseFromResale
			then collectibleItemInfo.lowestAvailableResaleProductId
			else collectibleItemInfo.collectibleProductId
	end

	local kind
	if data.itemType == Enum.AvatarItemType.Asset.Name then
		kind = itemData.assetType
	else
		kind = itemData.bundleType
	end
	local creator = itemData.creator or {}
	local name = creator.name
	local hasVerifiedBadge = creator.hasVerifiedBadge
	local itemDataName = itemData.name

	local status
	if itemPurchaseActionType == ItemPurchaseActionTypeEnum.SoldOut then
		status = PurchaseItemsErrorStatusMap.SOLD_OUT
	elseif itemPurchaseActionType == ItemPurchaseActionTypeEnum.CustomizeLink then
		status = PurchaseItemsErrorStatusMap.ALREADY_OWNED
	elseif itemPurchaseActionType == ItemPurchaseActionTypeEnum.ExperienceLink then
		status = PurchaseItemsErrorStatusMap.EXPERIENCE_LINK
	elseif itemPurchaseActionType == ItemPurchaseActionTypeEnum.Disabled then
		status = PurchaseItemsErrorStatusMap.NOT_FOR_SALE
	elseif itemPurchaseActionType == ItemPurchaseActionTypeEnum.QuantityLimitExceeded then
		status = PurchaseItemsErrorStatusMap.QUANTITY_LIMIT_EXCEEDED
	end

	local days
	if FFlagAXDurablesForMIS and itemData.timedOptions then
		if data.selectedTimedOptionIndex ~= nil then
			local timedOption = itemData.timedOptions[data.selectedTimedOptionIndex]
			if timedOption then
				days = timedOption.days
				priceInRobux = timedOption.price
			end
		else
			for _, timedOption in itemData.timedOptions do
				if timedOption.selected then
					days = timedOption.days
					priceInRobux = timedOption.price
					break
				end
			end
		end
	end

	return {
		itemId = data.itemId,
		itemType = data.itemType,
		expirationTime = itemData.expirationTime,
		isOwned = itemData.isOwned,
		discountInformation = itemData.discountInformation,
		itemSubType = kind,
		itemRestriction = getItemRestrictionFromItemData(itemData), -- inferred equivalent call
		ordering = data.ordering,
		creatorName = if FFlagAXMISSmallUIChanges then nil else name,
		creatorVerified = if FFlagAXMISSmallUIChanges then nil else hasVerifiedBadge,
		collectibleProductId = productId,
		collectibleItemId = if FFlagAXMISWithOffers or FFlagAXGifting then collectibleItemId else nil,
		status = status,
		priceInRobux = priceInRobux,
		name = itemDataName,
		timedOptions = if FFlagAXDurablesForMIS then itemData.timedOptions else nil,
		selectedTimedOptionDays = if FFlagAXDurablesForMIS then days else nil,
		selectedTimedOptionIndexInReducer = if FFlagAXDurablesForMIS then data.selectedTimedOptionIndex else nil,
	}
end

local function areCartItemsDifferent(dict, items): boolean -- 1 equivalent call inferred from this helper
	if tutils.fieldCount(dict) ~= tutils.fieldCount(items) then
		return true
	end

	for k, _ in items do
		if dict[k] == nil then
			return true
		end
	end
	return false
end

local function createAXShoppingCartStore()
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal(0)
	local signal3, fn3
	if FFlagAXMISWithBlackbird then
		signal3, fn3 = createSignal({})
	end

	local computed = createComputed(function(p)
		return signal2(p)
	end)

	local computed2 = if FFlagAXMISWithBlackbird
		then createComputed(function(p)
			return signal3(p)
		end)
		else nil

	local computed3 = createComputed(function(p)
		local result = signal(p)
		local result2 = {}

		for _, v in result do
			table.insert(result2, v)
		end

		table.sort(result2, function(a, b): boolean
			if
				a.status == PurchaseItemsErrorStatusMap.ALREADY_OWNED
				and b.status ~= PurchaseItemsErrorStatusMap.ALREADY_OWNED
			then
				return false
			end
			if
				b.status == PurchaseItemsErrorStatusMap.ALREADY_OWNED
				and a.status ~= PurchaseItemsErrorStatusMap.ALREADY_OWNED
			then
				return true
			end
			return a.ordering > b.ordering
		end)

		return result2
	end, tutils.deepEqual)

	local computed4 = createComputed(function(p): boolean
		local result = signal(p)
		local count = 0
		for _, v in result do
			if v.status == PurchaseItemsErrorStatusMap.ALREADY_OWNED then
				count += 1
			end

			if
				v.status ~= nil
				and v.status ~= PurchaseItemsErrorStatusMap.ALREADY_OWNED
				and v.status ~= PurchaseItemsErrorStatusMap.PRICE_MISMATCH
			then
				return false
			end
		end

		return count ~= tutils.fieldCount(result)
	end)

	local computed5 = createComputed(function(p)
		local result = signal(p)
		local sum = 0

		for _, v in result do
			if v.status ~= PurchaseItemsErrorStatusMap.ALREADY_OWNED then
				sum += v.priceInRobux
			end
		end
		return sum
	end)

	local computed6 = createComputed(function(p)
		local result = signal(p)
		local sum = 0

		for _, v in result do
			if v.status ~= PurchaseItemsErrorStatusMap.ALREADY_OWNED then
				if v.discountInformation then
					if v.selectedTimedOptionDays ~= nil and v.timedOptions then
						local foundTimedOption

						for _, timedOption in v.timedOptions do
							if timedOption.days == v.selectedTimedOptionDays then
								foundTimedOption = timedOption
								break
							end
						end

						if foundTimedOption and foundTimedOption.discountInformation then
							sum += foundTimedOption.discountInformation.originalPrice
						elseif
							foundTimedOption
							and not foundTimedOption.discountInformation
							and foundTimedOption.days ~= 0
						then
							sum += foundTimedOption.price
						else
							sum += v.discountInformation.originalPrice
						end
					else
						sum += v.discountInformation.originalPrice
					end
				else
					sum += v.priceInRobux
				end
			end
		end
		return sum
	end)

	local function syncFromTryOns(items, flag: boolean?)
		local result = signal(false)
		local items2 = {}

		local discounts

		for _, item in items do
			local tryOnItemReducerKey = getTryOnItemReducerKey(item.itemId, item.itemType)
			local entry = result[tryOnItemReducerKey]
			local itemCartData = getItemCartData(item, flag)
			items2[tryOnItemReducerKey] = if entry then Cryo.Dictionary.join(entry, itemCartData) else itemCartData

			if FFlagAXMISWithBlackbird and item.itemData and item.itemData.discountInformation and not discounts then
				discounts = item.itemData.discountInformation.discounts
			end
		end

		if FFlagAXMISWithBlackbird and discounts then
			fn3(discounts)
		end

		if not tutils.deepEqual(result, items2) then
			fn(items2)
		end
		if areCartItemsDifferent(result, items2) then -- inferred equivalent call
			fn2(0)
		end
	end

	local function updateCartFromPurchaseResponse(player)
		local result = signal(false)
		local values = {}

		local boughtItems = {}
		local equippableItems = {}

		local needDataRefeshItems = {}
		local count = 0

		local lineItems = player.lineItems
		for k, v in result do
			local lineItem = lineItems[k]
			local flag = v.status == PurchaseItemsErrorStatusMap.ALREADY_OWNED

			if lineItem and lineItem.status ~= "SUCCEEDED" and not flag then
				local unknown = PurchaseItemsErrorStatusMap[lineItem.errorReason] or PurchaseItemsErrorStatusMap.UNKNOWN
				local priceMismatchMetadata

				if unknown == PurchaseItemsErrorStatusMap.PRICE_MISMATCH then
					priceMismatchMetadata = { oldPriceInRobux = v.priceInRobux }
					table.insert(needDataRefeshItems, v)
				end
				values[k] = Cryo.Dictionary.join(v, { status = unknown, priceMismatchMetadata = priceMismatchMetadata })
				count += 1
			else
				table.insert(equippableItems, v)
				if not flag then
					table.insert(boughtItems, v)
				end
			end
		end
		fn(values)
		fn2(count)

		return {
			boughtItems = boughtItems,
			equippableItems = equippableItems,
			needDataRefeshItems = needDataRefeshItems,
		}
	end

	local function updateItemPrice(p: string, p2: string, priceInRobux: number, selectedTimedOptionDays: number?)
		if not FFlagAXDurablesForMIS then
			return
		end

		local result = signal(false)
		local tryOnItemReducerKey = getTryOnItemReducerKey(p, p2)
		local entry = result[tryOnItemReducerKey]
		if
			entry
			and (entry.priceInRobux ~= priceInRobux or entry.selectedTimedOptionDays ~= selectedTimedOptionDays)
		then
			fn(Cryo.Dictionary.join(result, {
				[tryOnItemReducerKey] = Cryo.Dictionary.join(entry, {
					priceInRobux = priceInRobux,
					selectedTimedOptionDays =
						if selectedTimedOptionDays == nil then Cryo.None else selectedTimedOptionDays,
				}),
			}))
		end
	end

	return {
		getCanPurchase = computed4,
		getErroredItemCount = computed,
		getItems = computed3,
		getDiscounts = if FFlagAXMISWithBlackbird then computed2 else nil,
		getPurchasableItemsTotalPriceInRobux = computed5,
		getPurchasableItemsTotalOriginalPriceInRobux = computed6,
		syncFromTryOns = syncFromTryOns,
		updateCartFromPurchaseResponse = updateCartFromPurchaseResponse,
		updateItemPrice = if FFlagAXDurablesForMIS then updateItemPrice else nil,
	}
end

return createAXShoppingCartStore