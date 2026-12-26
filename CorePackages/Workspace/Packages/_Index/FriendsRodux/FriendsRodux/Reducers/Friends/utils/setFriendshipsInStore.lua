local FriendsRodux = script:FindFirstAncestor("FriendsRodux")
local parent = FriendsRodux.Parent
local llama = require(parent.llama)
local addUser = require(script.Parent.addUser)
local removeUser = require(script.Parent.removeUser)

function difference(items, items2)
	local set = {}
	for _, item in pairs(items) do
		set[item] = true
	end

	for _, item in pairs(items2) do
		set[item] = nil
	end

	local result = {}
	local i = 0
	for _, item in pairs(items) do
		if set[item] then
			i += 1
			result[i] = item
		end
	end

	return result
end

return function(items, p)
	local users = tostring(p.namedIds.users)
	local item = items[users] or {}

	local mapped = llama.List.map(llama.Dictionary.values(p.responseBody.data), function(p)
		return tostring(p.id)
	end)

	local result = difference(mapped, item)
	local result2 = difference(item, mapped)

	for _, v in pairs(result) do
		items = llama.Dictionary.join(items, {
			[users] = addUser(items[users], v),
			[v] = addUser(items[v], users),
		})
	end

	for _, v in pairs(result2) do
		items = llama.Dictionary.join(items, {
			[users] = removeUser(items[users], v),
			[v] = removeUser(items[v], users),
		})
	end

	for k, item2 in pairs(items) do
		if llama.isEmpty(item2) then
			items[k] = nil
		end
	end

	return items
end