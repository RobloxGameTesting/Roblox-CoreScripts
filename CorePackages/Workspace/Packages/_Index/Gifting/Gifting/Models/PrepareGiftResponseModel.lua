local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local t = require(parent.t)

local GiftModelUtils = require(Gifting.Models.GiftModelUtils)
local Types = require(Gifting.Types)

local interface = t.interface({ priceInRobux = t.number })

local interface2 = t.interface({
	robuxDiscountAmount = t.number,
	robuxDiscountPercentage = t.number,
})

local interface3 = t.interface({
	originalPrice = t.number,
	totalDiscountPercentage = t.number,
	totalDiscountAmount = t.number,
})

local interface4 = t.interface({ userId = t.number })

local interface5 = t.interface({
	remaining = t.number,
	granted = t.number,
	startTimeMs = t.number,
	endTimeMs = t.number,
})

local interface6 = t.interface({
	purchaseGiftRequest = t.any,
	totalPriceInRobux = t.number,
	senderRobuxBalance = t.number,
})

local function formatItemDetail(options)
	local success, result = interface(options)
	if not success then
		return nil, `item: {result}`
	end

	local formattedItem, v = GiftModelUtils.formatItem(options.item)
	if formattedItem == nil then
		return nil, v
	end

	return {
		item = formattedItem,
		name = options.name or "",
		thumbnailUrl = options.thumbnailUrl or "",
		priceInRobux = options.priceInRobux,
	}
end

local function formatDiscountDetail(options)
	local success, result = interface2(options)
	if not success then
		return nil, `discount: {result}`
	end

	return {
		robuxDiscountAmount = options.robuxDiscountAmount,
		robuxDiscountPercentage = options.robuxDiscountPercentage,
		discountCampaign = options.discountCampaign or "",
		localizedDiscountAttribution = options.localizedDiscountAttribution or "",
	}
end

local function formatDiscountInformation(discountInformation)
	local success, result = interface3(discountInformation)
	if not success then
		return nil, `discountInformation: {result}`
	end

	local discounts, v = GiftModelUtils.formatList(
		"discounts",
		discountInformation.discounts or {},
		formatDiscountDetail
	)
	if discounts == nil then
		return nil, v
	end

	return {
		originalPrice = discountInformation.originalPrice,
		totalDiscountPercentage = discountInformation.totalDiscountPercentage,
		totalDiscountAmount = discountInformation.totalDiscountAmount,
		discounts = discounts,
	}
end

local function formatRecipientInfo(recipient) -- 1 equivalent call inferred from this helper
	local success, result = interface4(recipient)
	if not success then
		return nil, `recipient: {result}`
	end

	return {
		userId = recipient.userId,
		displayName = recipient.displayName or "",
		thumbnailUrl = recipient.thumbnailUrl or "",
	}
end

local function formatFreeAllowance(freeAllowance) -- 1 equivalent call inferred from this helper
	local success, result = interface5(freeAllowance)
	if not success then
		return nil, `freeAllowance: {result}`
	end

	return {
		remaining = freeAllowance.remaining,
		granted = freeAllowance.granted,
		startTimeMs = freeAllowance.startTimeMs,
		endTimeMs = freeAllowance.endTimeMs,
	}
end

local PrepareGiftResponseModel = {}

function PrepareGiftResponseModel.format(self)
	local success, result = interface6(self)
	if not success then
		return nil, result
	end

	local items, v = GiftModelUtils.formatList("items", self.items, formatItemDetail)
	if items == nil then
		return nil, v
	end

	local recipient, v2 = formatRecipientInfo(self.recipient) -- inferred equivalent call
	if recipient == nil then
		return nil, v2
	end

	local userRelationshipDetail, v3 = GiftModelUtils.formatUserRelationshipDetail(self.userRelationshipDetail)
	if userRelationshipDetail == nil then
		return nil, v3
	end

	local discountInformation
	if self.discountInformation ~= nil then
		local v4
		discountInformation, v4 = formatDiscountInformation(self.discountInformation)
		if discountInformation == nil then
			return nil, v4
		end
	end

	local freeAllowance
	if self.freeAllowance ~= nil then
		local v4
		freeAllowance, v4 = formatFreeAllowance(self.freeAllowance) -- inferred equivalent call
		if freeAllowance == nil then
			return nil, v4
		end
	end

	return {
		purchaseGiftRequest = self.purchaseGiftRequest,
		items = items,
		totalPriceInRobux = self.totalPriceInRobux,
		discountInformation = discountInformation,
		senderRobuxBalance = self.senderRobuxBalance,
		recipient = recipient,
		userRelationshipDetail = userRelationshipDetail,
		freeAllowance = freeAllowance,
	}
end

return PrepareGiftResponseModel