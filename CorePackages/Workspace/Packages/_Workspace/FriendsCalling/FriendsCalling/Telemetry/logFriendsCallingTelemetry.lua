local FriendsCalling = script:FindFirstAncestor("FriendsCalling")

local HttpService = game:GetService("HttpService")
local TelemetryService = game:GetService("TelemetryService")
local AppStorageService = game:GetService("AppStorageService")

local FFlagFriendsCallingDebugTraceLua = require(FriendsCalling.Flags.FFlagFriendsCallingDebugTraceLua)
local FriendsCallingTelemetryEvent = require(FriendsCalling.Enums.FriendsCallingTelemetryEvent)
local FriendsCallingTelemetryEventType = require(FriendsCalling.Enums.FriendsCallingTelemetryEventType)
local FriendsCallingTelemetrySurface = require(FriendsCalling.Enums.FriendsCallingTelemetrySurface)
local getLocalUserId = require(FriendsCalling.Utils.getLocalUserId)

local v = {
	eventName = "FriendsCallingDebugTrace",
	backends = { "Points" },

	throttlingPercentage = game:DefineFastInt("FriendsCallingDebugTraceLuaThrottleHundredthsPercent", 0),
	lastUpdated = { 2026, 12, 1 },
	description = "Per-callId debug trace of LuaApp friends-calling actions, state, and failures.",
}

local function encodeDetail(items) -- 1 equivalent call inferred from this helper
	if items == nil or next(items) == nil then
		return "{}"
	end
	local success, result = pcall(HttpService.JSONEncode, HttpService, items)

	return if success then result else '{"encodeError":true}'
end

local function getUserId(): string? -- 1 equivalent call inferred from this helper
	local success, result = pcall(getLocalUserId)
	return if success and result ~= nil then tostring(result) else nil
end

local function getDeviceId() -- 1 equivalent call inferred from this helper
	local success, result = pcall(function()
		return AppStorageService:GetItem("BrowserTrackerId")
	end)
	if success and typeof(result) == "string" and result ~= "" and result ~= "-1" then
		return result
	end
	return nil
end

local function sendDebugTrace(surface, event, event_type, callId: string?, items) -- 1 equivalent call inferred from this helper
	pcall(function()
		local customFields = {
			source = "LuaApp",
			surface = surface,
			callId = callId or "",
			event = event,
			event_type = event_type,
			detail = encodeDetail(items), -- inferred equivalent call
		}
		local userId = getUserId() -- inferred equivalent call
		if userId ~= nil then
			customFields.userId = userId
		end
		local deviceId = getDeviceId() -- inferred equivalent call
		if deviceId ~= nil then
			customFields.deviceId = deviceId
		end
		TelemetryService:LogEvent(v, {
			customFields = customFields,
			standardizedFields = {
				Enum.TelemetryStandardizedField.AddOsInfo,
				Enum.TelemetryStandardizedField.AddSessionInfo,
			},
		})
	end)
end

local function logFriendsCallingTelemetry(surface, event, event_type, callId: string?, items)
	if FFlagFriendsCallingDebugTraceLua then
		sendDebugTrace(surface, event, event_type, callId, items) -- inferred equivalent call
	end
end

return logFriendsCallingTelemetry