local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local AXCommon = require(parent.AXCommon)
local Foundation = require(parent.Foundation)
local PriceStatus = require(AvatarExperienceInspectAndBuy.Enums.PriceStatus)
local getPriceStatus = require(AvatarExperienceInspectAndBuy.Utils.getPriceStatus)
local Types = require(AvatarExperienceInspectAndBuy.Types)
local FFlagSocialEnableProfileInspectAndBuy = require(parent.SharedFlags).FFlagSocialEnableProfileInspectAndBuy
local FFlagAXIaBDiscountPriceLine = require(parent.AvatarExperienceFlags).FFlagAXIaBDiscountPriceLine
local FFlagAXIaBEnableShopContext = require(parent.AvatarExperienceFlags).FFlagAXIaBEnableShopContext

local v = FFlagSocialEnableProfileInspectAndBuy or FFlagAXIaBEnableShopContext

local getPriceStatusInShop = if v then require(AvatarExperienceInspectAndBuy.Utils.getPriceStatusInShop) else nil

local function getPriceLineContent(data, p, texts, p2)
	local priceLineContent = {}

	local key

	if v and p2 and p2.isShopContext then
		assert(
			not p2.disableResaleWhenStockIsAvailable,
			"disableResaleWhenStockIsAvailable is not applicable when isShopContext is true"
		)

		key = getPriceStatusInShop(data)
	else
		key = getPriceStatus(data, true)
	end

	local v2
	if FFlagAXIaBDiscountPriceLine and data.discountInformation then
		local discountInformation = data.discountInformation
		if discountInformation.totalDiscountAmount and discountInformation.totalDiscountAmount > 0 then
			v2 = discountInformation
		end
	end

	local dict = {}
	dict[PriceStatus.Owned] = {
		{
			type = "text",
			text = texts[PriceStatus.Owned],
		},
	}
	dict[PriceStatus.Free] = {
		{
			type = "text",
			text = texts[PriceStatus.Free],
		},
	}
	dict[PriceStatus.QuantityLimitReached] = {
		{
			type = "text",
			colorStyle = p.Color.System.Warning,
			text = texts[PriceStatus.QuantityLimitReached],
		},
	}
	dict[PriceStatus.InExperienceOnly] = {
		{
			type = "text",
			text = texts[PriceStatus.InExperienceOnly],
			colorStyle = p.Color.System.Warning,
		},
	}
	dict[PriceStatus.PurchaseFromRoblox] = if v2
		then {
			{
				type = "price",
				price = v2.originalPrice,
				strikethrough = true,
				isOriginalPrice = true,
			},
			{ type = "price", price = data.priceInRobux },
		}
		else {
			{
				type = "price",
				price = data.priceInRobux,
			},
		}
	local purchaseFromResale = PriceStatus.PurchaseFromResale
	local v3

	if data.isOffSale then
		v3 = {
			{
				type = "price",
				price = if data.collectibleItemDetails then data.collectibleItemDetails.lowestResalePrice else 0,
			},
		}
	else
		v3 = {
			{ type = "price", price = data.priceInRobux, strikethrough = true },
			{
				type = "price",
				price = if data.collectibleItemDetails then data.collectibleItemDetails.lowestResalePrice else 0,

				colorStyle = p.Color.System.Warning,
			},
		}
	end

	dict[purchaseFromResale] = v3

	dict[PriceStatus.SoldOut] = {
		{
			type = "text",
			text = texts[PriceStatus.SoldOut],
			colorStyle = p.Color.System.Warning,
		},
	}
	dict[PriceStatus.OffSale] = {
		{
			type = "text",
			text = texts[PriceStatus.OffSale],
			colorStyle = p.Color.System.Warning,
		},
	}
	dict[PriceStatus.Unavailable] = {
		{
			type = "text",
			text = texts[PriceStatus.Unavailable],
			colorStyle = p.Color.System.Warning,
		},
	}

	if dict[key] then
		priceLineContent = dict[key]
	end

	return priceLineContent
end

return getPriceLineContent