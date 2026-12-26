local OrderedMap = {}

OrderedMap.__index = OrderedMap

function OrderedMap.new(getId, sortPredicate, ...)
	local self = {
		keys = {},
		values = {},
		getId = getId,
		sortPredicate = sortPredicate,
	}

	setmetatable(self, OrderedMap)

	OrderedMap._InsertInPlace(self, ...)

	return self
end

function OrderedMap:Get(key)
	return self.values[key]
end

function OrderedMap:GetByIndex(key)
	local key2 = self.keys[key]

	if key2 == nil then
		return nil
	end

	return self.values[key2]
end

function OrderedMap:GetIds()
	return self.keys
end

function OrderedMap:Length()
	return #self.keys
end

function OrderedMap:Delete(...)
	local orderedMap = OrderedMap.new(self.getId, self.sortPredicate)

	local count = select("#", ...)

	for k, value in pairs(self.values) do
		orderedMap.values[k] = value
	end

	for i = 1, count do
		local key = select(i, ...)

		orderedMap.values[key] = nil
	end

	for _, key in ipairs(self.keys) do
		if orderedMap.values[key] ~= nil then
			orderedMap.keys[#orderedMap.keys + 1] = key
		end
	end

	return orderedMap
end

function OrderedMap:Insert(...)
	local orderedMap = self:_Copy()

	OrderedMap._InsertInPlace(orderedMap, ...)

	return orderedMap
end

function OrderedMap:First()
	if self.keys[1] then
		return self:Get(self.keys[1])
	end
	return nil
end

function OrderedMap:Last()
	local len = #self.keys
	if self.keys[len] then
		return self:Get(self.keys[len])
	end
	return nil
end

function OrderedMap:CreateIterator()
	local i = 0
	local len = #self.keys

	return function()
		i += 1
		if i <= len then
			local key = self.keys[i]
			return key, self.values[key], i
		end

		return nil, nil, nil
	end
end

function OrderedMap:CreateReverseIterator()
	local v = #self.keys + 1

	return function()
		v -= 1
		if v > 0 then
			local key = self.keys[v]
			return key, self.values[key], v
		end

		return nil, nil, nil
	end
end

function OrderedMap:Map(callback)
	local orderedMap = OrderedMap.new(self.getId, self.sortPredicate)

	for k, v in self:CreateIterator() do
		orderedMap:_InsertInPlaceUnsorted(callback(v, k))
	end

	orderedMap:_Sort()

	return orderedMap
end

function OrderedMap:Merge(...)
	local orderedMap

	for i = 1, select("#", ...) do
		local result = select(i, ...)

		if result:Length() > 0 then
			if not orderedMap then
				orderedMap = self:_Copy()
			end

			for _, v in result:CreateIterator() do
				orderedMap:_InsertInPlaceUnsorted(v)
			end
		end
	end

	if orderedMap then
		orderedMap:_Sort()

		return orderedMap
	end

	return self
end

function OrderedMap:_Copy()
	local orderedMap = OrderedMap.new(self.getId, self.sortPredicate)

	for i, key in ipairs(self.keys) do
		orderedMap.keys[i] = key
	end

	for k, value in pairs(self.values) do
		orderedMap.values[k] = value
	end

	return orderedMap
end

function OrderedMap:_InsertInPlaceUnsorted(...)
	local count = select("#", ...)

	for i = 1, count do
		local result = select(i, ...)
		local id = self.getId(result)

		if not self.values[id] then
			table.insert(self.keys, id)
		end

		self.values[id] = result
	end
end

function OrderedMap:_Sort()
	table.sort(self.keys, function(a, b)
		local value = self.values[a]
		local value2 = self.values[b]

		return self.sortPredicate(value, value2)
	end)
end

function OrderedMap:_InsertInPlace(...)
	self:_InsertInPlaceUnsorted(...)
	self:_Sort()
end

return OrderedMap