-- 48 of 48 functions are the same as in ZenObservable 0.8.16-roblox.2 (Roblox/zen-observable-lua, MIT) and take their names from there

local srcWorkspace = script.Parent
local rootWorkspace = srcWorkspace.Parent

local LuauPolyfill = require(rootWorkspace.LuauPolyfill)
local Promise = require(rootWorkspace.Promise)
local instanceOf = LuauPolyfill.instanceof
local Boolean = LuauPolyfill.Boolean
local Error = LuauPolyfill.Error
local setTimeout = LuauPolyfill.setTimeout
local Array = LuauPolyfill.Array
local Symbol = LuauPolyfill.Symbol

local Observable, SubscriptionObserver, notifySubscription

local function isCallable(value): boolean -- 8 equivalent calls inferred from this helper
	if typeof(value) == "function" then
		return true
	end
	if typeof(value) == "table" then
		local mt = getmetatable(value)
		if mt and rawget(mt, "__call") then
			return true
		end
		if value._isMockFunction then
			return true
		end
	end
	return false
end

local function hasSymbols(): boolean -- 3 equivalent calls inferred from this helper
	return typeof(Symbol) == "table" and typeof(getmetatable(Symbol).__call) == "function"
end

local function hasSymbol(name: string) -- 2 equivalent calls inferred from this helper
	return hasSymbols() and Boolean.toJSBoolean(Symbol[name]) -- inferred equivalent call
end

local function getSymbol(name: string) -- 3 equivalent calls inferred from this helper
	if hasSymbol(name) then -- inferred equivalent call
		return Symbol[name]
	end
	return "@@" .. name
end

if hasSymbols() and not hasSymbol("observable") then -- inferred equivalent call
	Symbol.observable = Symbol("observable")
end

getSymbol("iterator") -- inferred equivalent call
local SymbolObservable = getSymbol("observable") -- inferred equivalent call
local SymbolSpecies = getSymbol("species") -- inferred equivalent call
local function getMethod(obj, key) -- 2 equivalent calls inferred from this helper
	local value = obj[key]
	if value == nil then
		return nil
	elseif not isCallable(value) then -- inferred equivalent call
		error(Error.new(tostring(value) .. " is not a function"))
	end

	return value
end

local function getSpecies(obj) -- 5 equivalent calls inferred from this helper
	local ctor = obj[SymbolSpecies]
	if ctor ~= nil then
		return ctor
	end
	return Observable
end

local function isObservable(observable) -- 1 equivalent call inferred from this helper
	return instanceOf(observable, Observable)
end

local hostReportError
hostReportError = setmetatable({}, {
	__call = function(_self, message)
		if hostReportError.log then
			hostReportError:log(message)
		else
			setTimeout(function()
				error(message)
			end, 0)
		end
	end,
})

local function enqueue(callback) -- 3 equivalent calls inferred from this helper
	Promise.delay(0):doneCall(function()
		xpcall(callback, function(err)
			hostReportError(err)
		end)
	end)
end

local function cleanupSubscription(subscription)
	local cleanup = subscription._cleanup
	if cleanup == nil then
		return
	end

	subscription._cleanup = nil

	if not cleanup then
		return
	end

	local ok = true
	local err

	if isCallable(cleanup) then -- inferred equivalent call
		ok, err = pcall(cleanup)
	else
		local unsubscribe = getMethod(cleanup, "unsubscribe") -- inferred equivalent call
		if unsubscribe then
			ok, err = pcall(unsubscribe, cleanup)
		end
	end
	if not ok then
		hostReportError(err)
	end
end

local function closeSubscription(subscription) -- 3 equivalent calls inferred from this helper
	subscription._observer = nil
	subscription._queue = nil
	subscription._state = "closed"
end

local function flushSubscription(subscription)
	local queue = subscription._queue
	if not Boolean.toJSBoolean(queue) then
		return
	end

	subscription._queue = nil
	subscription._state = "ready"

	for i = 1, #queue do
		notifySubscription(subscription, queue[i].type, queue[i].value)
		if subscription._state == "closed" then
			break
		end
	end
end

function notifySubscription(subscription, type, value)
	subscription._state = "running"
	local observer = subscription._observer

	local err
	local ok, result = pcall(getMethod, observer, type)
	if not ok then
		hostReportError(result)
		return
	end
	if type == "next" then
		if result then
			ok, err = pcall(result, observer, value)
		end
	elseif type == "error" then
		closeSubscription(subscription) -- inferred equivalent call
		if result then
			ok, err = pcall(result, observer, value)
		else
			hostReportError(value)
		end
	elseif type == "complete" then
		closeSubscription(subscription) -- inferred equivalent call
		if result then
			ok, err = pcall(result, observer, value)
		end
	end
	if not ok then
		hostReportError(err)
	end

	if subscription._state == "closed" then
		cleanupSubscription(subscription)
	elseif subscription._state == "running" then
		subscription._state = "ready"
	end
