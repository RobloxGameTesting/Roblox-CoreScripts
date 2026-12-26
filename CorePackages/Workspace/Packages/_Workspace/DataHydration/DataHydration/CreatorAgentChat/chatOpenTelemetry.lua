local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local signal, fn = Signals.createSignal(nil)

local function updateOpenChat(chatOpenId: string, universeId: number?, sessionId: string?)
	local result = signal(false)
	if
		result ~= nil
		and result.chatOpenId == chatOpenId
		and (result.universeId ~= universeId or result.sessionId ~= sessionId)
	then
		fn(table.freeze({ chatOpenId = chatOpenId, universeId = universeId, sessionId = sessionId }))
	end
end

local ChatOpenTelemetry = {}

function ChatOpenTelemetry.open(chatOpenId: string, universeId: number?)
	local result = signal(false)
	if result == nil or result.chatOpenId ~= chatOpenId then
		fn(table.freeze({ chatOpenId = chatOpenId, universeId = universeId }))
	end
end

function ChatOpenTelemetry.close(chatOpenId: string)
	local result = signal(false)
	if result ~= nil and result.chatOpenId == chatOpenId then
		fn(nil)
	end
end

function ChatOpenTelemetry.setUniverseId(chatOpenId: string, universeId: number?)
	local result = signal(false)
	updateOpenChat(chatOpenId, universeId, if result ~= nil then result.sessionId else nil)
end

function ChatOpenTelemetry.setSessionId(chatOpenId: string, sessionId: string?)
	local result = signal(false)
	updateOpenChat(chatOpenId, if result ~= nil then result.universeId else nil, sessionId)
end

function ChatOpenTelemetry.getChatOpenId()
	local result = signal(false)
	return if result ~= nil then result.chatOpenId else nil
end

function ChatOpenTelemetry.getSessionId()
	local result = signal(false)
	return if result ~= nil then result.sessionId else nil
end

function ChatOpenTelemetry.getChatOpenIdForUniverse(universeId: number?)
	local result = signal(false)
	return if result ~= nil and result.universeId == universeId then result.chatOpenId else nil
end

function ChatOpenTelemetry.resolveEventIds(chatOpenId: string?, sessionId: string?, universeId: number?)
	local result = signal(false)
	if result == nil then
		return chatOpenId, nil
	end
	local v
	if chatOpenId ~= nil then
		v = chatOpenId == result.chatOpenId
	elseif sessionId ~= nil then
		v = sessionId == result.sessionId
	elseif universeId ~= nil then
		v = universeId == result.universeId
	else
		v = result.universeId == nil
	end
	if not v then
		return chatOpenId, nil
	end
	return result.chatOpenId, result.sessionId
end

return ChatOpenTelemetry