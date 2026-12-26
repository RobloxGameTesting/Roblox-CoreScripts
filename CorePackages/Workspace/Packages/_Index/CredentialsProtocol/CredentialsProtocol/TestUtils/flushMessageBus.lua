local CredentialsProtocol = script:FindFirstAncestor("CredentialsProtocol")
local parent = CredentialsProtocol.Parent

local MessageBus = require(parent.MessageBus).MessageBus

local v = {
	mid = MessageBus.getMessageId("CredentialsProtocolTest", "flush"),
	validateParams = function(): boolean
		return true
	end,
}

local function flushMessageBus()
	local bindableEvent = Instance.new("BindableEvent")
	local subscriber = MessageBus.Subscriber.new()
	subscriber:subscribe(v, function()
		bindableEvent:Fire()
	end, false)
	MessageBus.publish(v, {})
	bindableEvent.Event:Wait()
	subscriber:unsubscribeFromAllMessages()
	bindableEvent:Destroy()
end

return flushMessageBus