-- 3 of 8 functions are the same as in roact 1.4.0 (Roblox/roact, Apache-2.0) and take their names from there; others: addEnumValue, enumerate, isEnumValue, allValues, the main chunk

local function strict(t, name: string?)
	local newName = name or tostring(t)

	return setmetatable(t, {
		__index = function(_self, key)
			local message = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), newName)

			error(message, 2)
		end,

		__newindex = function(_self, key, _value)
			local message = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), newName)

			error(message, 2)
		end,
	})
end

local function addEnumValue(dict, dict2, value, value2, key)
	local isString = typeof(value2) == "string"
	assert(isString, "Only string names are supported for enums!")
	if isString then
		assert(value2 ~= "fromRawValue", "fromRawValue is reserved")
		assert(value2 ~= "isEnumValue", "isEnumValue is reserved")
		assert(value2 ~= "allValues", "allValues is reserved")
	end
	assert(dict[value2] == nil, "Enum value names can only be used once!")
	assert(dict2[value2] == nil, "Enum values can only be used once!")

	local proxy = newproxy(true)
	local metatable = getmetatable(proxy)

	function metatable.__tostring(): string
		return ("%s.%s"):format(value, value2)
	end

	metatable.__index = strict({
		rawValue = function()
			return key
		end,
	})

	dict[value2] = proxy
	dict2[key] = proxy
end

local function enumerate(value, list)
	assert(typeof(value) == "string", "Bad argument #1 - enums must be created using a string name!")
	assert(typeof(list) == "table", "Bad argument #2 - enums must be created using a table!")

	local functions = {}
	local dict = {}

	if list[1] ~= nil then
		for _, item in ipairs(list) do
			addEnumValue(functions, dict, value, item, item)
		end
	else
		for k, item in pairs(list) do
			addEnumValue(functions, dict, value, k, item)
		end
	end

	function functions.fromRawValue(key)
		return dict[key]
	end

	function functions.isEnumValue(value): boolean
		if typeof(value) ~= "userdata" then
			return false
		end

		for _, v in pairs(functions) do
			if v == value then
				return true
			end
		end

		return false
	end

	function functions.allValues()
		local result = {}

		for _, v in pairs(dict) do
			table.insert(result, v)
		end

		return result
	end

	local proxy = newproxy(true)
	local metatable = getmetatable(proxy)
	metatable.__index = strict(functions, value)
	function metatable.__tostring()
		return value
	end

	return proxy
end

return enumerate