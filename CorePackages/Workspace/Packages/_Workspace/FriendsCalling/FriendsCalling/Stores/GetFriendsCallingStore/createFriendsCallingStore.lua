local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local Signals = require(parent.Signals)

local FFlagFriendsCallingCallEndedSnackbar = require(FriendsCalling.Flags.FFlagFriendsCallingCallEndedSnackbar)
local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local logFriendsCallingTelemetry = require(FriendsCalling.Telemetry.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)
local Logger = require(FriendsCalling.Logger)
local isRingingForSomeoneElse = require(FriendsCalling.Utils.isRingingForSomeoneElse)

local FriendsCallingEndReason = Enum.FriendsCallingEndReason
local FriendsCallingParticipantStatus = Enum.FriendsCallingParticipantStatus
local FriendsCallingPhase = Enum.FriendsCallingPhase

local endReasonSet = {
	[FriendsCallingEndReason.Failed] = true,
	[FriendsCallingEndReason.RemoteHangup] = true,
}

local propertySet = {
	Phase = true,
	EndReason = true,
	IsDeafened = true,
	ConversationId = true,
}

local function traceValue(value) -- 8 equivalent calls inferred from this helper
	if typeof(value) == "EnumItem" then
		return value.Name
	end
	if typeof(value) == "table" then
		local name = value.Name
		if typeof(name) == "string" then
			return name
		end
	end
	return tostring(value)
end

local function callIdOf(instance) -- 6 equivalent calls inferred from this helper
	local callId = instance.CallId
	return if typeof(callId) == "string" then callId else ""
end

local function participantCount(instance) -- 2 equivalent calls inferred from this helper
	local count = 0
	for _, child in instance:GetChildren() do
		if child.ClassName == "FriendsCallingParticipant" then
			count += 1
		end
	end
	return count
end

local function readParticipant(child) -- 1 equivalent call inferred from this helper
	return {
		userId = child.UserId,
		status = child.Status,
		leaveReason = child.LeaveReason.Name,
		volume = child.Volume,
		isLocalMuted = child.IsLocalMuted,
		isSpeaking = child.IsSpeaking,
		error = child.Error.Name,
	}
end

local function readCall(instance)
	local participants = {}
	for _, child in instance:GetChildren() do
		if child.ClassName == "FriendsCallingParticipant" then
			table.insert(participants, readParticipant(child)) -- inferred equivalent call
		end
	end

	return {
		callId = instance.CallId,
		phase = instance.Phase,
		initiatorUserId = instance.InitiatorUserId,
		endReason = instance.EndReason,
		volume = instance.Volume,
		isDeafened = instance.IsDeafened,

		conversationId = tostring(instance.ConversationId),
		participants = participants,
	}
end

local function isCurrentCandidate(call): boolean -- 1 equivalent call inferred from this helper
	return call.phase ~= FriendsCallingPhase.Ended and not isRingingForSomeoneElse(call)
end

local function disconnectObservedCall(item)
	for _, connection in item.connections do
		connection:Disconnect()
	end
	for _, participantConnection in item.participantConnections do
		participantConnection:Disconnect()
	end
end

