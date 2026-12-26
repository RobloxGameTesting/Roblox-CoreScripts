local function pack(...)
	local count = select("#", ...)

	return count, { ... }
end

local function wpcallPacked(callback, ...)
	local last, list = pack(...)

	local function callback2()
		return callback(unpack(list, 1, last))
	end

	local count, v = pack(xpcall(callback2, debug.traceback))

	return count, v
end

local function createAdvancer(callback, resolve, reject) -- 2 equivalent calls inferred from this helper
	return function(...)
		local last, list = wpcallPacked(callback, ...)
		local item = list[1]

		if item then
			resolve(unpack(list, 2, last))
		else
			reject(unpack(list, 2, last))
		end
	end
end

local function isEmpty(queuedReject): boolean -- 1 equivalent call inferred from this helper
	return next(queuedReject) == nil
end

local function createSymbol(name) -- 4 equivalent calls inferred from this helper
	assert(type(name) == "string", "createSymbol requires `name` to be a string.")

	local symbol = newproxy(true)

	getmetatable(symbol).__tostring = function(): string
		return ("Symbol(%s)"):format(name)
	end

	return symbol
end
local symbol = createSymbol("PromiseMarker") -- inferred equivalent call
local Promise = {}
Promise.prototype = {}
Promise.__index = Promise.prototype

Promise.Status = {
	Started = createSymbol("Started"), -- inferred equivalent call
	Resolved = createSymbol("Resolved"), -- inferred equivalent call
	Rejected = createSymbol("Rejected"), -- inferred equivalent call
}

function Promise.new(fn)
	local self = {
		_source = debug.traceback(),

		[symbol] = true,

		_status = Promise.Status.Started,

		_values = nil,

		_valuesLength = -1,

		_unhandledRejection = false,

		_queuedResolve = {},
		_queuedReject = {},
	}

	setmetatable(self, Promise)

	local function resolve(...)
		self:_resolve(...)
	end

	local function reject(...)
		self:_reject(...)
	end

	local _, v = wpcallPacked(fn, resolve, reject)
	local entry = v[1]
	local entry2 = v[2]

	if not entry and self._status == Promise.Status.Started then
		reject(entry2)
	end

	return self
end

function Promise.resolve(p)
	return Promise.new(function(resolve)
		resolve(p)
	end)
end

function Promise.reject(err)
	return Promise.new(function(_, reject)
		reject(err)
	end)
end

function Promise:all()
	if type(self) ~= "table" then
		error("Please pass a list of promises to Promise.all", 2)
	end

	if #self == 0 then
		return Promise.resolve({})
	end

	for i = 1, #self do
		if not Promise.is(self[i]) then
			error(("Non-promise value passed into Promise.all at index #%d"):format(i), 2)
		end
	end

	return Promise.new(function(resolve, reject)
		local dict = {}

		local count = 0

		local function resolveOne(key, ...)
			dict[key] = ...
			count += 1

			if count == #self then
				resolve(dict)
			end
		end

		for i = 1, #self do
			self[i]:andThen(
				function(...)
					resolveOne(i, ...)
				end,
				function(...)
					reject(...)
				end
			)
		end
	end)
end

function Promise.is(value): boolean
	if type(value) ~= "table" then
		return false
	end

	return value[symbol] == true
end

function Promise.prototype:getStatus()
	return self._status
end

function Promise.prototype:andThen(fn, fn2)
	self._unhandledRejection = false

	return Promise.new(function(resolve, reject)
		local currentResolve = resolve
		if fn then
			currentResolve = createAdvancer(fn, resolve, reject) -- inferred equivalent call
		end

		local currentReject = reject
		if fn2 then
			currentReject = createAdvancer(fn2, resolve, reject) -- inferred equivalent call
		end

		if self._status == Promise.Status.Started then
			table.insert(self._queuedResolve, currentResolve)
			table.insert(self._queuedReject, currentReject)
		elseif self._status == Promise.Status.Resolved then
			currentResolve(unpack(self._values, 1, self._valuesLength))
		elseif self._status == Promise.Status.Rejected then
			currentReject(unpack(self._values, 1, self._valuesLength))
		end
	end)
end

function Promise.prototype:catch(fn)
	return self:andThen(nil, fn)
end

function Promise.prototype:await()
	self._unhandledRejection = false

	if self._status == Promise.Status.Started then
		local list
		local last
		local bindableEvent = Instance.new("BindableEvent")

		self:andThen(
			function(...)
				last, list = pack(...)
				bindableEvent:Fire(true)
			end,
			function(...)
				last, list = pack(...)
				bindableEvent:Fire(false)
			end
		)

		local result = bindableEvent.Event:Wait()
		bindableEvent:Destroy()

		return result, unpack(list, 1, last)
	elseif self._status == Promise.Status.Resolved then
		return true, unpack(self._values, 1, self._valuesLength)
	elseif self._status == Promise.Status.Rejected then
		return false, unpack(self._values, 1, self._valuesLength)
	end
	error("Promise had an invalid status.")
end

function Promise.prototype:_unwrap()
	if self._status == Promise.Status.Started then
		error("Promise has not resolved or rejected.", 2)
	end

	local isResolved = self._status == Promise.Status.Resolved

	return isResolved, unpack(self._values, 1, self._valuesLength)
end

function Promise.prototype:_resolve(...)
	if self._status ~= Promise.Status.Started then
		return
	end

	if Promise.is((...)) then
		if select("#", ...) > 1 then
			local message = ("When returning a Promise from andThen, extra arguments are discarded! See:\n\n%s"):format(
				self._source
			)
			warn(message)
		end

		(...):andThen(
			function(...)
				self:_resolve(...)
			end,
			function(...)
				self:_reject(...)
			end
		)

		return
	end

	self._status = Promise.Status.Resolved
	self._valuesLength, self._values = pack(...)

	for _, fn in ipairs(self._queuedResolve) do
		fn(...)
	end
end

function Promise.prototype:_reject(...)
	if self._status ~= Promise.Status.Started then
		return
	end

	self._status = Promise.Status.Rejected
	self._valuesLength, self._values = pack(...)

	if isEmpty(self._queuedReject) then -- inferred equivalent call
		self._unhandledRejection = true
		local text = tostring((...))

		spawn(function()
			if not self._unhandledRejection then
				return
			end

			local message = ("Unhandled promise rejection:\n\n%s\n\n%s"):format(
				text,
				self._source
			)
			warn(message)
		end)
	else
		for _, fn in ipairs(self._queuedReject) do
			fn(...)
		end
	end
end

return Promise