local parent = script.Parent
local parent2 = parent.Parent
local MessageBus = require(parent2.MessageBus)
local messageBus = MessageBus.MessageBus
local t = require(parent2.t)

local PrefetchProtocolTypes = require(script.Parent.PrefetchProtocolTypes)

local PrefetchProtocol = {
	POP_GUID_DESCRIPTOR = {
		fid = messageBus.getMessageId("Prefetch", "popPendingPrefetchGuid"),
		validateParams = t.table,
	},
}

PrefetchProtocol.__index = PrefetchProtocol

function PrefetchProtocol.new(messageBus2)
	local self = {
		messageBus = messageBus2 or messageBus,
	}
	setmetatable(self, PrefetchProtocol)
	return self
end

function PrefetchProtocol:popPendingPrefetchGuid()
	return self.messageBus.call(self.POP_GUID_DESCRIPTOR, {})
end

PrefetchProtocol.default = PrefetchProtocol.new()

return PrefetchProtocol