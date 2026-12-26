local ArraySet = {}

function ArraySet:__index(key)
	if type(key) == "number" then
		return self:at(key)
	end
	return ArraySet[key]
end

function ArraySet:__len()
	return self:size()
end

function ArraySet:__newindex(key, value)
	self._indexToValue[key] = value
end

function ArraySet:__iter()
	local i = 0
	return function()
		i += 1
		if i <= self._size then
			return self._indexToValue[i]
		end
		return nil
	end
end

function ArraySet:add(key): boolean
	if self._valueToIndex[key] then
		return false
	end

	local size = self._size + 1
	self._valueToIndex[key] = size
	self._indexToValue[size] = key
	self._size = size

	return true
end

function ArraySet:prependAll(items): boolean
	local list = {}
	local set = {}
	for _, item in items do
		if not self._valueToIndex[item] and not set[item] then
			set[item] = true
			table.insert(list, item)
		end
	end

	if #list == 0 then
		return false
	end

	local len = #list

	for i = self._size, 1, -1 do
		local entry = self._indexToValue[i]
		self._indexToValue[i + len] = entry
		self._valueToIndex[entry] = i + len
	end

	for k, item in list do
		self._indexToValue[k] = item
		self._valueToIndex[item] = k
	end

	self._size += len
	return true
end

function ArraySet:remove(key): boolean
	if not self._valueToIndex[key] then
		return false
	end

	local entry = self._valueToIndex[key]

	self._valueToIndex[key] = nil

	for i = entry + 1, self._size do
		local entry2 = self._indexToValue[i]
		self._indexToValue[i - 1] = entry2
		self._valueToIndex[entry2] = i - 1
	end

	self._indexToValue[self._size] = nil
	self._size -= 1

	return true
end

function ArraySet:has(key): boolean
	return self._valueToIndex[key] ~= nil
end

function ArraySet:clear()
	self._valueToIndex = {}
	self._indexToValue = {}
	self._size = 0
end

function ArraySet:size()
	return self._size
end

function ArraySet:at(key: number)
	if key < 1 or key > self._size then
		return nil
	end

	return self._indexToValue[key]
end

function ArraySet:indexOf(key)
	return self._valueToIndex[key]
end

function ArraySet:toArray()
	return table.clone(self._indexToValue)
end

function ArraySet:values()
	return self._indexToValue
end

function ArraySet:clone()
	return ArraySet.new(self._indexToValue)
end

function ArraySet.new(indexToValue)
	local self = setmetatable({
		_valueToIndex = {},
		_indexToValue = {},
		_size = 0,
	}, ArraySet)

	if indexToValue then
		for _, item in indexToValue do
			self:add(item)
		end
	end

	return self
end

return ArraySet