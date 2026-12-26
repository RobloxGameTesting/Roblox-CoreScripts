local FriendsCalling = script:FindFirstAncestor("FriendsCalling")
local parent = FriendsCalling.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local ToastNotification = require(parent.ToastNotification)
local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)

local CallToastUpdate = require(FriendsCalling.Enums.CallToastUpdate)
local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local Logger = require(FriendsCalling.Logger)
local logFriendsCallingTelemetry = require(FriendsCalling.Telemetry.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)

local LifecycleEvents = ToastNotification.LifecycleEvents
local NotificationTypeEnum = ToastNotification.ToastNotificationTypeModule.NotificationTypeEnum
local default = ToastNotificationsProtocol.ToastNotificationProtocol.default

local FriendsCallingEndReason = Enum.FriendsCallingEndReason
local FriendsCallingPhase = Enum.FriendsCallingPhase

local byName = {
	Missed = CallToastUpdate.ShowMissed,
	Canceled = CallToastUpdate.ShowMissed,
}

local function getToastUpdateForCall(p) -- 3 equivalent calls inferred from this helper
	if p.Phase == FriendsCallingPhase.Ended and p.EndReason ~= FriendsCallingEndReason.None then
		return byName[p.EndReason.Name] or CallToastUpdate.Dismiss
	elseif p.Phase == FriendsCallingPhase.Active then
		return CallToastUpdate.Dismiss
	end
	return CallToastUpdate.Keep
end

local function findCallById(children, callId: string) -- 1 equivalent call inferred from this helper
	for _, child in children do
		if child.ClassName == "FriendsCallingInstance" and child.CallId == callId then
			return child
		end
	end
	return nil
end

local function readCallPayload(json: string)
	local success, result = pcall(function()
		return HttpService:JSONDecode(json).callData
	end)
	if not success or typeof(result) ~= "string" then
		logFriendsCallingTelemetry(
			FriendsCallingTelemetrySurface.Toast,
			FriendsCallingTelemetryEvent.ToastPayloadDecodeFailed,
			FriendsCallingTelemetryEventType.Error,
			nil,
			{
				error = success and "missing callData" or tostring(result),
			}
		)
		return nil, nil
	end
	local success2, result2 = pcall(function()
		return HttpService:JSONDecode(result).callId
	end)
	if not success2 then
		logFriendsCallingTelemetry(
			FriendsCallingTelemetrySurface.Toast,
			FriendsCallingTelemetryEvent.ToastPayloadDecodeFailed,
			FriendsCallingTelemetryEventType.Error,
			nil,
			{ error = tostring(result2) }
		)
		return nil, nil
	end
	if typeof(result2) ~= "string" then
		logFriendsCallingTelemetry(
			FriendsCallingTelemetrySurface.Toast,
			FriendsCallingTelemetryEvent.ToastPayloadDecodeFailed,
			FriendsCallingTelemetryEventType.Error,
			nil,
			{ error = "missing callId" }
		)

		return nil, result
	end
	return result2, result
end

local function applyToastUpdate(text: string, level) -- 2 equivalent calls inferred from this helper
	if level == CallToastUpdate.ShowMissed then
		default:updateNotification(text, "missed")
	elseif level == CallToastUpdate.Dismiss then
		default:dismissNotification(text)
	end
end

