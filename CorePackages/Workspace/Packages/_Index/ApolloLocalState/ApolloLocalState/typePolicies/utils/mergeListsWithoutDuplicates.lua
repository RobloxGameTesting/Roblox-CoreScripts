local parent = script:FindFirstAncestor("ApolloLocalState").Parent

local Cryo = require(parent.Cryo)

local function mergeListsWithoutDuplicates(list, list2, key: string?)
	if not list2 or #list2 == 0 then
		return list
	end
	if not list or #list == 0 then
		return list2
	end

	local set = Cryo.List.toSet(Cryo.List.map(list, function(item)
		return if key then item[key] else item
	end))

	local filtered = Cryo.List.filter(list2, function(item): boolean
		local key2 = if key then item[key] else item
		return not set[key2]
	end)

	return Cryo.List.join(table.clone(list), filtered)
end

return mergeListsWithoutDuplicates