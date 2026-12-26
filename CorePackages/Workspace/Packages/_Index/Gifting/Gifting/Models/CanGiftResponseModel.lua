local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local t = require(parent.t)

local GiftEligibility = require(Gifting.Enums.GiftEligibility)
local RequiredAction = require(Gifting.Enums.RequiredAction)
local GiftModelUtils = require(Gifting.Models.GiftModelUtils)
local Types = require(Gifting.Types)

local interface = t.interface({ isGiftable = t.boolean })

local function formatItemGiftability(p)
	local success, result = interface(p)
	if not success then
		return nil, `item giftability: {result}`
	end

	local formattedItem, v = GiftModelUtils.formatItem(p.item)
	if formattedItem == nil then
		return nil, v
	end

	return {
		item = formattedItem,
		isGiftable = p.isGiftable,
	}
end

local CanGiftResponseModel = {}

function CanGiftResponseModel.format(self)
	local giftEligibility = GiftEligibility.fromValue(self.eligibility)
	if giftEligibility == nil then
		return nil, GiftModelUtils.invalidField("eligibility", self.eligibility)
	end

	local requiredAction = RequiredAction.fromValues(self.requiredActions or {})
	if requiredAction == nil then
		return nil, GiftModelUtils.invalidField("requiredActions", self.requiredActions)
	end

	local items, v = GiftModelUtils.formatList("items", self.items or {}, formatItemGiftability)
	if items == nil then
		return nil, v
	end

	return {
		eligibility = giftEligibility,
		requiredActions = requiredAction,
		items = items,
	}
end

return CanGiftResponseModel