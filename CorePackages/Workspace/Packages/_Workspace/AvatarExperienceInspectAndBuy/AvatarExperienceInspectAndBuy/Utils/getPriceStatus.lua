local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local AXCommon = require(parent.AXCommon)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local ItemRestrictions = AXCommon.Enums.ItemRestrictions
local SalesLocationType = AXCommon.Enums.SalesLocationType
local NoPriceStatus = AXCommon.Enums.NoPriceStatus
local FFlagAXPurchaseFromQuantityFirst = require(parent.AvatarExperienceFlags).FFlagAXPurchaseFromQuantityFirst

local Types = require(AvatarExperienceInspectAndBuy.Types)

local function getAvailableInExperienceOnly(p): boolean -- 2 equivalent calls inferred from this helper
	return p.saleLocationType == SalesLocationType.ExperiencesDevApiOnly
end

local function getHasLimitedAmount(p) -- 3 equivalent calls inferred from this helper
	local itemRestrictions = p.itemRestrictions
	local itemRestriction = itemRestrictions and itemRestrictions[ItemRestrictions.Limited]
	local itemRestriction2 = itemRestrictions and itemRestrictions[ItemRestrictions.LimitedUnique]
	local itemRestriction3 = itemRestrictions and itemRestrictions[ItemRestrictions.Collectible]
	return itemRestriction or itemRestriction2 or itemRestriction3
end

local function getUserHasReachedQuantityLimit(data): boolean -- 1 equivalent call inferred from this helper
	if not getHasLimitedAmount(data) and data.isOwned then -- inferred equivalent call
		return true
	end
	if not data.collectibleItemDetails or not data.collectibleItemDetails.quantityLimitPerUser then
		return false
	end
	return data.collectibleItemDetails.quantityLimitPerUser > 0
		and data.collectibleItemDetails.resellableCount >= data.collectibleItemDetails.quantityLimitPerUser
end

local function getOriginalStockAvailable(p) -- 9 equivalent calls inferred from this helper
	local hasLimitedAmount = getHasLimitedAmount(p) -- inferred equivalent call

	local originalStockAvailable = hasLimitedAmount
		and p.collectibleItemDetails
		and p.collectibleItemDetails.unitsAvailableForConsumption
		and p.collectibleItemDetails.unitsAvailableForConsumption > 0
	return originalStockAvailable or not hasLimitedAmount
end

local function gethasReachedQuantityLimitOfLimitedItem(data)
	if not getHasLimitedAmount(data) then -- inferred equivalent call
		return false
	end
	if not data.collectibleItemDetails then
		return false
	end

	local isOwned = data.isOwned == true
	local flag = false
	if data.collectibleItemDetails.quantityLimitPerUser and data.collectibleItemDetails.resellableCount then
		flag = data.collectibleItemDetails.quantityLimitPerUser > 0
			and data.collectibleItemDetails.resellableCount >= data.collectibleItemDetails.quantityLimitPerUser
	end

	local hasResellers = data.collectibleItemDetails.hasResellers or false
	local v = not getOriginalStockAvailable(data) or flag or data.isOffSale == true -- inferred equivalent call

	return isOwned and v and not hasResellers
end

local function getIsFree(data): boolean -- 1 equivalent call inferred from this helper
	if data.isOffSale then
		return false
	end
	local flag = not getAvailableInExperienceOnly(data) -- inferred equivalent call
	return data.noPriceStatus == NoPriceStatus.Free
		or flag and data.priceInRobux == 0
		or data.catalogPriceStatus == "Free"
end

local function getIsExperienceOnly(data) -- 1 equivalent call inferred from this helper
	if data.isOffSale then
		return false
	end
	local isExperiencesDevApiOnly = data.saleLocationType == SalesLocationType.ExperiencesDevApiOnly
		or data.saleLocationType == SalesLocationType.MyExperiencesOnly
		or data.saleLocationType == SalesLocationType.ExperiencesById
	local originalStockAvailable = getOriginalStockAvailable(data) -- inferred equivalent call

	return isExperiencesDevApiOnly and originalStockAvailable
		or not FFlagAXPurchaseFromQuantityFirst and data.noPriceStatus == NoPriceStatus.InExperience
end

