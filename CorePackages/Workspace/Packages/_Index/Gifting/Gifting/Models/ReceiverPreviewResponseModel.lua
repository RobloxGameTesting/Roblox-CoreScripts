local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local t = require(parent.t)

local GiftModelUtils = require(Gifting.Models.GiftModelUtils)
local Types = require(Gifting.Types)

local interface = t.interface({
	giftId = GiftModelUtils.nonEmptyString,
	acceptGiftRequest = t.any,
	rejectGiftRequest = t.any,
})

local function formatReceiverPreviewItem(options)
	local tbl, v = t.table(options)
	if not tbl then
		return nil, `item: {v}`
	end

	local formattedItem, v2 = GiftModelUtils.formatItem(options.item)
	if formattedItem == nil then
		return nil, v2
	end

	return {
		item = formattedItem,
		name = options.name or "",
		thumbnailUrl = options.thumbnailUrl or "",
	}
end

local ReceiverPreviewResponseModel = {}

function ReceiverPreviewResponseModel.format(self)
	local success, result = interface(self)
	if not success then
		return nil, result
	end

	local sender, v = GiftModelUtils.formatGiftSenderInfo(self.sender)
	if sender == nil then
		return nil, v
	end

	local items, v2 = GiftModelUtils.formatList("items", self.items, formatReceiverPreviewItem)
	if items == nil then
		return nil, v2
	end

	local userRelationshipDetail, v3 = GiftModelUtils.formatUserRelationshipDetail(self.userRelationshipDetail)
	if userRelationshipDetail == nil then
		return nil, v3
	end

	return {
		giftId = self.giftId,
		sender = sender,
		items = items,
		userRelationshipDetail = userRelationshipDetail,
		acceptGiftRequest = self.acceptGiftRequest,
		rejectGiftRequest = self.rejectGiftRequest,
	}
end

return ReceiverPreviewResponseModel