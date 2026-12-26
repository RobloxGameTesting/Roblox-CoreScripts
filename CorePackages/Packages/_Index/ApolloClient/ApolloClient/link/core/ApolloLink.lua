-- 17 of 19 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: split_, the main chunk

local ApolloLink2 = {}
local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Array, Boolean, Error = LuauPolyfill.Array, LuauPolyfill.Boolean, LuauPolyfill.Error

local jsutilsInvariant = require(Package.jsutils.invariant)
local InvariantError = jsutilsInvariant.InvariantError
local invariant = jsutilsInvariant.invariant
local utilities = require(Package.utilities)
local Observable = utilities.Observable

local types = require(script.Parent.types)

local utils = require(script.Parent.Parent.utils)
local validateOperation = utils.validateOperation
local createOperation = utils.createOperation
local transformOperation = utils.transformOperation

local ApolloLink = {}
ApolloLink.__index = ApolloLink

local function passthrough(self, op, forward)
	if Boolean.toJSBoolean(forward) then
		return (forward(op))
	end
	return Observable.of()
end

local function toLink(handler)
	if typeof(handler) == "function" then
		return ApolloLink.new(handler)
	end
	return handler
end

local function isTerminating(link): boolean
	local argumentCount = debug.info(link.request, "a")
	return argumentCount <= 2
end

local LinkError = setmetatable({}, { __index = Error })
LinkError.__index = LinkError

function LinkError.new(message: string?, link)
	local self = Error.new(message)
	self.link = link

	return setmetatable(self, LinkError)
end

function ApolloLink.empty()
	return ApolloLink.new(function(_)
		return Observable.of()
	end)
end

function ApolloLink.from(links)
	if #links == 0 then
		return ApolloLink.empty()
	end
	return (Array.reduce(Array.map(links, toLink, nil), function(object, value)
		return object:concat(value)
	end))
end

function ApolloLink.split_(test, left, callback)
	local leftLink = if typeof(left) == "function" then ApolloLink.new(left) else left

	local rightLink

	if Boolean.toJSBoolean(callback) and callback ~= nil then
		if typeof(callback) == "function" then
			rightLink = ApolloLink.new(callback)
		else
			rightLink = callback
		end
	else
		local apolloLink = ApolloLink.new(passthrough)
		if typeof(apolloLink) == "function" then
			rightLink = ApolloLink.new(apolloLink)
		else
			rightLink = apolloLink
		end
	end

	local info = debug.info(leftLink.request, "a")
	if info <= 2 then
		local info2 = debug.info(rightLink.request, "a")
		if info2 <= 2 then
			return ApolloLink.new(function(self, operation)
				if test(operation) then
					local ref = leftLink:request(operation)
					return Boolean.toJSBoolean(ref) and ref or Observable.of()
				end
				local ref = rightLink:request(operation)
				return Boolean.toJSBoolean(ref) and ref or Observable.of()
			end)
		end
	end

	return ApolloLink.new(function(self, operation, forward)
		if test(operation) then
			local ref = leftLink:request(operation, forward)
			return Boolean.toJSBoolean(ref) and ref or Observable.of()
		end
		local ref = rightLink:request(operation, forward)
		return Boolean.toJSBoolean(ref) and ref or Observable.of()
	end)
end

function ApolloLink.execute(link, operation)
	local ref = link:request(createOperation(operation.context, transformOperation(validateOperation(operation))))
	return Boolean.toJSBoolean(ref) and ref or Observable.of()
end

function ApolloLink.concat_(first, second)
	local firstLink = if typeof(first) == "function" then ApolloLink.new(first) else first

	local argumentCount = debug.info(firstLink.request, "a")
	if argumentCount <= 2 then
		invariant.warn(
			LinkError.new("You are calling concat on a terminating link, which will have no effect", firstLink)
		)
		return firstLink
	end

	local nextLink = if typeof(second) == "function" then ApolloLink.new(second) else second

	local argumentCount = debug.info(nextLink.request, "a")
	if argumentCount <= 2 then
		return ApolloLink.new(function(self, operation)
			local firstRef = firstLink:request(operation, function(op)
				local nextRef = nextLink:request(op)
				return Boolean.toJSBoolean(nextRef) and nextRef or Observable.of()
			end)
			return Boolean.toJSBoolean(firstRef) and firstRef or Observable.of()
		end)
	end

	return ApolloLink.new(function(self, operation, forward)
		local firstRef = firstLink:request(operation, function(op)
			local nextRef = nextLink:request(op, forward)
			return Boolean.toJSBoolean(nextRef) and nextRef or Observable.of()
		end)
		return Boolean.toJSBoolean(firstRef) and firstRef or Observable.of()
	end)
end

function ApolloLink.new(request)
	local self = {}
	if Boolean.toJSBoolean(request) then
		self.request = request
	end
	return setmetatable(self, ApolloLink)
end

function ApolloLink:split(test, left, right)
	return self:concat(ApolloLink.split_(
		test,
		left,
		Boolean.toJSBoolean(right) and right or ApolloLink.new(passthrough)
	))
end

function ApolloLink:concat(second)
	return ApolloLink.concat_(self, second)
end

function ApolloLink:request(operation, forward)
	error(InvariantError.new("request is not implemented"))
end

function ApolloLink:onError(error_, observer)
	if Boolean.toJSBoolean(observer) and observer ~= nil and Boolean.toJSBoolean(observer.error) then
		observer:error(error_)

		return false
	end

	error(error_)
end

function ApolloLink:setOnError(onError)
	self.onError = onError
	return self
end

ApolloLink2.ApolloLink = ApolloLink
return ApolloLink2