local Gifting = script:FindFirstAncestor("Gifting")

local ItemType = require(Gifting.Enums.ItemType)
local Types = require(Gifting.Types)

local function buildItemGiftabilityKey(p): string
	return `{p.itemType}:{p.itemId}`
end

local function parseItemGiftabilityKey(text: string)
	local start = string.find(text, ":", 1, true)
	if start == nil then
		return nil
	end

	local itemType = ItemType.fromValue(string.sub(text, 1, start - 1))
	if itemType == nil or itemType == ItemType.Invalid then
		return nil
	end

	local itemId = string.sub(text, start + 1)
	if itemId == "" then
		return nil
	end

	return {
		itemType = itemType,
		itemId = itemId,
	}
end

return {
	buildItemGiftabilityKey = buildItemGiftabilityKey,
	parseItemGiftabilityKey = parseItemGiftabilityKey,
}