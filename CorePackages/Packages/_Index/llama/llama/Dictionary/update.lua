-- 3 of 3 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local copy = require(script.Parent.copy)

local function noUpdate(a, b)
	return a, b
end

local function call(callback, ...)
	if type(callback) == "function" then
		return callback(...)
	end
end

local function update(dictionary, key, updater, callback)
	local dictionaryType = type(dictionary)
	assert(dictionaryType == "table", "expected a table for first argument, got " .. dictionaryType)

	assert(key ~= nil, "expected second argument to be anything but nil, got nil")

	local new = copy(dictionary)

	updater = updater or noUpdate
	local v, k

	if new[key] ~= nil then
		v, k = updater(new[key], key)
		call(callback, true, v, k or key)
	else
		v, k = call(callback, false, key)
	end

	new[k or key] = v

	return new
end

return update