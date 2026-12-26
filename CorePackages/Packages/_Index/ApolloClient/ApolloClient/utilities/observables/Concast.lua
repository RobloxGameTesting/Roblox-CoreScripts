-- 13 of 14 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Concast2 = {}

local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Set = LuauPolyfill.Set
local Array = LuauPolyfill.Array
local Error = LuauPolyfill.Error

local Promise = require(parent2.Promise)

local undefined = {}

local Observable2 = require(script.Parent.Observable)
local Observable = Observable2.Observable

local iterateObserversSafely = require(script.Parent.iteration).iterateObserversSafely
local fixObservableSubclass = require(script.Parent.subclassing).fixObservableSubclass

local function isPromiseLike(value) -- 2 equivalent calls inferred from this helper
	return Boolean.toJSBoolean(value) and typeof(value.andThen) == "function"
end

local Concast = setmetatable({}, { __index = Observable })
Concast.__index = Concast

function Concast.new(sources)
	local self
	self = setmetatable(
		Observable.new(function(observer)
			self:addObserver(observer)
			return function()
				return self:removeObserver(observer)
			end
		end),
		Concast
	)

	self.observers = Set.new()

	self.sub = undefined

	self.source = {}

	self.latest = nil

	self.addCount = 0

	self.promise = Promise.new(function(resolve, reject)
		function self:resolve(...)
			resolve(...)
		end
		function self:reject(...)
			reject(...)
		end
	end)

	self.handlers = {
		next = function(_self, result)
			if self.sub ~= nil then
				self.latest = { "next", result }
				iterateObserversSafely(self.observers, "next", result)
			end
		end,
		error = function(_self, error_)
			local sub = self.sub
			if sub ~= nil then
				if Boolean.toJSBoolean(sub) then
					Promise.delay(0):andThen(function()
						return sub:unsubscribe()
					end)
				end
				self.sub = nil
				self.latest = { "error", error_ }
				self:reject(error_)
				iterateObserversSafely(self.observers, "error", error_)
			end
		end,
		complete = function(_self)
			if self.sub ~= nil then
				local value = table.remove(self.sources, 1)
				if not Boolean.toJSBoolean(value) then
					self.sub = nil
					if self.latest ~= nil and self.latest[1] == "next" then
						self:resolve(self.latest[2])
					else
						self:resolve()
					end

					iterateObserversSafely(self.observers, "complete")
				elseif isPromiseLike(value) then -- inferred equivalent call
					value:andThen(function(object)
						self.sub = object:subscribe(self.handlers)
					end)
				else
					self.sub = value:subscribe(self.handlers)
				end
			end
		end,
	}

	function self.cancel(_self, reason)
		self:reject(reason)
		self.sources = {}
		self.handlers:complete()
	end

	self.promise:catch(function() end)

	if typeof(sources) == "function" then
		sources = { Observable.new(sources) }
	end
	if isPromiseLike(sources) then -- inferred equivalent call
		sources:andThen(function(sources)
			self:start(sources)
		end, function(...)
			self.handlers:error(...)
		end)
	else
		self:start(sources)
	end

	return self
end

function Concast:start(sources)
	if self.sub ~= undefined then
		return
	end

	self.sources = Array.from(sources)

	self.handlers:complete()
end

function Concast:deliverLastMessage(observer)
	if Boolean.toJSBoolean(self.latest) then
		local nextOrError = self.latest[1]
		local method = observer[nextOrError]
		if Boolean.toJSBoolean(method) then
			method(observer, self.latest[2])
		end

		if self.sub == nil and nextOrError == "next" and observer.complete ~= nil then
			observer.complete(observer)
		end
	end
end

function Concast:addObserver(observer)
	if not self.observers:has(observer) then
		self:deliverLastMessage(observer)
		self.observers:add(observer)
		self.addCount += 1
	end
end

function Concast:removeObserver(observer, quietly: boolean?)
	if self.observers:delete(observer) then
		self.addCount -= 1
		local addCount = self.addCount
		if addCount < 1 and not quietly then
			self.handlers:error(Error.new("Observable cancelled prematurely"))
		end
	end
end

function Concast:cleanup(callback)
	local called = false
	local observer
	local function once()
		if not called then
			called = true

			self.observers:delete(observer)
			callback()
		end
	end
	observer = { next = once, error = once, complete = once }
	local count = self.addCount
	self:addObserver(observer)

	self.addCount = count
end

function Concast.of(...)
	return Observable.of(Concast, ...)
end

function Concast.from(...)
	return Observable.from(Concast, ...)
end

Concast2.Concast = Concast

fixObservableSubclass(Concast)

return Concast2