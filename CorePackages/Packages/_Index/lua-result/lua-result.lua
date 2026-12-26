local LuaResult = {}
LuaResult.__index = LuaResult

local key = newproxy(true)

function LuaResult.new(status, value)
	assert(typeof(status) == "boolean")

	local self = {
		_source = debug.traceback(),

		[key] = true,

		_status = status,
		_value = value,
	}

	setmetatable(self, LuaResult)

	return self
end

function LuaResult.success(value)
	return LuaResult.new(true, value)
end

function LuaResult.error(value)
	return LuaResult.new(false, value)
end

function LuaResult.is(value)
	if typeof(value) ~= "table" then
		return false
	end

	return value[key]
end

function LuaResult:match(callback, callback2)
	assert(
		typeof(callback) == "function" or typeof(callback) == "nil",
		string.format("Result:match expects successHandler to be a function or nil, got %s", typeof(callback))
	)
	assert(
		typeof(callback2) == "function" or typeof(callback2) == "nil",
		string.format("Result:match expects errorHandler to be a function or nil, got %s", typeof(callback2))
	)

	local result

	if self._status then
		if callback ~= nil then
			result = callback(self._value)
		else
			return self
		end
	elseif callback2 ~= nil then
		result = callback2(self._value)
	else
		return self
	end

	if LuaResult.is(result) then
		return result
	end
	return LuaResult.success(result)
end

function LuaResult:matchSuccess(callback)
	return self:match(callback, nil)
end

function LuaResult:matchError(callback)
	return self:match(nil, callback)
end

function LuaResult:unwrap()
	return self._status, self._value
end

return LuaResult