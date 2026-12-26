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

local Promise = {}
Promise.__index = Promise

Promise.Status = {
	Started = "Started",
	Resolved = "Resolved",
	Rejected = "Rejected",
}

function Promise.new(fn)
	local self = {
		_source = debug.traceback(),
		_type = "Promise",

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

function Promise.all(...)
	local args = { ... }

	if type(args[1]) == "table" and args[1]._type ~= "Promise" then
		args = args[1]
	end

	return Promise.new(function(resolve, reject)
		local flag = false
		local dict = {}
		local count = 0
		local count2 = 0

		for _ in pairs(args) do
			count2 += 1
		end

		local function promiseCompleted(key, p) -- 2 equivalent calls inferred from this helper
			if flag then
				return
			end

			dict[key] = p
			count += 1

			if count == count2 then
				resolve(dict)
				flag = true
			end
		end

		if count2 == 0 then
			resolve(dict)
			flag = true
			return
		end

		for k, arg in pairs(args) do
			if arg._status == Promise.Status.Started then
				arg:andThen(function(p)
					promiseCompleted(k, p) -- inferred equivalent call
				end)
					:catch(function(err)
						flag = true
						reject(err)
					end)
			elseif arg._status == Promise.Status.Resolved then
				promiseCompleted(k, unpack(arg._values)) -- inferred equivalent call
			else
				arg:catch(function(_)
					flag = true
					reject(unpack(arg._values))
				end)
			end
		end
	end)
end

function Promise.is(self): boolean
	if type(self) ~= "table" then
		return false
	end

	return self._type == "Promise"
end

function Promise.promisify(callback)
	return function(...)
		local args = { ... }
		local last = select("#", ...)

		return Promise.new(function(resolve, reject)
			spawn(function()
				local success, result = pcall(callback, unpack(args, 1, last))

				if success then
					resolve(result)
				else
					reject(result)
				end
			end)
		end)
	end
end

function Promise:getStatus()
	return self._status
end

function Promise:andThen(fn, fn2)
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

function Promise:catch(fn)
	return self:andThen(nil, fn)
end

function Promise:await()
	self._unhandledRejection = false

	if self._status == Promise.Status.Started then
		local args
		local last
		local bindableEvent = Instance.new("BindableEvent")

		self:andThen(function(...)
			args = { ... }
			last = select("#", ...)
			bindableEvent:Fire(true)
		end, function(...)
			args = { ... }
			last = select("#", ...)
			bindableEvent:Fire(false)
		end)

		local result = bindableEvent.Event:Wait()
		bindableEvent:Destroy()

		return result, unpack(args, 1, last)
	elseif self._status == Promise.Status.Resolved then
		return true, unpack(self._values, 1, self._valuesLength)
	elseif self._status == Promise.Status.Rejected then
		return false, unpack(self._values, 1, self._valuesLength)
	end
end

function Promise:_resolve(...)
	if self._status ~= Promise.Status.Started then
		return
	end

	local valuesLength = select("#", ...)

	if Promise.is((...)) then
		if valuesLength > 1 then
			local message = ("When returning a Promise from andThen, extra arguments are discarded! See:\n\n%s"):format(
				self._source
			)
			warn(message)
		end

		(...):andThen(function(...)
			self:_resolve(...)
		end, function(...)
			self:_reject(...)
		end)

		return
	end

	self._status = Promise.Status.Resolved
	self._values = { ... }
	self._valuesLength = valuesLength

	for _, fn in ipairs(self._queuedResolve) do
		fn(...)
	end
end

function Promise:_reject(...)
	if self._status ~= Promise.Status.Started then
		return
	end

	self._status = Promise.Status.Rejected
	self._values = { ... }
	self._valuesLength = select("#", ...)

	if isEmpty(self._queuedReject) then -- inferred equivalent call
		self._unhandledRejection = true
		local text = tostring((...))

		spawn(function()
			if not self._unhandledRejection then
				return
			end

			local message = ("Unhandled promise rejection:\n\n%s\n\n%s"):format(text, self._source)
			warn(message)
		end)
	else
		for _, fn in ipairs(self._queuedReject) do
			fn(...)
		end
	end
end

return Promise