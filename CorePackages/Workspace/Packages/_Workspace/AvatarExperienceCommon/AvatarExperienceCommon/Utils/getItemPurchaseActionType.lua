local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")

local parent = AvatarExperienceCommon.Parent

local ItemPurchaseActionTypeEnum = require(AvatarExperienceCommon.Enums.ItemPurchaseActionTypeEnum)
local SalesLocationType = require(AvatarExperienceCommon.Enums.SalesLocationType)
local ItemRestrictions = require(AvatarExperienceCommon.Enums.ItemRestrictions)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDurablesForMIS = AvatarExperienceFlags.FFlagAXDurablesForMIS

local function getExperienceCount(p) -- 1 equivalent call inferred from this helper
	local experiences = if p then p.experiences or {} else {}
	return #experiences
end

local function getAvailableInExperienceOnly(p): boolean -- 2 equivalent calls inferred from this helper
	return p.saleLocationType == SalesLocationType.ExperiencesDevApiOnly
end

local function getHasLimitedAmount(p) -- 2 equivalent calls inferred from this helper
	local itemRestrictions = p.itemRestrictions
	local itemRestriction = itemRestrictions and itemRestrictions[ItemRestrictions.Limited]
	local itemRestriction2 = itemRestrictions and itemRestrictions[ItemRestrictions.LimitedUnique]
	local itemRestriction3 = itemRestrictions and itemRestrictions[ItemRestrictions.Collectible]
	return itemRestriction or itemRestriction2 or itemRestriction3
end

local function getUserHasReachedQuantityLimit(data, userId, p: number): boolean -- 1 equivalent call inferred from this helper
	if not getHasLimitedAmount(data) and data.isOwned then -- inferred equivalent call
		return true
	end
	if not userId or not userId.quantityLimitPerUser then
		return false
	end

	if userId then
		return userId.quantityLimitPerUser > 0 and userId.quantityLimitPerUser <= p
	end
	return false
end

local function getOriginalStockAvailable(p) -- 4 equivalent calls inferred from this helper
	local hasLimitedAmount = getHasLimitedAmount(p) -- inferred equivalent call

	local originalStockAvailable = hasLimitedAmount and p.numberRobloxHasAvailable and p.numberRobloxHasAvailable > 0
	return originalStockAvailable or not hasLimitedAmount
end

local function getButtonTypeIsPurchaseFromResale(data, flag: boolean): boolean -- 1 equivalent call inferred from this helper
	if not flag or not data.hasResellers then
		return false
	end
	local v
	if data.priceInRobux and data.lowestResalePrice then
		v = data.lowestResalePrice < data.priceInRobux
	else
		v = data.lowestResalePrice ~= nil
	end
	local isExperiencesDevApiOnly = data.saleLocationType == SalesLocationType.ExperiencesDevApiOnly
	local v2 = not getOriginalStockAvailable(data) or data.isOffSale == true or isExperiencesDevApiOnly -- inferred equivalent call

	return v or v2
end

local function getButtonTypeIsFree(data): boolean -- 1 equivalent call inferred from this helper
	if data.isOffSale then
		return false
	end
	return not getAvailableInExperienceOnly(data) and data.priceInRobux == 0 -- inferred equivalent call
end

local function getButtonTypeIsExperienceLink(data, p) -- 1 equivalent call inferred from this helper
	if data.isOffSale then
		return false
	end
	local isExperiencesDevApiOnly = data.saleLocationType == SalesLocationType.ExperiencesDevApiOnly
	local originalStockAvailable = getOriginalStockAvailable(data) -- inferred equivalent call

	local flag = getExperienceCount(p) > 0 -- inferred equivalent call
	return isExperiencesDevApiOnly and flag and originalStockAvailable
end

local function getButtonTypeIsSoldOut(data, flag: boolean): boolean -- 1 equivalent call inferred from this helper
	local originalStockAvailable = getOriginalStockAvailable(data) -- inferred equivalent call
	local hasResellers = flag and data.hasResellers
	return not originalStockAvailable and not hasResellers
end

local function getButtonTypeIsCustomizeLink(data, p, p2: number, flag: boolean) -- 1 equivalent call inferred from this helper
	local v = if FFlagAXDurablesForMIS then data.isOwned and not data.expirationTime else data.isOwned
	local userHasReachedQuantityLimit = getUserHasReachedQuantityLimit(data, p, p2) -- inferred equivalent call
	local hasResellers = flag and data.hasResellers
	local v2 = not getOriginalStockAvailable(data) or userHasReachedQuantityLimit or data.isOffSale -- inferred equivalent call

	return v and v2 and not hasResellers
end

local function getButtonTypeIsPurchasableFromRoblox(data): boolean -- 1 equivalent call inferred from this helper
	if data.isOffSale then
		return false
	end
	return not getAvailableInExperienceOnly(data) -- inferred equivalent call
end

local function getButtonTypeIsQuantityLimitExceeded(_, p, p2: number): boolean -- 1 equivalent call inferred from this helper
	if p == nil or p.quantityLimitPerUser == nil then
		return false
	end
	return p.quantityLimitPerUser > 0 and p.quantityLimitPerUser <= p2
end

local function getItemPurchaseActionType(data, p, p2: number, flag: boolean)
	if not data then
		return ItemPurchaseActionTypeEnum.Disabled
	elseif getButtonTypeIsQuantityLimitExceeded(nil, p, p2) then -- inferred equivalent call
		return ItemPurchaseActionTypeEnum.QuantityLimitExceeded
	elseif getButtonTypeIsCustomizeLink(data, p, p2, flag) then -- inferred equivalent call
		return ItemPurchaseActionTypeEnum.CustomizeLink
	elseif getButtonTypeIsSoldOut(data, flag) then -- inferred equivalent call
		return ItemPurchaseActionTypeEnum.SoldOut
	elseif getButtonTypeIsPurchaseFromResale(data, flag) then -- inferred equivalent call
		return ItemPurchaseActionTypeEnum.PurchaseFromResale
	elseif getButtonTypeIsExperienceLink(data, p) then -- inferred equivalent call
		return ItemPurchaseActionTypeEnum.ExperienceLink
	elseif getButtonTypeIsFree(data) then -- inferred equivalent call
		return ItemPurchaseActionTypeEnum.Free
	elseif getButtonTypeIsPurchasableFromRoblox(data) then -- inferred equivalent call
		return ItemPurchaseActionTypeEnum.PurchaseFromRoblox
	end
	return ItemPurchaseActionTypeEnum.Disabled
end

return getItemPurchaseActionType