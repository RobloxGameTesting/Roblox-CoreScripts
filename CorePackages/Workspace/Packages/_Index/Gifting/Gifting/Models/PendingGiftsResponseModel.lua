local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local t = require(parent.t)

local GiftModelUtils = require(Gifting.Models.GiftModelUtils)
local Types = require(Gifting.Types)

local interface = t.interface({ giftId = GiftModelUtils.nonEmptyString })

local function formatPendingGiftItem(value)
	local tbl, v = t.table(value)
	if not tbl then
		return nil, `item: {v}`
	end

	local formattedItem, v2 = GiftModelUtils.formatItem(value.item)
	if formattedItem == nil then
		return nil, v2
	end

	return {
		item = formattedItem,
		thumbnailUrl = value.thumbnailUrl or "",
	}
end

local function formatPendingGift(data)
	local success, result = interface(data)
	if not success then
		return nil, `gift: {result}`
	end

	local sender, v = GiftModelUtils.formatGiftSenderInfo(data.sender)
	if sender == nil then
		return nil, v
	end

	local items, v2 = GiftModelUtils.formatList("items", data.items, formatPendingGiftItem)
	if items == nil then
		return nil, v2
	end

	return {
		giftId = data.giftId,
		sender = sender,
		items = items,
	}
end

local PendingGiftsResponseModel = {}

function PendingGiftsResponseModel.format(self)
	local gifts, v = GiftModelUtils.formatList("gifts", self.gifts or {}, formatPendingGift)
	if gifts == nil then
		return nil, v
	end

	return {
		gifts = gifts,
		nextCursor = self.nextCursor,
	}
end

return PendingGiftsResponseModel