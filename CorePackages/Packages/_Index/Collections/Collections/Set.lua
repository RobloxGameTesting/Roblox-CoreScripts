-- 9 of 9 functions are the same as in Collections 1.2.3 (Roblox/luau-polyfill, MIT) and take their names from there

local __DEV__ = _G.__DEV__
local Collections = script.Parent
local Packages = Collections.Parent

local inspect = require(Collections.inspect)
local isArray = require(Collections.Array.isArray)
local arrayForEach = require(Collections.Array.forEach)
local arrayFromString = require(Collections.Array.from.fromString)

local ES7Types = require(Packages.ES7Types)

local Set = {
	__iter = function(self)
		return next, self._array
	end,
	__tostring = function(self)
		local result = "Set "
		if #self._array > 0 then
			result ..= "(" .. tostring(#self._array) .. ") "
		end
		return result .. inspect(self._array)
	end,
}

Set.__index = Set

function Set.new(iterable)
	local map = {}
	local array

	if iterable ~= nil then
		local arrayIterable

		if typeof(iterable) == "table" then
			if isArray(iterable) then
				arrayIterable = table.clone(iterable)
			else
				local mt = getmetatable(iterable)
				if mt and rawget(mt, "__iter") then
					arrayIterable = iterable
				elseif __DEV__ then
					error("cannot create array from an object-like table")
				end
			end
		elseif typeof(iterable) == "string" then
			arrayIterable = arrayFromString(iterable)
		else
			error(("cannot create array from value of type `%s`"):format(typeof(iterable)))
		end

		if arrayIterable then
			array = table.create(#arrayIterable)
			for _, element in arrayIterable do
				if not map[element] then
					map[element] = true
					table.insert(array, element)
				end
			end
		else
			array = {}
		end
	else
		array = {}
	end

	return setmetatable({
		size = #array,
		_map = map,
		_array = array,
	}, Set)
end

function Set:add(value)
	if not self._map[value] then
		self.size += 1
		self._map[value] = true
		table.insert(self._array, value)
	end
	return self
end

function Set:clear()
	self.size = 0
	table.clear(self._map)
	table.clear(self._array)
end

function Set:delete(value): boolean
	if not self._map[value] then
		return false
	end

	self.size -= 1
	self._map[value] = nil
	local index = table.find(self._array, value)
	if index then
		table.remove(self._array, index)
	end
	return true
end

function Set:forEach(callback, thisArg)
	if typeof(callback) ~= "function" then
		error("callback is not a function")
	end

	arrayForEach(self._array, function(value)
		if thisArg ~= nil then
			callback(thisArg, value, value, self)
		else
			callback(value, value, self)
		end
	end)
end

function Set:has(key): boolean
	return self._map[key] ~= nil
end

function Set:ipairs()
	if __DEV__ then
		warn(
			debug.traceback(
				"`for _,_ in mySet:ipairs() do` is deprecated and will be removed in a future release, please use `for _,_ in mySet do` instead\n",
				2
			)
		)
	end
	return ipairs(self._array)
end

return Set