-- 3 of 3 functions are the same as in llama 1.0.0 (freddylist/llama, MIT) and take their names from there

local copy = require(script.Parent.copy)

local function noUpdate(p)
	return p
end

local function call(callback, ...)
	if type(callback) == "function" then
		return callback(...)
	end
end

local function update(list, index, updater, callback)
	local listType = type(list)
	assert(listType == "table", "expected a table for first argument, got " .. listType)

	local indexType = type(index)
	assert(indexType == "number" and index % 1 == 0, "expected an integer for second argument, got " .. indexType)

	local new = copy(list)

	updater = updater or noUpdate
	local value

	if new[index] ~= nil then
		value = updater(new[index], index)
		call(callback, true, value, index)
	else
		value = call(callback, false, index)
	end

	new[index] = value

	return new
end

return update