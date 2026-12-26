local MessageBusService = game:GetService("MessageBusService")

local MessageBusTypes = require(script.Parent.MessageBusTypes)

local defineFastFlag = game:DefineFastFlag("DisableMessageBusUnSubscribeError", false)

local defineFastFlag2 = game:DefineFastFlag("EnableMessageBusUnSubscribeErrorTelemetry", false)

local MessageBus = ({})
MessageBus.__index = MessageBus

function MessageBus.publish(p, p2)
	assert(p.validateParams(p2))
	MessageBusService:Publish(p.mid, p2)
end

function MessageBus.publishProtocolMethodRequest(data, p, body)
	assert(data.validateParams(p))
	MessageBusService:PublishProtocolMethodRequest(data.protocolName, data.methodName, p, body)
end

function MessageBus.publishProtocolMethodResponse(data, p, p2: number, p3)
	assert(data.validateParams(p))
	MessageBusService:PublishProtocolMethodResponse(
		data.protocolName,
		data.methodName,
		p,
		p2,
		p3
	)
end

function MessageBus.getLast(p)
	local last = MessageBusService:GetLast(p.mid)
	if last == nil then
		return nil
	end
	assert(p.validateParams(last))
	return last
end

function MessageBus.getMessageId(a: string, b: string)
	return MessageBusService:GetMessageId(a, b)
end

function MessageBus.getProtocolMethodRequestMessageId(protocolName: string, methodName: string)
	return MessageBusService:GetProtocolMethodRequestMessageId(protocolName, methodName)
end

function MessageBus.getProtocolMethodResponseMessageId(protocolName: string, methodName: string)
	return MessageBusService:GetProtocolMethodResponseMessageId(protocolName, methodName)
end

function MessageBus.call(p, p2)
	assert(p.validateParams(p2))
	return MessageBusService:Call(p.fid, p2)
end

local Subscriber = ({})
Subscriber.__index = Subscriber

function Subscriber.new()
	return setmetatable({ connections = {} }, Subscriber)
end

function Subscriber:getSubscriptionCount()
	local count = 0
	for _ in pairs(self.connections) do
		count += 1
	end
	return count
end

function Subscriber:subscribe(p, callback, flag: boolean?, flag2: boolean?)
	local v = flag == nil or flag
	local v2 = flag2 ~= nil and flag2
	local mid = p.mid
	local connection = self.connections[mid]
	if connection ~= nil then
		self:unsubscribe(p)
	end
	local connection2 = MessageBusService:Subscribe(mid, callback, v2, v)
	self.connections[mid] = connection2
end

function Subscriber:subscribeProtocolMethodRequest(p, callback, flag: boolean?, flag2: boolean?)
	local v = flag == nil or flag
	local v2 = flag2 ~= nil and flag2
	local protocolName = p.protocolName
	local methodName = p.methodName
	local protocolMethodRequestMessageId = MessageBus.getProtocolMethodRequestMessageId(protocolName, methodName)
	local connection = self.connections[protocolMethodRequestMessageId]
	if connection ~= nil then
		self:unsubscribeWithMsgId(protocolMethodRequestMessageId)
	end
	local connection2 = MessageBusService:SubscribeToProtocolMethodRequest(protocolName, methodName, callback, v2, v)
	self.connections[protocolMethodRequestMessageId] = connection2
end

function Subscriber:subscribeProtocolMethodResponse(p, callback, flag: boolean?, flag2: boolean?)
	local v = flag == nil or flag
	local v2 = flag2 ~= nil and flag2
	local protocolName = p.protocolName
	local methodName = p.methodName
	local protocolMethodResponseMessageId = MessageBus.getProtocolMethodResponseMessageId(protocolName, methodName)
	local connection = self.connections[protocolMethodResponseMessageId]
	if connection ~= nil then
		self:unsubscribeWithMsgId(protocolMethodResponseMessageId)
	end
	local connection2 = MessageBusService:SubscribeToProtocolMethodResponse(protocolName, methodName, callback, v2, v)
	self.connections[protocolMethodResponseMessageId] = connection2
end

function Subscriber:unsubscribeToProtocolMethodRequest(p)
	self:unsubscribeWithMsgId(MessageBusService:GetProtocolMethodRequestMessageId(p.protocolName, p.methodName))
end

function Subscriber:unsubscribeToProtocolMethodResponse(p)
	self:unsubscribeWithMsgId(MessageBusService:GetProtocolMethodResponseMessageId(p.protocolName, p.methodName))
end

function Subscriber:unsubscribe(p)
	self:unsubscribeWithMsgId(p.mid)
end

function Subscriber:unsubscribeWithMsgId(key: string)
	local connection = self.connections[key]
	if connection == nil then
		if defineFastFlag then
			if defineFastFlag2 then
				local v = {
					eventType = "RobloxTelemetry",
					config = {
						eventName = "MessageBusErrorEvent",
						backends = { "Points" },
						throttlingPercentage = 10000,

						lastUpdated = { 24, 11, 20 },
						description = 'Report MessageBus errors to Points"',
						links = "",
					},
					data = {
						standardizedFields = nil,
						customFields = {
							err = "unsubscribing from a message id not subscribed to: " .. key,
						},
						eventContext = nil,
					},
				}

				MessageBusService:Call("Telemetry.logEventFromLua", v)
			end

			return
		end
		error("unsubscribing from a message id not subscribed to: " .. key)
	end

	self.connections[key] = nil
	connection:Disconnect()
end

function Subscriber:unsubscribeFromAllMessages()
	for k, connection in pairs(self.connections) do
		self.connections[k] = nil
		connection:Disconnect()
	end
end

MessageBus.Subscriber = Subscriber

return MessageBus