-- 4 of 5 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local OperationData2 = {}
local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local LuauPolyfill = require(parent.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean

local GraphQL = require(parent.GraphQL)

local equal = require(Package.jsutils.equal)
local invariant = require(Package.jsutils.invariant).invariant
local core = require(script.Parent.Parent.Parent.core)

local parser2 = require(script.Parent.Parent.parser)

local parser = parser2.parser
local operationName = parser2.operationName
local types = require(script.Parent.Parent.types.types)

local OperationData = {}
OperationData.__index = OperationData

function OperationData.new(options, context)
	local self = {}
	self.options = Boolean.toJSBoolean(options) and options or {}
	self.context = Boolean.toJSBoolean(context) and context or {}
	return setmetatable(self, OperationData)
end

function OperationData:getOptions()
	return self.options
end

function OperationData:setOptions(newOptions, storePrevious: boolean?)
	if storePrevious == nil then
		storePrevious = false
	end
	if storePrevious and not equal(self.options, newOptions) then
		self.previousOptions = self.options
	end
	self.options = newOptions
end

function OperationData:unmount()
	self.isMounted = false
end

function OperationData:refreshClient()
	local client = Boolean.toJSBoolean(
		if Boolean.toJSBoolean(self.options) then self.options.client else self.options
	) and (if Boolean.toJSBoolean(self.options) then self.options.client else self.options)
	if not client then
		if Boolean.toJSBoolean(self.context) then
			client = self.context.client
		else
			client = self.context
		end
	end

	invariant(
		Boolean.toJSBoolean(client),
		'Could not find "client" in the context or passed in as an option. Wrap the root component in an <ApolloProvider>, or pass an ApolloClient instance in via options.'
	)

	local isNew = false
	if client ~= self.client then
		isNew = true
		self.client = client
		self:cleanup()
	end
	return { client = self.client, isNew = isNew }
end

function OperationData:verifyDocumentType(document, type_)
	local operation = parser(document)
	local requiredOperationName = operationName(type_)
	local usedOperationName = operationName(operation.type)
	invariant(
		operation.type == type_,
		("Running a %s requires a graphql "):format(requiredOperationName)
			.. ("%s, but a %s was used instead."):format(requiredOperationName, usedOperationName)
	)
end

OperationData2.OperationData = OperationData

return OperationData2