local function VoiceCallReceivedEventReceiver(p)
	local friendsCallingService = p.friendsCallingService or game:GetService("FriendsCallingService")

	local ref = React.useRef({})

	local function stopFollowingToast(notificationId: string) -- 3 equivalent calls inferred from this helper
		for k, v in ref.current do
			if v == notificationId then
				ref.current[k] = nil
				return
			end
		end
	end

	local function findFollowedCallId(notificationId: string) -- 1 equivalent call inferred from this helper
		for k, v in ref.current do
			if v == notificationId then
				return k
			end
		end
		return nil
	end

	local function updateToast(callId: string, update)
		local entry = ref.current[callId]
		if entry == nil or update == CallToastUpdate.Keep then
			return
		end
		ref.current[callId] = nil
		Logger:debug("{} - toast {}: notificationId={}, callId={}", script.Name, update, entry, callId)
		applyToastUpdate(entry, update) -- inferred equivalent call
		if FFlagFriendsCallingDebugTraceLua then
			logFriendsCallingTelemetry(
				FriendsCallingTelemetrySurface.Toast,
				FriendsCallingTelemetryEvent.ToastUpdated,
				FriendsCallingTelemetryEventType.CheckPoint,
				callId,
				{ update = update }
			)
		end
	end

	React.useEffect(function()
		local connection = default:listenToDisplayNotification(function(data)
			if data == nil or data.notificationType ~= NotificationTypeEnum.VoiceCallReceived then
				return
			end

			local json, v

			if FFlagFriendsCallingDebugTraceLua then
				local callPayload, result = readCallPayload(data.lifecycleData)
				if callPayload == nil or result == nil then
					if data.content ~= nil and data.content.currentState == "missed" then
						stopFollowingToast(data.notificationId) -- inferred equivalent call
					end
					return
				end
				v = callPayload
				json = result
			else
				json = HttpService:JSONDecode(data.lifecycleData).callData
				v = HttpService:JSONDecode(json).callId
			end
			if data.content ~= nil and data.content.currentState == "missed" then
				if FFlagFriendsCallingDebugTraceLua then
					logFriendsCallingTelemetry(
						FriendsCallingTelemetrySurface.Toast,
						FriendsCallingTelemetryEvent.IncomingToast,
						FriendsCallingTelemetryEventType.CheckPoint,
						v,
						{ branch = "showingMissed" }
					)
				end

				stopFollowingToast(data.notificationId) -- inferred equivalent call
				return
			end

			local call = findCallById(friendsCallingService:GetChildren(), v) -- inferred equivalent call
			Logger:debug(
				"{} - display: notificationId={}, callId={}, phase={}, endReason={}",
				script.Name,
				data.notificationId,
				v,
				if call then call.Phase.Name else "<no instance>",
				if call then call.EndReason.Name else ""
			)
			local v2 = if call then getToastUpdateForCall(call) else CallToastUpdate.Keep -- inferred equivalent call
			if FFlagFriendsCallingDebugTraceLua then
				logFriendsCallingTelemetry(
					FriendsCallingTelemetrySurface.Toast,
					FriendsCallingTelemetryEvent.IncomingToast,
					FriendsCallingTelemetryEventType.CheckPoint,
					v,
					{
						branch = call == nil and "receiveCall" or v2,
						phase = if call then call.Phase.Name else "none",
					}
				)
			end
			if v2 == CallToastUpdate.Keep then
				ref.current[v] = data.notificationId
			else
				applyToastUpdate(data.notificationId, v2) -- inferred equivalent call
			end

			if call == nil then
				friendsCallingService:ReceiveCall(json)
			end
		end)

		local defaultConnection = default:listenToDismissNotification(function(p)
			if p ~= nil then
				Logger:debug("{} - toast dismissed: notificationId={}", script.Name, p.notificationId)

				if FFlagFriendsCallingDebugTraceLua then
					local followedCallId = findFollowedCallId(p.notificationId) -- inferred equivalent call
					if followedCallId ~= nil then
						logFriendsCallingTelemetry(
							FriendsCallingTelemetrySurface.Toast,
							FriendsCallingTelemetryEvent.ToastDismissed,
							FriendsCallingTelemetryEventType.CheckPoint,
							followedCallId
						)
					end
				end
				stopFollowingToast(p.notificationId) -- inferred equivalent call
			end
		end)

		return function()
			connection:Disconnect()
			defaultConnection:Disconnect()
		end
	end, { friendsCallingService })

	React.useEffect(function()
		local connections = {}

		local function followCall(child) -- 1 equivalent call inferred from this helper
			if child.ClassName ~= "FriendsCallingInstance" or connections[child] ~= nil then
				return
			end
			local function onCallChanged(p: string) -- 1 equivalent call inferred from this helper
				Logger:debug(
					"{} - call {}: callId={}, phase={}, endReason={}, followed={}",
					script.Name,
					p,
					child.CallId,
					child.Phase.Name,
					child.EndReason.Name,
					tostring(ref.current[child.CallId] ~= nil)
				)
				updateToast(child.CallId, getToastUpdateForCall(child)) -- inferred equivalent call
			end
			connections[child] = child.Changed:Connect(onCallChanged)
			onCallChanged("followed") -- inferred equivalent call
		end

		local function onCallReleased(child)
			local connection = connections[child]
			if connection == nil then
				return
			end
			connection:Disconnect()
			connections[child] = nil
			local toastUpdate = getToastUpdateForCall(child) -- inferred equivalent call
			if toastUpdate == CallToastUpdate.Keep then
				toastUpdate = CallToastUpdate.Dismiss
			end
			Logger:debug(
				"{} - call released: callId={}, phase={}, endReason={}, update={}, followed={}",
				script.Name,
				child.CallId,
				child.Phase.Name,
				child.EndReason.Name,
				toastUpdate,
				tostring(ref.current[child.CallId] ~= nil)
			)
			updateToast(child.CallId, toastUpdate)
		end

		local childAddedConnection = friendsCallingService.ChildAdded:Connect(followCall)
		local childRemovedConnection = friendsCallingService.ChildRemoved:Connect(onCallReleased)
		for _, child in friendsCallingService:GetChildren() do
			followCall(child) -- inferred equivalent call
		end

		return function()
			childAddedConnection:Disconnect()
			childRemovedConnection:Disconnect()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { friendsCallingService })

	React.useEffect(function()
		return LifecycleEvents:RegisterCallback(
			LifecycleEvents.ToastEvents.UserAction,
			NotificationTypeEnum.VoiceCallReceived,
			function(p)
				local visualItem = p and p.visualItem
				if p == nil or p.userActionType ~= "click" or visualItem == nil then
					return
				end

				local json, v

				if FFlagFriendsCallingDebugTraceLua then
					local callPayload, result = readCallPayload(visualItem.actionEventParams)

					if result == nil or callPayload == nil and visualItem.visualItemName ~= "Call" then
						return
					end
					v = callPayload
					json = result
				else
					json = HttpService:JSONDecode(visualItem.actionEventParams).callData
					v = HttpService:JSONDecode(json).callId
				end
				Logger:debug("{} - toast button: {}, callId={}", script.Name, visualItem.visualItemName, v)
				if visualItem.visualItemName == "AnswerCall" then
					if FFlagFriendsCallingDebugTraceLua then
						logFriendsCallingTelemetry(
							FriendsCallingTelemetrySurface.Toast,
							FriendsCallingTelemetryEvent.UserToastAnswer,
							FriendsCallingTelemetryEventType.UserAction,
							v
						)
					end
					friendsCallingService:AnswerCall(v)
				elseif visualItem.visualItemName == "DeclineCall" then
					if FFlagFriendsCallingDebugTraceLua then
						logFriendsCallingTelemetry(
							FriendsCallingTelemetrySurface.Toast,
							FriendsCallingTelemetryEvent.UserToastDecline,
							FriendsCallingTelemetryEventType.UserAction,
							v
						)
					end
					friendsCallingService:EndCall(v, "ToastEndAction")
				elseif visualItem.visualItemName == "Call" then
					local decoded = HttpService:JSONDecode(json)
					local conversationId = decoded.conversationId
					local hasConversation = conversationId ~= nil and conversationId ~= ""
					if FFlagFriendsCallingDebugTraceLua then
						logFriendsCallingTelemetry(
							FriendsCallingTelemetrySurface.Toast,
							FriendsCallingTelemetryEvent.UserToastCallBack,
							FriendsCallingTelemetryEventType.UserAction,
							v,
							{ hasConversation = hasConversation }
						)
					end
					if not hasConversation and decoded.inviterUserId == nil then
						if FFlagFriendsCallingDebugTraceLua then
							logFriendsCallingTelemetry(
								FriendsCallingTelemetrySurface.Toast,
								FriendsCallingTelemetryEvent.UserToastCallBackFailed,
								FriendsCallingTelemetryEventType.Error,
								v,
								{ error = "no conversation or caller" }
							)
						end

						Logger:warning("{} - Cannot call back {}: no conversation or caller", script.Name, v)
						return
					end

					local v2 = if hasConversation
						then { conversationId = conversationId }
						else { participantIds = { decoded.inviterUserId } }
					local success, result = pcall(function()
						friendsCallingService:StartCall(v2)
					end)
					if not success then
						if FFlagFriendsCallingDebugTraceLua then
							logFriendsCallingTelemetry(
								FriendsCallingTelemetrySurface.Toast,
								FriendsCallingTelemetryEvent.UserToastCallBackFailed,
								FriendsCallingTelemetryEventType.Error,
								v,
								{ error = tostring(result) }
							)
						end
						Logger:warning("{} - Calling back {} failed: {}", script.Name, v, tostring(result))
					end
				end
			end
		)
	end, { friendsCallingService })

	return nil
end

return VoiceCallReceivedEventReceiver