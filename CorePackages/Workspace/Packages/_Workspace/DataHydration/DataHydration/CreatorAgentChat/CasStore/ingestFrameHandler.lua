local AcpProtocol = require(script.Parent.Parent.Acp.AcpProtocol)
local createTurnHandle = require(script.Parent.Parent.createTurnHandle)
local types = require(script.Parent.Parent.types)

local function ingestFrame(data, data2, p)
	assert(
		data2 and (data2.kind == "notification" or data2.kind == "response"),
		"ingestFrame requires an IncomingFrame"
	)

	local activeTurn

	if data2.kind == "notification" then
		local sessionId = data2.notification.params and data2.notification.params.sessionId
		if typeof(sessionId) ~= "string" or sessionId == "" then
			warn(("[CAS] dropped notification without sessionId: %s"):format(data2.notification.method))
			return
		end

		if data2.notification.method == AcpProtocol.Notifications.SessionUpdate then
			local update = data2.notification.params and data2.notification.params.update
			local sequenceNumber = if p ~= nil then p.sequenceNumber else nil
			if update ~= nil and typeof(sequenceNumber) == "number" then
				local session = data.getSessionByCasSessionId(sessionId)
				if session == nil then
					local universeId = data2.notification.params and data2.notification.params.universeId
					if typeof(universeId) == "number" then
						session = data.getSessionForProject(universeId, nil, sessionId)
					end
				end
				if session ~= nil then
					session.ingestRealtimeUpdate(update, sequenceNumber)
				end
			end
		end

		activeTurn = data.getActiveTurnBySession(sessionId)
		if activeTurn == nil then
			return
		end
	else
		local id = data2.response.id
		if id == nil then
			warn("[CAS] dropped response frame with no id")
			return
		end
		local text = tostring(id)
		activeTurn = data.getActiveTurnByRequestId(text)
		if activeTurn == nil then
			data.logger:debug(`[CAS] no active handle for response id={text}`)
			return
		end
	end

	if activeTurn == nil then
		return
	end

	activeTurn.dispatchFrame(data2, p)
	if activeTurn.isDone() then
		data.onTurnDone(activeTurn)
	end
end

return { ingestFrame = ingestFrame }