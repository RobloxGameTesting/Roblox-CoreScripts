local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")

local AuthAnalytics = script:FindFirstAncestor("AuthAnalytics")
local parent = AuthAnalytics.Parent

local LoggingProtocol = require(parent.LoggingProtocol)
local TelemetryConfigs = require(script.Parent.TelemetryConfigs)

local function getWallClockMillis()
	return DateTime.now().UnixTimestampMillis
end

local function createTimeToLoginTracker(default, callback, p, p2)
	local fn = callback or getWallClockMillis
	local v = p or MemStorageService
	local HttpService2 = p2 or HttpService

	local function readPendingAttempt()
		local timeToLoginPending = v:GetItem("TimeToLoginPending")
		if timeToLoginPending == nil or timeToLoginPending == "" then
			return nil
		end

		local success, result = pcall(function()
			return HttpService2:JSONDecode(timeToLoginPending)
		end)
		if not success or type(result) ~= "table" then
			return nil
		end

		local loginType = result.loginType
		local identifierType = result.identifierType
		local startTimeMillis = result.startTimeMillis
		if type(loginType) ~= "string" or type(identifierType) ~= "string" or type(startTimeMillis) ~= "number" then
			return nil
		end

		return {
			loginType = loginType,
			identifierType = identifierType,
			startTimeMillis = startTimeMillis,
			twoStepVerification = result.twoStepVerification == true,
		}
	end

	local function writePendingAttempt(data) -- 2 equivalent calls inferred from this helper
		v:SetItem(
			"TimeToLoginPending",
			HttpService2:JSONEncode({
				loginType = data.loginType,
				identifierType = data.identifierType,
				startTimeMillis = data.startTimeMillis,
				twoStepVerification = data.twoStepVerification,
			})
		)
	end

	local function cancel() -- 1 equivalent call inferred from this helper
		v:SetItem("TimeToLoginPending", "")
	end

	local function pendingAgeMillis(pendingAttempt) -- 1 equivalent call inferred from this helper
		return fn() - pendingAttempt.startTimeMillis
	end

	local function reportInvalidDuration(pendingAttempt, reason: string) -- 2 equivalent calls inferred from this helper
		default:logRobloxTelemetryCounter(TelemetryConfigs.TimeToLoginInvalidDurationConfig, 1, {
			loginType = pendingAttempt.loginType,
			reason = reason,
		})
	end

	local function finish()
		local pendingAttempt = readPendingAttempt()
		if pendingAttempt == nil then
			return
		end
		cancel() -- inferred equivalent call
		local pendingAgeMillis2 = pendingAgeMillis(pendingAttempt) -- inferred equivalent call
		if pendingAgeMillis2 < 0 then
			reportInvalidDuration(pendingAttempt, "negative") -- inferred equivalent call
			return
		end
		if pendingAgeMillis2 > 600_000 then
			reportInvalidDuration(pendingAttempt, "stale") -- inferred equivalent call
			return
		end

		default:logRobloxTelemetryStat(TelemetryConfigs.TimeToLoginStatConfig, math.floor(pendingAgeMillis2), {
			loginType = pendingAttempt.loginType,
			identifierType = pendingAttempt.identifierType,
			twoStepVerification = tostring(pendingAttempt.twoStepVerification),
		})
	end

	local function start(loginType: string, identifierType: string?)
		if loginType == nil or loginType == "" then
			return
		end

		writePendingAttempt({ -- inferred equivalent call
			loginType = loginType,
			identifierType = identifierType or "Unknown",
			startTimeMillis = fn(),
			twoStepVerification = false,
		})
	end

	local function markTwoStepVerification()
		local pendingAttempt = readPendingAttempt()
		if pendingAttempt == nil or pendingAttempt.twoStepVerification then
			return
		end

		pendingAttempt.twoStepVerification = true
		writePendingAttempt(pendingAttempt) -- inferred equivalent call
	end

	return {
		start = start,
		markTwoStepVerification = markTwoStepVerification,
		cancel = cancel,
		finish = finish,
	}
end

return {
	create = createTimeToLoginTracker,
	default = createTimeToLoginTracker(LoggingProtocol.default),
}