end

local function onNotify(subscription, type, value)
	if subscription._state == "closed" then
		return
	end
	if subscription._state == "buffering" then
		assert(subscription._queue, "observable subscription queue nil during onNotify")
		table.insert(subscription._queue, { type = type, value = value })
		return
	end
	if subscription._state ~= "ready" then
		subscription._state = "buffering"

		subscription._queue = { { type = type, value = value } }
		enqueue(function() -- inferred equivalent call
			return flushSubscription(subscription)
		end)
	else
		notifySubscription(subscription, type, value)
	end
end

local Subscription = {}

function Subscription.__index(t, key)
	if key == "closed" then
		return t._state == "closed"
	end
	if rawget(t, key) then
		return rawget(t, key)
	end
	if rawget(Subscription, key) then
		return rawget(Subscription, key)
	end
	return nil
end
function Subscription.__newindex(t, key, value)
	if key == "closed" then
		error("setting getter-only property 'closed'")
	end
	rawset(t, key, value)
end

function Subscription.new(observer, subscriber)
	local self = (setmetatable({}, Subscription))

	self._cleanup = nil
	self._observer = observer
	self._queue = nil
	self._state = "initializing"

	local subscriptionObserver = SubscriptionObserver.new(self)

	local ok, result = pcall(subscriber, subscriptionObserver)

	if ok then
		self._cleanup = result
	else
		subscriptionObserver:error(result)
	end

	if self._state == "initializing" then
		self._state = "ready"
	end

	return self
end

function Subscription:unsubscribe()
	if self._state ~= "closed" then
		closeSubscription(self) -- inferred equivalent call
		cleanupSubscription(self)
	end
end

SubscriptionObserver = {}
function SubscriptionObserver.__index(t, key)
	if key == "closed" then
		return t._subscription._state == "closed"
	end
	if rawget(SubscriptionObserver, key) then
		return rawget(SubscriptionObserver, key)
	end
	return rawget(t, key)
end
function SubscriptionObserver.__newindex(t, key, value)
	if key == "closed" then
		error("setting getter-only property 'closed'")
	end
	rawset(t, key, value)
end

function SubscriptionObserver.new(subscription)
	return setmetatable({ _subscription = subscription }, SubscriptionObserver)
end

function SubscriptionObserver:next(value)
	onNotify(self._subscription, "next", value)
end

function SubscriptionObserver:error(value)
	onNotify(self._subscription, "error", value)
end

function SubscriptionObserver:complete()
	onNotify(self._subscription, "complete")
end

Observable = {}
Observable.__index = Observable

local function isObservableClass(obj): boolean
	return typeof(obj) == "table"
		and obj[SymbolObservable] == Observable[SymbolObservable]
		and typeof(rawget(obj, "new")) == "function"
end

function Observable.new(subscriber)
	if not isCallable(subscriber) then -- inferred equivalent call
		error("Observable initializer must be a function")
	end

	return setmetatable({ _subscriber = subscriber }, Observable)
end

function Observable:subscribe(observer, error_, complete)
	if typeof(observer) ~= "table" or observer == nil then
		observer = {
			start = nil,
			next = observer,
			error = error_,
			complete = complete,
		}
	end

	local subscription = Subscription.new(observer, self._subscriber)
	return subscription
end

function Observable:forEach(fn)
	return Promise.new(function(resolve, reject)
		if not isCallable(fn) then -- inferred equivalent call
			reject(Error.new(tostring(fn) .. " is not a function"))
			return
		end

		local subscription
		local function done()
			subscription:unsubscribe()
			resolve()
		end

		subscription = self:subscribe({
			next = function(_self, value)
				local ok, result = pcall(fn, value, done)

				if not ok then
					reject(result)
					subscription:unsubscribe()
				end
			end,
			error = function(self, err)
				reject(err)
			end,
			complete = function(self)
				resolve()
			end,
		})
	end)
end

function Observable:map(fn)
	if not isCallable(fn) then -- inferred equivalent call
		error(Error.new(tostring(fn) .. " is not a function"))
	end

	local species = getSpecies(self) -- inferred equivalent call
	return species.new(function(observer)
		return self:subscribe({
			next = function(_self, value)
				local ok, result = pcall(fn, value)
				if not ok then
					observer:error(result)
					return
				end
				value = result
				observer:next(value)
			end,
			error = function(self, message)
				observer:error(message)
			end,
			complete = function(self)
				observer:complete()
			end,
		})
	end)
end

function Observable:filter(fn)
	if not isCallable(fn) then -- inferred equivalent call
		error(Error.new(tostring(fn) .. " is not a function"))
	end

	local species = getSpecies(self) -- inferred equivalent call
	return species.new(function(observer)
		return self:subscribe({
			next = function(_self, value)
				local ok, result = xpcall(fn, function(err)
					observer:error(err)
				end, value)
				if ok and not Boolean.toJSBoolean(result) then
					return
				end
				if not ok then
					return
				end
				observer:next(value)
			end,

			error = function(self, message)
				observer:error(message)
			end,
			complete = function(self)
				observer:complete()
			end,
		})
	end)
