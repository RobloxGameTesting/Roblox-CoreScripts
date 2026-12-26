local parent = script.Parent
local parent2 = parent.Parent

local MessageBus = require(parent2.MessageBus)
local messageBus = MessageBus.MessageBus
local Promise = require(parent2.Promise)
local t = require(parent2.t)

local getFFlagLuaIdentityProtocol = require(script.Parent.Flags.getFFlagLuaIdentityProtocol)
local GetFFlagLuaIdentityGetSMSOTP = require(parent2.SharedFlags).GetFFlagLuaIdentityGetSMSOTP
local GetFFlagLuaIdentityGetPhoneNumber = require(parent2.SharedFlags).GetFFlagLuaIdentityGetPhoneNumber
local GetFFlagLuaIdentityVerifySNA = require(parent2.SharedFlags).GetFFlagLuaIdentityVerifySNA
local IdentityProtocolTypes = require(script.Parent.IdentityProtocolTypes)

local validateParams = t.strictInterface({ result = t.optional(t.string) })

local IdentityProtocol = {
	GET_PHONE_NUMBER_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "getPhoneNumber",
		validateParams = t.table,
	},
	GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "getPhoneNumber",
		validateParams = validateParams,
	},
	SUPPORTS_GET_PHONE_NUMBER_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "supportsGetPhoneNumber",
		validateParams = t.table,
	},
	SUPPORTS_GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "supportsGetPhoneNumber",
		validateParams = t.table,
	},
	GET_SMS_OTP_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "getSMSOTP",
		validateParams = t.table,
	},
	GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "getSMSOTP",
		validateParams = validateParams,
	},
	SUPPORTS_GET_SMS_OTP_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "supportsGetSMSOTP",
		validateParams = t.table,
	},
	SUPPORTS_GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "supportsGetSMSOTP",
		validateParams = t.table,
	},
	SUPPORTS_VERIFY_SNA_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "supportsVerifySNA",
		validateParams = t.table,
	},
	SUPPORTS_VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "supportsVerifySNA",
		validateParams = t.table,
	},
	VERIFY_SNA_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "verifySNA",
		validateParams = t.table,
	},
	VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "IdentityProtocol",
		methodName = "verifySNA",
		validateParams = t.table,
	},
}
IdentityProtocol.__index = IdentityProtocol

function IdentityProtocol.new()
	return setmetatable({ subscriber = messageBus.Subscriber.new() }, IdentityProtocol)
end

function IdentityProtocol:supportsVerifySNA()
	if not getFFlagLuaIdentityProtocol() or not GetFFlagLuaIdentityVerifySNA() then
		return Promise.resolve(false)
	end

	local promise = Promise.new(function(resolve, _)
		local SUPPORTS_VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR = self.SUPPORTS_VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(SUPPORTS_VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(SUPPORTS_VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p.support)
		end)
	end)

	messageBus.publishProtocolMethodRequest(self.SUPPORTS_VERIFY_SNA_METHOD_REQUEST_DESCRIPTOR, {}, {})

	return promise
end

function IdentityProtocol:verifySNA(p)
	if not getFFlagLuaIdentityProtocol() or not GetFFlagLuaIdentityVerifySNA() then
		return Promise.resolve(false)
	end

	local promise = Promise.new(function(resolve, _)
		local VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR = self.VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(VERIFY_SNA_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p.result)
		end)
	end)

	messageBus.publishProtocolMethodRequest(self.VERIFY_SNA_METHOD_REQUEST_DESCRIPTOR, p, {})

	return promise
end

function IdentityProtocol:getPhoneNumber()
	if not getFFlagLuaIdentityProtocol() or not GetFFlagLuaIdentityGetPhoneNumber() then
		return Promise.resolve()
	end
	local promise = Promise.new(function(resolve, _)
		local GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR = self.GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p.result)
		end)
	end)

	messageBus.publishProtocolMethodRequest(
		self.GET_PHONE_NUMBER_METHOD_REQUEST_DESCRIPTOR,
		{ includeStatus = false },
		{}
	)
	return promise
end

function IdentityProtocol:supportsGetPhoneNumber()
	if not getFFlagLuaIdentityProtocol() or not GetFFlagLuaIdentityGetPhoneNumber() then
		return Promise.resolve()
	end

	local promise = Promise.new(function(resolve, _)
		local SUPPORTS_GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR = self.SUPPORTS_GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(
			SUPPORTS_GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR,
			function(p)
				self.subscriber:unsubscribeToProtocolMethodResponse(SUPPORTS_GET_PHONE_NUMBER_METHOD_RESPONSE_DESCRIPTOR)
				resolve(p.support)
			end
		)
	end)
	messageBus.publishProtocolMethodRequest(
		self.SUPPORTS_GET_PHONE_NUMBER_METHOD_REQUEST_DESCRIPTOR,
		{ includeStatus = false },
		{}
	)
	return promise
end

function IdentityProtocol:getSMSOTP()
	if not getFFlagLuaIdentityProtocol() or not GetFFlagLuaIdentityGetSMSOTP() then
		return Promise.resolve()
	end
	local promise = Promise.new(function(resolve, _)
		local GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR = self.GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p.result)
		end)
	end)

	messageBus.publishProtocolMethodRequest(
		self.GET_SMS_OTP_METHOD_REQUEST_DESCRIPTOR,
		{ includeStatus = false },
		{}
	)
	return promise
end

function IdentityProtocol:supportsGetSMSOTP()
	if not getFFlagLuaIdentityProtocol() or not GetFFlagLuaIdentityGetSMSOTP() then
		return Promise.resolve()
	end

	local promise = Promise.new(function(resolve, _)
		local SUPPORTS_GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR = self.SUPPORTS_GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(SUPPORTS_GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(SUPPORTS_GET_SMS_OTP_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p.support)
		end)
	end)
	messageBus.publishProtocolMethodRequest(
		self.SUPPORTS_GET_SMS_OTP_METHOD_REQUEST_DESCRIPTOR,
		{ includeStatus = false },
		{}
	)
	return promise
end

IdentityProtocol.default = IdentityProtocol.new()

return IdentityProtocol