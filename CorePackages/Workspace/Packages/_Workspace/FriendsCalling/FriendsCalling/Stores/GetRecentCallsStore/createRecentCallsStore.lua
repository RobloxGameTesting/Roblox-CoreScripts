local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Signals = require(parent.Signals)

local createFriendsCallingStore = require(FriendsCalling.Stores.GetFriendsCallingStore.createFriendsCallingStore)

local function getCallSignature(call): string
	local texts = { call.phase.Name, call.endReason.Name, tostring(call.initiatorUserId) }
	for _, participant in call.participants do
		table.insert(
			texts,
			`{participant.userId}:{participant.status.Name}:{participant.leaveReason}:{participant.error}`
		)
	end

	return table.concat(texts, "|")
end

local function mergeParticipants(call, p)
	if call == nil then
		return p
	end
	local clone = table.clone(p.participants)
	for _, participant in call.participants do
		local found = false
		for _, participant2 in p.participants do
			if participant2.userId == participant.userId then
				found = true
				break
			end
		end
		if not found then
			local clone2 = table.clone(participant)
			if clone2.leaveReason == "None" then
				clone2.leaveReason = "RemovedFromInstance"
			end
			table.insert(clone, clone2)
		end
	end
	local clone2 = table.clone(p)
	clone2.participants = clone
	return clone2
end

local function mergeCallingState(callingState, p)
	if callingState == nil or type(callingState.participants) ~= "table" then
		return p
	end
	local clone = table.clone(callingState.participants)
	if type(p.participants) == "table" then
		for k, participant in p.participants do
			clone[k] = participant
		end
	end
	local clone2 = table.clone(p)
	clone2.participants = clone
	return clone2
end

return function(callback, object, callback2)
	local signal, fn = Signals.createSignal({})

	local byCallId = {}

	local callIdSet = {}

	local function isLive(callId: string): boolean -- 1 equivalent call inferred from this helper
		for _, v in callback(false) do
			if v.callId == callId then
				return true
			end
		end
		return false
	end

	local function record(callId: string, callback)
		if callId == "" then
			return
		end

		local localUserId = callback2()
		local entry = byCallId[callId]
		if entry == nil then
			byCallId[callId] = { localUserId = localUserId }
		elseif entry.localUserId ~= localUserId then
			return
		end

		local clone = { callId = callId, localUserId = localUserId, updatedAt = "" }
		local foundKey
		local list = {}
		for k, v in signal(false) do
			if v.localUserId == localUserId then
				if v.callId == callId then
					clone = table.clone(v)
					foundKey = k
				else
					table.insert(list, v)
				end
			end
		end
		local result = callback(clone)
		if not result and foundKey ~= nil then
			local clone2 = table.clone(signal(false))
			clone2[foundKey] = clone
			fn(clone2)
			return
		end
		clone.updatedAt = DateTime.now():ToIsoDate()

		local list2 = { clone }
		for _, item in list do
			table.insert(list2, item)
		end
		local count = #list2
		while #list2 > 3 and count > 1 do
			if not isLive(list2[count].callId) then -- inferred equivalent call
				table.remove(list2, count)
			end
			count -= 1
		end
		fn(list2)
	end

	local effect = Signals.createEffect(function(p)
		for _, v in callback(p) do
			record(v.callId, function(state): boolean
				local call = state.call
				local call2 = mergeParticipants(call, v)
				state.call = call2

				if state.callingState == nil and not callIdSet[v.callId] then
					callIdSet[v.callId] = true

					local success, result = pcall(function()
						return object:GetCallingState(v.callId)
					end)
					if success and type(result) == "table" and result.status ~= nil then
						state.callingState = result
					end
				end
				return call == nil or getCallSignature(call) ~= getCallSignature(call2)
			end)
		end
	end)

	local onCallingStateChangeConnection = object.OnCallingStateChange:Connect(function(p)
		local callId = p.callId
		if type(callId) ~= "string" then
			return
		end
		record(callId, function(p2): boolean
			p2.callingState = mergeCallingState(p2.callingState, p)
			return true
		end)
	end)

	local function cleanup()
		effect()
		onCallingStateChangeConnection:Disconnect()
	end

	return {
		getRecentCalls = signal,
		cleanup = cleanup,
	}
end