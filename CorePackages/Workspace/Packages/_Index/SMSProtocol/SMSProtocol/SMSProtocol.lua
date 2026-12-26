local parent = script.Parent
local parent2 = parent.Parent

local MessageBus = require(parent2.MessageBus)
local messageBus = MessageBus.MessageBus
local Promise = require(parent2.Promise)
local t = require(parent2.t)

local SMSProtocolTypes = require(script.Parent.SMSProtocolTypes)

local validateParams = t.strictInterface({ sent = t.optional(t.boolean) })

local validateParams2 = t.strictInterface({
	address = t.string,
	message = t.string,
})

local SMSProtocol = {
	SEND_SMS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "SMSProtocol",
		methodName = "sendSMS",
		validateParams = validateParams2,
	},
	SEND_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "SMSProtocol",
		methodName = "sendSMS",
		validateParams = validateParams,
	},
	SUPPORTS_SMS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "SMSProtocol",
		methodName = "supportsSMS",
		validateParams = t.table,
	},
	SUPPORTS_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "SMSProtocol",
		methodName = "supportsSMS",
		validateParams = t.table,
	},
}
SMSProtocol.__index = SMSProtocol

function SMSProtocol.new()
	return setmetatable({ subscriber = messageBus.Subscriber.new() }, SMSProtocol)
end

function SMSProtocol:sendSMS(p)
	local promise = Promise.new(function(resolve, _)
		local SEND_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SEND_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(SEND_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(SEND_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p)
		end)
	end)

	messageBus.publishProtocolMethodRequest(self.SEND_SMS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR, p, {})

	return promise
end

function SMSProtocol:supportsSMS()
	local promise = Promise.new(function(resolve, _)
		local SUPPORTS_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SUPPORTS_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(SUPPORTS_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR, function(p)
			self.subscriber:unsubscribeToProtocolMethodResponse(SUPPORTS_SMS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
			resolve(p.support)
		end)
	end)
	messageBus.publishProtocolMethodRequest(
		self.SUPPORTS_SMS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ includeStatus = false },
		{}
	)
	return promise
end

SMSProtocol.default = SMSProtocol.new()

return SMSProtocol