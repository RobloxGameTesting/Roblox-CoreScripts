local NotificationService = game:GetService("NotificationService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local RealtimeDelivery = require(parent.RealtimeDelivery)

local AcpProtocol = require(script.Parent.AcpProtocol)
local Debug = require(script.Parent.Parent.debug)
local parseFrame = require(script.Parent.parseFrame)
local FFlagBuildExperiencePromptQueue = require(script.Parent.Parent.FFlagBuildExperiencePromptQueue)
local types = require(script.Parent.Parent.types)

local robloxEventReceiver
local count = 0
local fn
local framesReceivedCount = 0

local function isConnectionState(value): boolean -- 2 equivalent calls inferred from this helper
	return typeof(value) == "EnumItem" and value.EnumType == Enum.ConnectionState
end

local function previewString(text: string): string -- 3 equivalent calls inferred from this helper
	if #text <= 4000 then
		return text
	end
	return string.sub(text, 1, 4000) .. "…"
end

local function summarizeDetail(value, detailType)
	if typeof(value) == "string" then
		return {
			shape = "string",
			length = #value,
			preview = previewString(value), -- inferred equivalent call
			detailType = detailType,
		}
	end
	if typeof(value) ~= "table" then
		return {
			shape = typeof(value),
			value = tostring(value),
			detailType = detailType,
		}
	end

	local keys = {}
	for key in value do
		table.insert(keys, key)
	end
	table.sort(keys)

	return {
		shape = "table",
		keys = keys,
		detailType = detailType,
	}
end

local function extractRawFrame(value)
	if typeof(value) == "string" then
		return value
	end
	if typeof(value) ~= "table" then
		return nil
	end
	for _, key in { "frame", "payload", "message", "data", "body" } do
		local entry = value[key]
		if typeof(entry) == "string" and entry ~= "" then
			return entry
		end
	end
	return nil
end

local function extractRtnSequenceNumber(value) -- 2 equivalent calls inferred from this helper
	if typeof(value) ~= "table" then
		return nil
	end
	return value.sequence_number
end

local function describeParsedFrame(frame)
	if typeof(frame) ~= "table" then
		return { kind = "unknown" }
	end
	if frame.kind == "notification" and typeof(frame.notification) == "table" then
		local state = {
			kind = "notification",
			method = frame.notification.method,
		}
		local params = frame.notification.params
		if typeof(params) == "table" then
			state.sessionId = params.sessionId
			local update = params.update
			if typeof(update) == "table" then
				if typeof(update.sessionUpdate) == "string" then
					state.sessionUpdate = update.sessionUpdate
				end
				if update.sessionUpdate == "state_change" then
					state.state = update.state
					state.stopReason = update.stop_reason
				end
			end
		end
		return state
	end
	if frame.kind == "response" and typeof(frame.response) == "table" then
		return {
			kind = "response",
			id = frame.response.id,
			hasError = typeof(frame.response.error) == "table",
		}
	end

	return { kind = frame.kind }
end

local function onCapConnectionState(p, connectionState, sequenceNumber, seqByNamespace)
	if FFlagBuildExperiencePromptQueue and p.noteRtnConnectionState ~= nil then
		p.noteRtnConnectionState(connectionState.Name)
	end
	Debug.log("info", "CAP RTN connection state", {
		namespace = AcpProtocol.CapRtnNamespace,
		connectionState = tostring(connectionState),
		sequenceNumber = sequenceNumber,
		seqByNamespace = seqByNamespace,
	})
end

local function onSignalRConnectionState(connectionState, sequenceNumber, dict)
	local capSequenceNumber = if typeof(dict) == "table" then dict[AcpProtocol.CapRtnNamespace] else nil
	Debug.log("info", "SignalR connection state", {
		connectionState = tostring(connectionState),
		sequenceNumber = sequenceNumber,
		capNamespace = AcpProtocol.CapRtnNamespace,
		capSequenceNumber = capSequenceNumber,
	})
end

local function onCapEvent(p, value, detailType)
	framesReceivedCount += 1
	local messageIndex = framesReceivedCount

	Debug.log("info", "CAP RTN message received", {
		namespace = AcpProtocol.CapRtnNamespace,
		messageIndex = messageIndex,
		sequenceNumber = extractRtnSequenceNumber(value), -- inferred equivalent call
		summary = summarizeDetail(value, detailType),
	})

	local rawFrame = extractRawFrame(value)
	if rawFrame == nil then
		Debug.log("warn", "CAP RTN message has no parseable frame field", {
			namespace = AcpProtocol.CapRtnNamespace,
			messageIndex = messageIndex,
			summary = summarizeDetail(value, detailType),
			hint = "Expected string body or table key frame|payload|message|data|body",
		})
		return
	end

	Debug.log("info", "CAP RTN raw frame", {
		namespace = AcpProtocol.CapRtnNamespace,
		messageIndex = messageIndex,
		length = #rawFrame,
		preview = previewString(rawFrame), -- inferred equivalent call
	})

	local frame = parseFrame(rawFrame)
	if frame == nil then
		Debug.log("warn", "CAP frame dropped (parseFrame returned nil)", {
			messageIndex = messageIndex,
			preview = previewString(rawFrame), -- inferred equivalent call
			hint = "Expected JSON-RPC notification or response",
		})
		return
	end

	local parsed = describeParsedFrame(frame)
	Debug.log("info", "CAP frame ingested", {
		messageIndex = messageIndex,
		parsed = parsed,
	})
	p.ingestFrame(frame, {
		sequenceNumber = extractRtnSequenceNumber(value), -- inferred equivalent call
	})

	if frame.kind == "response" then
		Debug.log("info", "CAP response ingested", {
			messageIndex = messageIndex,
			parsed = parsed,
		})
		return
	end

	local sessionId = parsed.sessionId
	local function logTurnSnapshot(text: string)
		if typeof(sessionId) ~= "string" then
			return
		end
		local activeTurnHandle = p.getActiveTurnHandle(sessionId)
		if activeTurnHandle == nil then
			return
		end
		Debug.log("info", text, {
			messageIndex = messageIndex,
			turn = Debug.formatTurnState(activeTurnHandle.state(false)),
		})
	end

	if parsed.sessionUpdate == "agent_message_chunk" or parsed.sessionUpdate == "state_change" then
		logTurnSnapshot(`CAP turn state after {parsed.sessionUpdate}`)
	end
end

local function onNamespaceSignal(p, connectionState, sequenceNumber, seqByNamespace) -- 1 equivalent call inferred from this helper
	if isConnectionState(connectionState) then -- inferred equivalent call
		onCapConnectionState(p, connectionState, sequenceNumber, seqByNamespace)
		return
	end

	onCapEvent(p, connectionState, sequenceNumber)
end

local function ensureReceiver() -- 1 equivalent call inferred from this helper
	if robloxEventReceiver == nil then
		robloxEventReceiver = RealtimeDelivery.RobloxEventReceiver.new(NotificationService)
	end
end

local function subscribeCapNamespace(p)
	local capRtnNamespace = AcpProtocol.CapRtnNamespace
	Debug.log("info", "listening on CAP RTN namespace (SignalR topic)", {
		namespace = capRtnNamespace,
		via = "NotificationService.RobloxEventReceived + RobloxConnectionChanged",
	})

	local connection = robloxEventReceiver:observeEvent(
		capRtnNamespace,
		function(connectionState, sequenceNumber, seqByNamespace)
			onNamespaceSignal(p, connectionState, sequenceNumber, seqByNamespace) -- inferred equivalent call
		end
	)

	local connection2 = robloxEventReceiver:observeEvent("signalR", function(signalR, sequenceNumber, p)
		if isConnectionState(signalR) then -- inferred equivalent call
			onSignalRConnectionState(signalR, sequenceNumber, p)
		end
	end)

	return function()
		connection:Disconnect()
		connection2:Disconnect()
	end
end

local function wireCapDelivery(p)
	ensureReceiver() -- inferred equivalent call

	count += 1
	if fn == nil then
		framesReceivedCount = 0
		fn = subscribeCapNamespace(p)
		Debug.log("info", "CAP RTN listener active — waiting for SignalR posts", {
			namespace = AcpProtocol.CapRtnNamespace,
		})
	end

	return function()
		count -= 1
		if count <= 0 and fn then
			fn()
			fn = nil
			count = 0
			Debug.log("info", "CAP RTN listener stopped", {
				namespace = AcpProtocol.CapRtnNamespace,
				framesReceivedCount = framesReceivedCount,
			})
		end
	end
end

return wireCapDelivery