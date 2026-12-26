local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local MessageBus = require(parent.MessageBus).MessageBus
local t = require(parent.t)

local v = {
	mid = MessageBus.getMessageId("CoplaySession", "statusChanged"),
	validateParams = t.strictInterface({
		universeId = t.string,
		isCoplaySession = t.boolean,
	}),
}

local function consumeCoplaySession(universeId: string): boolean
	local success, result = pcall(MessageBus.getLast, v)
	if not success or result == nil or result.isCoplaySession ~= true then
		return false
	end
	MessageBus.publish(v, {
		universeId = result.universeId,
		isCoplaySession = false,
	})
	return result.universeId == universeId
end

return consumeCoplaySession