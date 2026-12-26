local LuauPolyfill = require((nil).LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local ObservableToAsyncIterable = {}

function ObservableToAsyncIterable.observableToAsyncIterable(object)
	local resolves = {}
	local list = {}
	local flag = true
	local function pushValue(value)
		if resolves.length ~= 0 then
			table.remove(resolves, 1)({
				value = value,
				done = false,
			})
		else
			table.insert(list, { value = value, done = false })
		end
	end
	local function pushError(message)
		if resolves.length ~= 0 then
			table.remove(resolves, 1)({
				value = { errors = { message } },
				done = false,
			})
		else
			table.insert(list, { value = { errors = { message } }, done = false })
		end
	end
	local function pushDone()
		if resolves.length ~= 0 then
			table.remove(resolves, 1)({ done = true })
		else
			table.insert(list, { done = true })
		end
	end
	local function pullValue() -- 1 equivalent call inferred from this helper
		return Promise.new(function(resolve)
			if list.length ~= 0 then
				local v = table.remove(list, 1)
				resolve(v)
			else
				table.insert(resolves, resolve)
			end
		end)
	end
	local result = object:subscribe({
		next = function(_, value)
			pushValue(value)
		end,
		error = function(_, p)
			pushError(p)
		end,
		complete = function(_)
			pushDone()
		end,
	})
	local function emptyQueue()
		if Boolean.toJSBoolean(flag) then
			flag = false
			result:unsubscribe()
			for _, resolve in resolves do
				resolve({ value = nil, done = true })
			end
			resolves.length = 0
			list.length = 0
		end
	end
	return {
		next = function(state)
			if Boolean.toJSBoolean(flag) then
				return (pullValue()) -- inferred equivalent call
			end
			return (state["return"]())
		end,
		["return"] = function(_)
			emptyQueue()
			return Promise.resolve({ value = nil, done = true })
		end,
		throw = function(_, err)
			emptyQueue()
			return Promise.reject(err)
		end,
		[tostring(Symbol.asyncIterator)] = function(p)
			return p
		end,
	}
end

return ObservableToAsyncIterable