local function getIsPurchaseFromResale(data, flag: boolean?)
	if not data.collectibleItemDetails or not data.collectibleItemDetails.hasResellers then
		return false
	end

	if FFlagAXPurchaseFromQuantityFirst and flag then
		local originalStockAvailable = getOriginalStockAvailable(data) -- inferred equivalent call
		return not originalStockAvailable
	end
	local isExperiencesDevApiOnly = data.saleLocationType == SalesLocationType.ExperiencesDevApiOnly
		or data.saleLocationType == SalesLocationType.MyExperiencesOnly
		or data.saleLocationType == SalesLocationType.ExperiencesById

	if flag and isExperiencesDevApiOnly then
		local originalStockAvailable = getOriginalStockAvailable(data) -- inferred equivalent call
		return not originalStockAvailable
	end

	if
		data.collectibleItemDetails
		and data.collectibleItemDetails.lowestResalePrice ~= nil
		and data.saleLocationType == SalesLocationType.ShopOnly
	then
		return true
	end

	local v
	if
		data.priceInRobux
		and data.collectibleItemDetails
		and data.collectibleItemDetails.lowestResalePrice
		and data.catalogPriceStatus ~= "Free"
	then
		v = data.collectibleItemDetails.lowestResalePrice < data.priceInRobux
	else
		v = data.collectibleItemDetails and data.collectibleItemDetails.lowestResalePrice ~= nil
	end
	local flag2 = not getOriginalStockAvailable(data) or data.isOffSale == true -- inferred equivalent call
	if flag then
		return (v or flag2)
			and (getOriginalStockAvailable(data) and data.isOffSale == true or not getOriginalStockAvailable(data)) -- inferred equivalent call
	end
	return v or flag2
end

local function getIsSoldOut(data): boolean -- 1 equivalent call inferred from this helper
	local originalStockAvailable = getOriginalStockAvailable(data) -- inferred equivalent call
	local hasResellers = data.collectibleItemDetails and data.collectibleItemDetails.hasResellers
	return not originalStockAvailable and not hasResellers
end

local function getIsOwned(data) -- 1 equivalent call inferred from this helper
	local isOwned = data.isOwned
	local userHasReachedQuantityLimit = getUserHasReachedQuantityLimit(data) -- inferred equivalent call

	local hasResellers = data.collectibleItemDetails and data.collectibleItemDetails.hasResellers
	local v = not getOriginalStockAvailable(data) or userHasReachedQuantityLimit or data.isOffSale -- inferred equivalent call
	return isOwned and v and not hasResellers
end

local function getIsPurchasableFromRoblox(data): boolean -- 1 equivalent call inferred from this helper
	if data.isOffSale or data.noPriceStatus == NoPriceStatus.OffSale then
		return false
	end
	return not getAvailableInExperienceOnly(data) -- inferred equivalent call
end

local function getIsOffSale(data) -- 1 equivalent call inferred from this helper
	return data.isOffSale or data.noPriceStatus == NoPriceStatus.OffSale
end

local function getIsShopOnly(data): boolean -- 1 equivalent call inferred from this helper
	return data.saleLocationType == SalesLocationType.ShopOnly
end

local function getPriceStatus(data, flag: boolean?)
	if not data then
		return PriceStatus.Unavailable
	elseif gethasReachedQuantityLimitOfLimitedItem(data) then
		return PriceStatus.QuantityLimitReached
	elseif getIsOwned(data) then -- inferred equivalent call
		return PriceStatus.Owned
	elseif getIsSoldOut(data) then -- inferred equivalent call
		return PriceStatus.SoldOut
	elseif getIsPurchaseFromResale(data, flag) then
		return PriceStatus.PurchaseFromResale
	elseif getIsExperienceOnly(data) then -- inferred equivalent call
		return PriceStatus.InExperienceOnly
	elseif getIsShopOnly(data) then -- inferred equivalent call
		return PriceStatus.Unavailable
	elseif getIsFree(data) then -- inferred equivalent call
		return PriceStatus.Free
	elseif getIsPurchasableFromRoblox(data) then -- inferred equivalent call
		return PriceStatus.PurchaseFromRoblox
	elseif getIsOffSale(data) then -- inferred equivalent call
		return PriceStatus.OffSale
	end
	return PriceStatus.Unavailable
end

return getPriceStatus