end

function Observable:reduce(fn, ...)
	local arguments = { fn, ... }

	if not isCallable(fn) then -- inferred equivalent call
		error(Error.new(tostring(fn) .. " is not a function"))
	end

	local species = getSpecies(self) -- inferred equivalent call
	local hasSeed = #arguments > 1
	local hasValue = false
	local acc = arguments[2]

	return species.new(function(observer)
		return self:subscribe({
			next = function(_self, value)
				local first = not hasValue
				hasValue = true
				if not first or hasSeed then
					local _, result = xpcall(
						fn,
						function(err)
							observer:error(err)
						end,
						acc,
						value
					)

					acc = result
				else
					acc = value
				end
			end,
			error = function(self, message)
				observer:error(message)
			end,
			complete = function(_self)
				if not hasValue and not hasSeed then
					observer:error(Error.new("Cannot reduce an empty sequence"))
				end

				observer:next(acc)
				observer:complete()
			end,
		})
	end)
end

function Observable.concat(self, ...)
	local sources = { ... }
	local species = getSpecies(self) -- inferred equivalent call
	return species.new(function(observer)
		local subscription
		local index = 1
		local function startNext(next)
			subscription = next:subscribe({
				next = function(self, state)
					observer:next(state)
				end,
				error = function(self, message)
					observer:error(message)
				end,
				complete = function(_self)
					if index == #sources + 1 then
						subscription = nil
						observer:complete()
					else
						local from = species.from
						local result = index
						index += 1
						startNext(from(sources[result]))
					end
				end,
			})
		end

		startNext(self)

		return function()
			if Boolean.toJSBoolean(subscription) then
				subscription:unsubscribe()
				subscription = nil
			end
		end
	end)
end

function Observable:flatMap(fn)
	local completeIfDone

	if not isCallable(fn) then -- inferred equivalent call
		error(Error.new(tostring(fn) .. " is not a function"))
	end

	local species = getSpecies(self) -- inferred equivalent call
	return species.new(function(observer)
		local subscriptions = {}
		local outer = self:subscribe({
			next = function(_self, value)
				if Boolean.toJSBoolean(fn) then
					local _, result = xpcall(fn, function(err)
						observer:error(err)
					end, value)

					value = result
				end

				local inner
				inner = species.from(value):subscribe({
					next = function(self, state)
						observer:next(state)
					end,
					error = function(self, message)
						observer:error(message)
					end,
					complete = function(__self)
						local index = Array.indexOf(subscriptions, inner)

						if index >= 1 then
							Array.splice(subscriptions, index, 1)
						end
						completeIfDone()
					end,
				})

				table.insert(subscriptions, inner)
				return nil
			end,

			error = function(self, message)
				observer:error(message)
			end,
			complete = function(self)
				completeIfDone()
			end,
		})

		function completeIfDone()
			if outer.closed and #subscriptions == 0 then
				observer:complete()
			end
		end

		return function()
			Array.forEach(subscriptions, function(subscription)
				return subscription:unsubscribe()
			end)
			outer:unsubscribe()
		end
	end)
end

Observable[SymbolObservable] = function(p)
	return p
end

function Observable.from(C_, x_)
	local C, x

	if isObservableClass(C_) then
		C = C_
		x = x_
	else
		C = Observable
		x = C_
	end

	if x == nil then
		error(Error.new(tostring(x) .. " is not an object"))
	end

	local method = getMethod(x, SymbolObservable) -- inferred equivalent call
	if method then
		local observable = method(x)
		if isObservable(observable) and observable.new == C.new then -- inferred equivalent call
			return observable
		end

		return C.new(function(resolve)
			return observable:subscribe(resolve)
		end)
	end

	if Array.isArray(x) then
		return Observable.new(function(observer)
			enqueue(function() -- inferred equivalent call
				if observer.closed then
					return
				end

				for _, item in pairs(x) do
					observer:next(item)
					if observer.closed then
						return
					end
				end

				observer:complete()
			end)
		end)
	end

	error(Error.new(tostring(x) .. " is not observable"))
end

function Observable.of(C_, ...)
	local C, items

	if isObservableClass(C_) then
		C = C_
		items = { ... }
	else
		C = Observable
		items = { C_, ... }
	end

	return C.new(function(observer)
		enqueue(function() -- inferred equivalent call
			if observer.closed then
				return
			end
			for _, item in ipairs(items) do
				observer:next(item)
				if observer.closed then
					return
				end
			end
			observer:complete()
		end)
	end)
end

if hasSymbols() then -- inferred equivalent call
	Observable[Symbol("extensions")] = {
		symbol = SymbolObservable,
		hostReportError = hostReportError,
	}
end

return { Observable = Observable }