return function(instance)
	local signal, fn = Signals.createSignal({})
	local signal2, fn2 = Signals.createSignal(nil)
	local signal3, fn3 = Signals.createSignal(true)
	local computed = Signals.createComputed(function(p)
		local result = signal2(p)
		return if result then result.callId else nil
	end)
	local computed2 = Signals.createComputed(function(p)
		return signal2(p) ~= nil
	end)
	local list = {}
	local arrivalOrder = 0
	local v
	local getCallEndedReason, fn4

	if FFlagFriendsCallingCallEndedSnackbar then
		getCallEndedReason, fn4 = Signals.createSignal(nil)
	else
		getCallEndedReason = function(_)
			return nil
		end
		fn4 = function(_) end
	end

	local function clearCallEndedReason() -- 1 equivalent call inferred from this helper
		fn4(nil)
	end

	local function publish()
		local clone = table.clone(list)
		table.sort(clone, function(a, b)
			return a.arrivalOrder < b.arrivalOrder
		end)

		local calls = {}
		local foundCall
		local v2
		for _, v3 in clone do
			local call = readCall(v3.instance)
			table.insert(calls, call)
			if foundCall == nil and isCurrentCandidate(call) then -- inferred equivalent call
				foundCall = call
				v2 = v3
			end
		end
		local v3 = v
		v = v2
		fn(calls)
		fn2(foundCall)
		if v3 ~= nil and v3 ~= v2 then
			fn3(true)
		end
		Logger:debug(
			"{} - published: calls={}, hasCall={}, callId={}, phase={}, endReason={}, participants={}",
			script.Name,
			#calls,
			tostring(foundCall ~= nil),
			foundCall and foundCall.callId or "",
			if foundCall then foundCall.phase.Name else "",
			if foundCall then foundCall.endReason.Name else "",
			if foundCall then #foundCall.participants else 0
		)
	end

	local function unobserveCall(child)
		for index, item in list do
			if item.instance == child then
				local endReason

				if
					FFlagFriendsCallingCallEndedSnackbar
					and child.Phase == FriendsCallingPhase.Ended
					and endReasonSet[child.EndReason]
				then
					endReason = child.EndReason
				end
				Logger:debug(
					"{} - unobserveCall: callId={}, phase={}",
					script.Name,
					child.CallId or "",
					child.Phase.Name
				)
				if FFlagFriendsCallingDebugTraceLua then
					logFriendsCallingTelemetry(
						FriendsCallingTelemetrySurface.FriendsCallingStore,
						FriendsCallingTelemetryEvent.CallUnobserved,
						FriendsCallingTelemetryEventType.CheckPoint,
						callIdOf(child), -- inferred equivalent call
						{
							phase = traceValue(child.Phase), -- inferred equivalent call
							endReason = traceValue(child.EndReason), -- inferred equivalent call
						}
					)
				end
				disconnectObservedCall(item)
				table.remove(list, index)
				if endReason ~= nil then
					fn4(endReason)
				end
				publish()
				return
			end
		end
	end

	local function observeCall(instance)
		for _, item in list do
			if item.instance == instance then
				return
			end
		end

		Logger:debug("{} - observeCall: callId={}, phase={}", script.Name, instance.CallId or "", instance.Phase.Name)
		if FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.FriendsCallingStore,
				FriendsCallingTelemetryEvent.CallObserved,
				FriendsCallingTelemetryEventType.CheckPoint,
				callIdOf(instance), -- inferred equivalent call
				{
					phase = traceValue(instance.Phase), -- inferred equivalent call
					endReason = traceValue(instance.EndReason), -- inferred equivalent call
				}
			)
		end
		arrivalOrder += 1
		local v = {
			instance = instance,
			arrivalOrder = arrivalOrder,
			connections = {},
			participantConnections = {},
		}
		table.insert(list, v)

		local function observeParticipant(child) -- 2 equivalent calls inferred from this helper
			if child.ClassName == "FriendsCallingParticipant" and not v.participantConnections[child] then
				v.participantConnections[child] = child.Changed:Connect(function(property: string)
					Logger:debug(
						"{} - child.Changed: property {}, userId={}, callId={}",
						script.Name,
						property,
						child.UserId,
						instance.CallId or ""
					)

					if
						FFlagFriendsCallingDebugTraceLua
						and (
							property == "Status"
							or property == "IsLocalMuted"
							or property == "LeaveReason"
							or property == "Error"
						)
					then
						logFriendsCallingTelemetry(
							FriendsCallingTelemetrySurface.FriendsCallingStore,
							FriendsCallingTelemetryEvent.ParticipantPropertyChanged,
							FriendsCallingTelemetryEventType.CheckPoint,
							callIdOf(instance), -- inferred equivalent call
							{
								property = property,
								value = traceValue(child[property]), -- inferred equivalent call
							}
						)
					end

					publish()
				end)
			end
		end

		local function unobserveParticipant(child) -- 1 equivalent call inferred from this helper
			local participantConnection = v.participantConnections[child]
			if participantConnection then
				participantConnection:Disconnect()
				v.participantConnections[child] = nil
			end
		end

		table.insert(
			v.connections,
			instance.Changed:Connect(function(property: string)
				Logger:debug(
					"{} - call.Changed: property {}, callId={}, phase={}",
					script.Name,
					property,
					instance.CallId or "",
					instance.Phase.Name
				)
				if FFlagFriendsCallingDebugTraceLua and propertySet[property] then
					logFriendsCallingTelemetry(
						FriendsCallingTelemetrySurface.FriendsCallingStore,
						FriendsCallingTelemetryEvent.CallPropertyChanged,
						FriendsCallingTelemetryEventType.CheckPoint,
						callIdOf(instance), -- inferred equivalent call
						{
							property = property,
							value = traceValue(instance[property]), -- inferred equivalent call
						}
					)
				end
				publish()
			end)
		)

		table.insert(
			v.connections,
			instance.ChildAdded:Connect(function(child)
				if child.ClassName == "FriendsCallingParticipant" then
					Logger:debug(
						"{} - call.ChildAdded: userId={}, callId={}",
						script.Name,
						child.UserId,
						instance.CallId or ""
					)
					if FFlagFriendsCallingDebugTraceLua then
						logFriendsCallingTelemetry(
							FriendsCallingTelemetrySurface.FriendsCallingStore,
							FriendsCallingTelemetryEvent.ParticipantAdded,
							FriendsCallingTelemetryEventType.CheckPoint,
							callIdOf(instance), -- inferred equivalent call
							{
								participantCount = participantCount(instance), -- inferred equivalent call
								status = traceValue(child.Status), -- inferred equivalent call
							}
						)
					end
				end

				observeParticipant(child) -- inferred equivalent call

				publish()
			end)
		)

		table.insert(
			v.connections,
			instance.ChildRemoved:Connect(function(child)
				if child.ClassName == "FriendsCallingParticipant" then
					Logger:debug(
						"{} - call.ChildRemoved: userId={}, callId={}",
						script.Name,
						child.UserId,
						instance.CallId or ""
					)
					if FFlagFriendsCallingDebugTraceLua then
						logFriendsCallingTelemetry(
							FriendsCallingTelemetrySurface.FriendsCallingStore,
							FriendsCallingTelemetryEvent.ParticipantRemoved,
							FriendsCallingTelemetryEventType.CheckPoint,
							callIdOf(instance), -- inferred equivalent call
							{
								participantCount = participantCount(instance), -- inferred equivalent call
								status = traceValue(child.Status), -- inferred equivalent call
							}
						)
					end
				end

				unobserveParticipant(child) -- inferred equivalent call

				publish()
			end)
		)

		for _, child in instance:GetChildren() do
			observeParticipant(child) -- inferred equivalent call
		end

		publish()
	end

	Logger:debug("{} - created: watching {} for FriendsCallingInstance", script.Name, instance.ClassName)

	local childAddedConnection = instance.ChildAdded:Connect(function(child)
		if child.ClassName == "FriendsCallingInstance" then
			observeCall(child)
		end
	end)
	local childRemovedConnection = instance.ChildRemoved:Connect(function(child)
		if child.ClassName == "FriendsCallingInstance" then
			unobserveCall(child)
		end
	end)

	for _, child in instance:GetChildren() do
		if child.ClassName == "FriendsCallingInstance" then
			observeCall(child)
		end
	end

	local function cleanup()
		Logger:debug("{} - store cleanup", script.Name)
		childAddedConnection:Disconnect()
		childRemovedConnection:Disconnect()
		for _, item in list do
			disconnectObservedCall(item)
		end
		table.clear(list)
		local flag = v ~= nil
		v = nil
		fn({})
		fn2(nil)
		if flag then
			fn3(true)
		end
		if FFlagFriendsCallingCallEndedSnackbar then
			clearCallEndedReason() -- inferred equivalent call
		end
	end

	local function expand()
		fn3(true)
	end

	local function collapse()
		fn3(false)
	end

	return {
		getCalls = signal,
		getCall = signal2,
		getCallId = computed,
		getHasCall = computed2,
		getCallEndedReason = getCallEndedReason,
		getIsExpanded = signal3,
		expand = expand,
		collapse = collapse,
		clearCallEndedReason = clearCallEndedReason,
		cleanup = cleanup,
	}
end