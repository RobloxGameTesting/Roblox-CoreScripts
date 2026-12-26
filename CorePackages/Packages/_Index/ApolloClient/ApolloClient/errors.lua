-- 2 of 3 functions are the same as in ApolloClient 0.3.13 (Roblox/apollo-client-lua, MIT) and take their names from there; others: the main chunk

local Errors = {}

local parent = script.Parent
local parent2 = parent.Parent
local LuauPolyfill = require(parent2.LuauPolyfill)

local Boolean, Array, Error = LuauPolyfill.Boolean, LuauPolyfill.Array, LuauPolyfill.Error
local toJSBoolean = require(script.Parent.utilities.globals.null).toJSBoolean

local invariant = require(parent.jsutils.invariant).invariant
local DEV = require(parent.utilities).DEV
invariant(typeof(DEV) == "boolean", tostring(DEV))

local GraphQL = require(parent2.GraphQL)

local isNonEmptyArray = require(parent.utilities).isNonEmptyArray

local hasOwnProperty = require(parent.luaUtils.hasOwnProperty)

local ApolloError = setmetatable({}, { __index = Error })
ApolloError.__index = ApolloError

function Errors.isApolloError(message)
	return hasOwnProperty(message, "graphQLErrors")
end

local function generateErrorMessage(err)
	local message = ""

	if
		isNonEmptyArray(err.graphQLErrors) and isNonEmptyArray(err.graphQLErrors)
		or isNonEmptyArray(err.clientErrors)
	then
		local errors = Array.concat(
			Boolean.toJSBoolean(err.graphQLErrors) and err.graphQLErrors or {},
			Boolean.toJSBoolean(err.clientErrors) and err.clientErrors or {}
		)
		for _, error_ in pairs(errors) do
			local errorMessage
			if toJSBoolean(error_) then
				errorMessage = error_.message
			else
				errorMessage = "Error message not found."
			end

			message ..= ("%s\n"):format(errorMessage)
		end
	end
	if err.networkError ~= nil then
		local networkError = err.networkError
		local message_
		if typeof(networkError) == "string" then
			message_ = networkError
		elseif networkError.message then
			message_ = networkError.message
		else
			message_ = networkError.error
		end
		message ..= ("%s\n"):format(message_)
	end

	message = string.gsub(message, "\n$", "")
	return message
end

function ApolloError.new(ref)
	local graphQLErrors = ref.graphQLErrors
	local clientErrors = ref.clientErrors
	local networkError = ref.networkError
	local errorMessage = ref.errorMessage
	local extraInfo = ref.extraInfo

	local self = Error.new(errorMessage)
	self.graphQLErrors = Boolean.toJSBoolean(graphQLErrors) and graphQLErrors or {}
	self.clientErrors = Boolean.toJSBoolean(clientErrors) and clientErrors or {}
	self.networkError = Boolean.toJSBoolean(networkError) and networkError or nil
	self.message = Boolean.toJSBoolean(errorMessage) and errorMessage or generateErrorMessage(self)
	self.extraInfo = extraInfo

	return setmetatable(self, ApolloError)
end

Errors.ApolloError = ApolloError

return Errors