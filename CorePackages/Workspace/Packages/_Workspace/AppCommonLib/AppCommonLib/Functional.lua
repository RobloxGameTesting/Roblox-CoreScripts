local Functional = {}

function Functional.Filter(list, callback)
	local result = {}

	for i = 1, #list do
		local item = list[i]
		if callback(item, i) then
			table.insert(result, item)
		end
	end

	return result
end

function Functional.Map(list, callback)
	local result = {}

	for i = 1, #list do
		result[i] = callback(list[i], i)
	end

	return result
end

function Functional.MapReverse(list, callback)
	local result = {}

	for i = #list, 1, -1 do
		result[i] = callback(list[i], i)
	end

	return result
end

function Functional.FilterMap(list, callback)
	local result = {}

	for i = 1, #list do
		local item = list[i]
		local result2 = callback(item, i)

		if result2 ~= nil then
			table.insert(result, result2)
		end
	end

	return result
end

function Functional.Fold(list, p, callback)
	local v = p

	for i = 1, #list do
		v = callback(v, list[i], i)
	end

	return v
end

function Functional.FoldDictionary(items, p, callback)
	local v = p

	for k, item in pairs(items) do
		v = callback(v, k, item)
	end

	return v
end

function Functional.Take(list, p, value: number?)
	value = value or 1

	local limit = p + (value - 1)
	if limit > #list then
		limit = #list
	end

	local result = {}

	for i = value, limit do
		local item = list[i]
		local index = i - (value - 1)
		result[index] = item
	end

	return result
end

function Functional.Find(list, value)
	for i, item in ipairs(list) do
		if item == value then
			return i
		end
	end

	return nil
end

return Functional