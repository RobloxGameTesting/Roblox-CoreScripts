local FriendsCalling = script:FindFirstAncestor("FriendsCalling")

local HttpService = game:GetService("HttpService")

local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local createRecentCallsStore = require(FriendsCalling.Stores.GetRecentCallsStore.createRecentCallsStore)
local logFriendsCallingTelemetry = require(FriendsCalling.Telemetry.logFriendsCallingTelemetry)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)

local function serializeRecentCalls(recentCalls)
	local result = {}
	for _, recentCall in recentCalls do
		local call = recentCall.call
		local callInstance
		if call then
			local participants = {}
			for _, participant in call.participants do
				table.insert(participants, {
					userId = participant.userId,
					status = participant.status.Name,
					leaveReason = participant.leaveReason,
					volume = participant.volume,
					isLocalMuted = participant.isLocalMuted,
					isSpeaking = participant.isSpeaking,
					error = participant.error,
				})
			end
			callInstance = {
				callId = call.callId,
				phase = call.phase.Name,
				initiatorUserId = call.initiatorUserId,
				endReason = call.endReason.Name,
				volume = call.volume,
				isDeafened = call.isDeafened,
				conversationId = call.conversationId,
				participants = participants,
			}
		end
		table.insert(result, {
			callId = recentCall.callId,
			updatedAt = recentCall.updatedAt,
			callInstance = callInstance,
			callingState = recentCall.callingState,
		})
	end
	return result
end

local function joinIds(ids): string
	local texts = {}
	for _, id in ids do
		table.insert(texts, tostring(id))
	end
	return table.concat(texts, ",")
end

local function toUnpaddedBase64(str: string)
	local EncodingService = game:GetService("EncodingService")
	local text = buffer.tostring(EncodingService:Base64Encode(buffer.fromstring(str)))
	return (string.gsub(text, "=+$", ""))
end

local function getLogUrl(reportId: string): string
	local str = HttpService:JSONEncode({ { "reportId", "equal", reportId } })
	return `https://console.backtrace.rbx.com/p/LogReports/debug?time=all&filters={toUnpaddedBase64(str)}`
end

local function submitBugBashReport(object, data)
	local reportId = string.lower(HttpService:GenerateGUID(false))

	local logUrl = getLogUrl(reportId)
	local unpaddedBase64 = toUnpaddedBase64("acf7a0a09d95195b4c5199480f9af1a3a0f8385c0485140f38ce5e9bc280060b")
	local description = data.description
	if utf8.len(description) ~= nil and utf8.len(description) > 256 then
		description = string.sub(description, 1, utf8.offset(description, 257) - 1) .. "…"
	end
	local recentCall = data.recentCalls[1]
	local status = if recentCall and recentCall.callingState then recentCall.callingState.status else nil

	local callIds = {}
	for _, recentCall2 in data.recentCalls do
		table.insert(callIds, recentCall2.callId)
	end

	local v = {
		report_type = "friends_calling_bug_bash",
		reportId = reportId,
		description = description,
		userId = if data.userId ~= nil then tostring(data.userId) else "",
		username = data.username or "",
		host = data.isInExperience and "in_experience" or "in_app",
		placeId = tostring(game.PlaceId),
		callId = if recentCall then recentCall.callId else "",
		callPhase = if recentCall and recentCall.call then recentCall.call.phase.Name else "",
		callingStatus = if type(status) == "string" then status else "",
		recentCallIds = joinIds(callIds),
		reportedUserIds = joinIds(data.reportedUserIds),
	}

	local success, result = pcall(HttpService.JSONEncode, HttpService, serializeRecentCalls(data.recentCalls))
	local v2 = {
		description = data.description,
		recentCalls = if success then result else `JSONEncode failed: {result}`,
	}

	object:ReportMultipleLogs(unpaddedBase64, reportId, "friends_calling_bug_bash", v, v2, 2)

	if FFlagFriendsCallingDebugTraceLua then
		logFriendsCallingTelemetry(
			FriendsCallingTelemetrySurface.BugBashReport,
			FriendsCallingTelemetryEvent.BugBashReportSubmitted,
			FriendsCallingTelemetryEventType.UserAction,
			v.callId,
			{
				reportId = reportId,
				host = v.host,
				callPhase = v.callPhase,
				callingStatus = v.callingStatus,
				recentCallIds = v.recentCallIds,
				reportedUserCount = #data.reportedUserIds,
			}
		)
	end

	return {
		reportId = reportId,
		logUrl = logUrl,
	}
end

return submitBugBashReport