local defineFastFlag = game:DefineFastFlag("ImmutableJoinDictionariesUseTableClone", false)

local Immutable = {}

function Immutable.JoinDictionaries(...)
	local count = select("#", ...)

	if defineFastFlag and count > 0 then
		local clone = table.clone(select(1, ...))
		for i = 2, count do
			local result = select(i, ...)
			for k, v in result do
				clone[k] = v
			end
		end
		return clone
	end

	local result = {}

	for i = 1, count do
		local result2 = select(i, ...)

		for k, v in pairs(result2) do
			result[k] = v
		end
	end

	return result
end

function Immutable.JoinLists(...)
	local result = {}

	for i = 1, select("#", ...) do
		local result2 = select(i, ...)
		local len = #result

		for j = 1, #result2 do
			result[len + j] = result2[j]
		end
	end

	return result
end

function Immutable.Set(p, key, value)
	local clone = table.clone(p)
	clone[key] = value
	return clone
end

function Immutable.Append(list, ...)
	local result = {}
	local len = #list

	for i = 1, len do
		result[i] = list[i]
	end

	for i = 1, select("#", ...) do
		result[len + i] = select(i, ...)
	end

	return result
end

function Immutable.RemoveFromDictionary(items, ...)
	local result = {}

	for k, item in pairs(items) do
		local found = false
		for i = 1, select("#", ...) do
			if k == select(i, ...) then
				found = true
				break
			end
		end
		if not found then
			result[k] = item
		end
	end

	return result
end

function Immutable.RemoveFromList(list, p)
	local result = {}

	for i = 1, #list do
		if i ~= p then
			table.insert(result, list[i])
		end
	end

	return result
end

function Immutable.RemoveRangeFromList(list, p: number, p2)
	local result = {}

	for i = 1, #list do
		if i < p or i >= p + p2 then
			table.insert(result, list[i])
		end
	end

	return result
end

function Immutable.RemoveValueFromList(list, p)
	local result = {}

	for i = 1, #list do
		if list[i] ~= p then
			table.insert(result, list[i])
		end
	end

	return result
end

return Immutable