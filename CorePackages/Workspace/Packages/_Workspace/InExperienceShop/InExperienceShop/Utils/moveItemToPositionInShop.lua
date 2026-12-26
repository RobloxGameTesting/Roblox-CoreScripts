local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Types = require(InExperienceShop.Types)

local function moveItemToPositionInShop(dict, key: number, id: string, itemType, value: number)
	local entry = dict[key]
	if entry == nil then
		return dict
	end

	local index
	for k, item in entry.items do
		if item.itemType == itemType and item.id == id then
			index = k
			break
		end
	end
	if index == nil then
		return dict
	end

	local index2 = math.clamp(value, 1, #entry.items)
	if index == index2 then
		return dict
	end

	local item = entry.items[index]
	local clone = table.clone(entry.items)
	table.remove(clone, index)
	table.insert(clone, index2, item)

	local clone2 = table.clone(entry)
	clone2.items = clone
	local clone3 = table.clone(dict)
	clone3[key] = clone2
	return clone3
end

return moveItemToPositionInShop