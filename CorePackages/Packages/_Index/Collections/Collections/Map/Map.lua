-- 10 of 10 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local __DEV__ = _G.__DEV__
local Collections = script.Parent.Parent
local Packages = Collections.Parent

local arrayForEach = require(Collections.Array.forEach)
local arrayMap = require(Collections.Array.map)
local isArray = require(Collections.Array.isArray)
local instanceof = require(Packages.InstanceOf)
local types = require(Packages.ES7Types)

local Map = {}

function Map.new(iterable)
	local array
	local map
	if iterable == nil then
		array = {}
		map = {}
	elseif isArray(iterable) then
		if __DEV__ and #iterable > 0 and typeof(iterable[1]) ~= "table" then
			error(
				"Value `" .. typeof(iterable[1]) .. "` is not an entry object.\n "
					.. "Cannot create Map from {K, V} form, it must be { {K, V}... }"
			)
		end

		array = table.create(#iterable)
		map = {}
		for _, entry in iterable do
			local key = entry[1]
			if __DEV__ and key == nil then
				error("cannot create Map from a table that isn't an array.")
			end

			local val = entry[2]

			if map[key] == nil then
				table.insert(array, key)
			end

			map[key] = val
		end
	elseif instanceof(iterable, Map) then
		array = table.clone(iterable._array)
		map = table.clone(iterable._map)
	else
		error(("`%s` `%s` is not iterable, cannot make Map using it"):format(typeof(iterable), tostring(iterable)))
	end

	return setmetatable({
		size = #array,
		_map = map,
		_array = array,
	}, Map)
end

function Map:set(key, value)
	if self._map[key] == nil then
		self.size += 1
		table.insert(self._array, key)
	end

	self._map[key] = value
	return self
end

function Map:get(key)
	return self._map[key]
end

function Map:clear()
	local table_ = table
	self.size = 0
	table_.clear(self._map)
	table_.clear(self._array)
end

function Map:delete(key): boolean
	if self._map[key] == nil then
		return false
	end

	self.size -= 1
	self._map[key] = nil
	local index = table.find(self._array, key)
	if index then
		table.remove(self._array, index)
	end
	return true
end

function Map:forEach(callback, thisArg)
	if __DEV__ and typeof(callback) ~= "function" then
		error("callback is not a function")
	end

	arrayForEach(self._array, function(key)
		local value = self._map[key]

		if thisArg ~= nil then
			callback(thisArg, value, key, self)
		else
			callback(value, key, self)
		end
	end)
end

function Map:has(key): boolean
	return self._map[key] ~= nil
end

function Map:keys()
	return self._array
end

function Map:values()
	return arrayMap(self._array, function(key)
		return self._map[key]
	end)
end

function Map:entries()
	return arrayMap(self._array, function(key)
		return { key, self._map[key] }
	end)
end

function Map:ipairs()
	if __DEV__ then
		warn(
			debug.traceback(
				"`for _,_ in myMap:ipairs() do` is deprecated and will be removed in a future release, please use `for _,_ in myMap do` instead\n",
				2
			)
		)
	end
	return ipairs(self:entries())
end

function Map:__iter()
	return next, self:entries()
end

function Map:__index(key)
	local mapProp = rawget(Map, key)
	if mapProp ~= nil then
		return mapProp
	end
	if __DEV__ then
		assert(
			rawget(self, "_map"),
			"Map has been corrupted, and is missing private state! Did you accidentally call table.clear() instead of map:clear()?"
		)
	end

	return Map.get(self, key)
end

function Map:__newindex(key, value)
	self:set(key, value)
end

return Map