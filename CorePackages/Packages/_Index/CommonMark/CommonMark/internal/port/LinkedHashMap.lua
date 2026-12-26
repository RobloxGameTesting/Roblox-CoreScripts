local LinkedHashMap = {}
LinkedHashMap.__index = LinkedHashMap

function LinkedHashMap.new()
	return setmetatable({ _keys = {}, _present = {}, _values = {} }, LinkedHashMap)
end

function LinkedHashMap:newMap()
	local linkedHashMap = LinkedHashMap.new()
	for k, v in self:entrySet() do
		linkedHashMap:put(k, v)
	end
	return linkedHashMap
end

local object = table.freeze(setmetatable({
	_keys = table.freeze({}),
	_present = table.freeze({}),
	_values = table.freeze({}),
}, LinkedHashMap))

function LinkedHashMap.of()
	return object
end

function LinkedHashMap:put(key, p)
	local value = self._values[key]
	if self._present[key] == nil then
		table.insert(self._keys, key)
		self._present[key] = true
	end
	self._values[key] = p
	return value
end

function LinkedHashMap:remove(key)
	if self._present[key] == nil then
		return nil
	end
	local value = self._values[key]
	table.remove(self._keys, table.find(self._keys, key))
	self._present[key] = nil
	self._values[key] = nil
	return value
end

function LinkedHashMap:get(key)
	return self._values[key]
end

function LinkedHashMap:containsKey(key): boolean
	return self._present[key] ~= nil
end

function LinkedHashMap:size()
	return #self._keys
end

function LinkedHashMap:isEmpty(): boolean
	return #self._keys == 0
end

function LinkedHashMap:entrySet()
	local keys = self._keys
	local values = self._values
	local i = 0
	return function()
		i += 1
		local key = keys[i]
		if key == nil then
			return nil, nil
		end
		return key, values[key]
	end
end

return LinkedHashMap