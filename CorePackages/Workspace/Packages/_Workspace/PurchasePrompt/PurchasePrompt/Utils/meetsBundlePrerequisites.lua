local Package = script.Parent.Parent
local Players = game:GetService("Players")

local Constants = require(Package.Misc.Constants)
local PurchaseError = require(Package.Enums.PurchaseError)

local SaleLocationType = Constants.SaleLocationType

local function isSoldInUniverse(saleLocation, universeId: number): boolean
	if type(saleLocation) ~= "table" then
		return true
	end

	local saleLocationType = saleLocation.saleLocationType
	if saleLocationType == SaleLocationType.ShopOnly then
		return false
	end

	if
		saleLocationType == SaleLocationType.ExperiencesById
		or saleLocationType == SaleLocationType.ShopAndExperiencesById
	then
		local universeIds = saleLocation.universeIds
		return type(universeIds) ~= "table" or table.find(universeIds, universeId) ~= nil
	end

	if saleLocationType == SaleLocationType.ExperiencesDevApiOnly then
		local universeIds = saleLocation.universeIds
		return type(universeIds) ~= "table" or #universeIds == 0 or table.find(universeIds, universeId) ~= nil
	end

	return true
end

local function meetsBundlePrerequisites(data, p, p2: number?, flag, p3)
	local collectibleItemDetail = data.collectibleItemDetail

	local v = collectibleItemDetail
		and collectibleItemDetail.collectibleItemId ~= nil
		and collectibleItemDetail.collectibleItemId ~= ""

	local isLimited = collectibleItemDetail
		and collectibleItemDetail.collectibleItemType ~= nil
		and collectibleItemDetail.collectibleItemType == "Limited"

	if v then
		if not isLimited and flag then
			return false, PurchaseError.AlreadyOwn
		end
	elseif flag then
		return false, PurchaseError.AlreadyOwn
	end

	local sale
	if v then
		sale = collectibleItemDetail.saleStatus == "OnSale"
	else
		sale = data.product and data.product.isForSale
	end

	local v2 = v
		and collectibleItemDetail.lowestAvailableResaleProductId ~= nil
		and collectibleItemDetail.lowestAvailableResaleProductId ~= ""

	if not sale and not v2 then
		return false, PurchaseError.NotForSale
	end

	local universeId = if p3 then p3.universeId else nil
	if universeId ~= nil and v and not v2 and not isSoldInUniverse(collectibleItemDetail.saleLocation, universeId) then
		return false, PurchaseError.NotForSaleHere
	end

	if p2 ~= nil and p.robux ~= nil and p.robux < p2 then
		return false, PurchaseError.NotEnoughRobux
	end

	if data.itemRestrictions ~= nil then
		for _, itemRestriction in data.itemRestrictions do
			if itemRestriction == "ThirteenPlus" then
				if not Players.LocalPlayer:GetUnder13() then
					break
				end
				return false, PurchaseError.Under13
			end
		end
	end

	return true, nil
end

return meetsBundlePrerequisites