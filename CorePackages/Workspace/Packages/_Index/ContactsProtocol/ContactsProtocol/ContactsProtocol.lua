local parent = script.Parent
local parent2 = parent.Parent
local MessageBus = require(parent2.MessageBus)
local messageBus = MessageBus.MessageBus
local Promise = require(parent2.Promise)
local t = require(parent2.t)

local ContactsProtocolTypes = require(script.Parent.ContactsProtocolTypes)

local validateParams = t.strictInterface({
	firstName = t.optional(t.string),
	lastName = t.optional(t.string),
	phoneNumbers = t.optional(t.table),
})

local ContactsProtocol = {
	GET_CONTACTS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "ContactsProtocol",
		methodName = "getContacts",
		validateParams = t.table,
	},
	GET_CONTACTS_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "ContactsProtocol",
		methodName = "getContacts",
		validateParams = validateParams,
	},
	SUPPORTS_CONTACTS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR = {
		protocolName = "ContactsProtocol",
		methodName = "SupportsContacts",
		validateParams = t.table,
	},
	SUPPORTS_CONTACTS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = {
		protocolName = "ContactsProtocol",
		methodName = "SupportsContacts",
		validateParams = t.table,
	},
}
ContactsProtocol.__index = ContactsProtocol

function ContactsProtocol.new()
	return setmetatable({ subscriber = messageBus.Subscriber.new() }, ContactsProtocol)
end

function ContactsProtocol:getContacts()
	local promise = Promise.new(function(resolve, _)
		local GET_CONTACTS_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.GET_CONTACTS_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(
			GET_CONTACTS_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			function(p)
				self.subscriber:unsubscribeToProtocolMethodResponse(GET_CONTACTS_REQUEST_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
				resolve(p)
			end
		)
	end)

	messageBus.publishProtocolMethodRequest(
		self.GET_CONTACTS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ includeVariable = false },
		{}
	)

	return promise
end

function ContactsProtocol:supportsContacts()
	local promise = Promise.new(function(resolve, _)
		local SUPPORTS_CONTACTS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR = self.SUPPORTS_CONTACTS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR
		self.subscriber:subscribeProtocolMethodResponse(
			SUPPORTS_CONTACTS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR,
			function(p)
				self.subscriber:unsubscribeToProtocolMethodResponse(SUPPORTS_CONTACTS_PROTOCOL_METHOD_RESPONSE_DESCRIPTOR)
				resolve(p.support)
			end
		)
	end)

	messageBus.publishProtocolMethodRequest(
		self.SUPPORTS_CONTACTS_PROTOCOL_METHOD_REQUEST_DESCRIPTOR,
		{ includeStatus = false },
		{}
	)
	return promise
end

ContactsProtocol.default = ContactsProtocol.new()

return ContactsProtocol