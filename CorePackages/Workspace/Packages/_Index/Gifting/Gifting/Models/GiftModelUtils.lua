local Gifting = script:FindFirstAncestor("Gifting")
local parent = Gifting.Parent

local t = require(parent.t)

local ItemType = require(Gifting.Enums.ItemType)
local Types = require(Gifting.Types)

local GiftModelUtils = {}

function GiftModelUtils.invalidField(p: string, itemType): string
	return `invalid {p}: {tostring(itemType)}`
end

GiftModelUtils.nonEmptyString = t.intersection(t.string, function(kind: string)
	return kind ~= "", "non-empty string expected, got empty string"
end)

local interface = t.interface({ itemId = GiftModelUtils.nonEmptyString })

local interface2 = t.interface({
	year = t.number,
	month = t.number,
	day = t.number,
})

local interface3 = t.interface({ userId = t.number })

local interface4 = t.interface({
	areFriends = t.boolean,
	mutualFriendsCount = t.number,
	userAccountSinceYear = t.number,
})

function GiftModelUtils.formatList(p: string, items, callback)
	local tbl, v = t.table(items)
	if not tbl then
		return nil, `{p}: {v}`
	end

	local result = {}
	for k, item in items do
		local v2, v3 = callback(item)
		if v2 == nil then
			return nil, `{p}[{k}]: {v3}`
		end
		table.insert(result, v2)
	end
	return result
end

function GiftModelUtils.formatItem(p)
	local success, result = interface(p)
	if not success then
		return nil, `item: {result}`
	end

	local itemType = ItemType.fromValue(p.itemType)
	if itemType == nil or itemType == ItemType.Invalid then
		return nil, GiftModelUtils.invalidField("itemType", p.itemType)
	end

	return {
		itemType = itemType,
		itemId = p.itemId,
	}
end

function GiftModelUtils.formatDateInfo(friendSinceDate)
	local success, result = interface2(friendSinceDate)
	if not success then
		return nil, `date: {result}`
	end

	return {
		year = friendSinceDate.year,
		month = friendSinceDate.month,
		day = friendSinceDate.day,
	}
end

function GiftModelUtils.formatGiftSenderInfo(options)
	local success, result = interface3(options)
	if not success then
		return nil, `sender: {result}`
	end

	return {
		userId = options.userId,
		username = options.username or "",
		displayName = options.displayName or "",
	}
end

function GiftModelUtils.formatUserRelationshipDetail(data)
	local success, result = interface4(data)
	if not success then
		return nil, `userRelationshipDetail: {result}`
	end

	local friendSinceDate
	if data.friendSinceDate ~= nil then
		local v
		friendSinceDate, v = GiftModelUtils.formatDateInfo(data.friendSinceDate)
		if friendSinceDate == nil then
			return nil, `userRelationshipDetail.friendSinceDate: {v}`
		end
	end

	return {
		areFriends = data.areFriends,
		mutualFriendsCount = data.mutualFriendsCount,
		friendSinceYear = if t.number(data.friendSinceYear) then data.friendSinceYear else nil,
		friendSinceDate = friendSinceDate,
		userAccountSinceYear = data.userAccountSinceYear,
	}
end

return GiftModelUtils