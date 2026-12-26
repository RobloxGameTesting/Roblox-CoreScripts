local ItemType = {
	Invalid = "Invalid",
	CollectibleItem = "CollectibleItem",
}

local set = {}
for _, key in pairs(ItemType) do
	set[key] = true
end

function ItemType.fromValue(key: string?): string?
	if key == nil or not set[key] then
		return nil
	end

	return key
end

return ItemType