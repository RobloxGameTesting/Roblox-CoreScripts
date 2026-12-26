local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local AvatarExperienceInspectAndBuy = require(parent.AvatarExperienceInspectAndBuy)
local Foundation = require(parent.Foundation)
local Types = require(ProfilePlatform.Common.Types)
local InspectAvatarUtils = require(script.Parent.Parent.InspectAvatarUtils)
local CalloutScoring = require(script.Parent.CalloutScoring)

local getPriceLineContent = AvatarExperienceInspectAndBuy.Utils.getPriceLineContent
local isItemPurchasable = InspectAvatarUtils.isItemPurchasable
local getPriceStatus = InspectAvatarUtils.getPriceStatus
local PriceStatusEnum = InspectAvatarUtils.PriceStatusEnum

local CalloutItemInfo = {}

function CalloutItemInfo.getStatusKind(p): string
	local priceStatus = getPriceStatus(p)
	if p.isOwned or priceStatus == PriceStatusEnum.Owned then
		return "owned"
	elseif not isItemPurchasable(p) then
		return "unavailable"
	elseif priceStatus == PriceStatusEnum.PurchaseFromResale then
		return "resale"
	end
	return "purchasable"
end

function CalloutItemInfo.getCurrentPriceLine(p, p2, p3)
	local priceLineContent = getPriceLineContent(p, p2, p3, { isShopContext = true })
	if not priceLineContent then
		return nil
	end
	for i = #priceLineContent, 1, -1 do
		local entry = priceLineContent[i]
		if not entry.strikethrough then
			if entry.type == "price" then
				return { type = "price", price = entry.price, colorStyle = entry.colorStyle }
			elseif entry.type == "text" then
				return { type = "text", text = entry.text, colorStyle = entry.colorStyle }
			end
		end
	end
	return nil
end

return CalloutItemInfo