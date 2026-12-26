local TelemetryService = game:GetService("TelemetryService")

local types = require(script.Parent.types)

local throttlingPercentage = game:DefineFastInt("LuaHttpClientRequestTimerEventHundredthsPercent", 0)
game:DefineFastInt("LuaHttpClientRequestStatusEventHundredthsPercent", 0)
game:DefineFastInt("LuaHttpClientPayloadSizeEventHundredthsPercent", 0)

local function shouldSample(eventHundredthsPercent): boolean -- 2 equivalent calls inferred from this helper
	if eventHundredthsPercent <= 0 then
		return false
	end
	if eventHundredthsPercent >= 10000 then
		return true
	end
	return math.random(1, 10000) <= eventHundredthsPercent
end

local v = {
	eventName = "LuaHttpClient_RequestTimer",
	description = "Duration for lua-apps http-client HTTP requests, bucketed by analyticsKey",
	lastUpdated = { 26, 5, 29 },
	backends = { "Points", "EventIngest" },
	throttlingPercentage = throttlingPercentage,
}

local v2 = {
	eventName = "LuaHttpClient_RequestStatus",
	description = "Status code + final state for lua-apps http-client HTTP requests",
	lastUpdated = { 26, 5, 29 },
	backends = { "RobloxTelemetryCounter" },
}

local v3 = {
	eventName = "LuaHttpClient_PayloadSize",
	description = "Response payload size for lua-apps http-client HTTP requests",
	lastUpdated = { 26, 5, 29 },
	backends = { "RobloxTelemetryStat" },
}

local byHttpError = {
	[Enum.HttpError.OK] = "OK",
	[Enum.HttpError.InvalidUrl] = "InvalidUrl",
	[Enum.HttpError.DnsResolve] = "DnsResolve",
	[Enum.HttpError.ConnectFail] = "ConnectFail",
	[Enum.HttpError.OutOfMemory] = "OutOfMemory",
	[Enum.HttpError.TimedOut] = "TimedOut",
	[Enum.HttpError.TooManyRedirects] = "TooManyRedirects",
	[Enum.HttpError.InvalidRedirect] = "InvalidRedirect",
	[Enum.HttpError.NetFail] = "NetFail",
	[Enum.HttpError.Aborted] = "Aborted",
	[Enum.HttpError.SslConnectFail] = "SslConnectFail",
	[Enum.HttpError.SslVerificationFail] = "SslVerificationFail",
	[Enum.HttpError.Unknown] = "Unknown",
}

local function payloadSizeOf(responseBody): number? -- 1 equivalent call inferred from this helper
	if typeof(responseBody) == "buffer" then
		return buffer.len(responseBody)
	end
	if typeof(responseBody) == "string" then
		return string.len(responseBody)
	end
	return nil
end

local keys = {
	"DurationInQueue",
	"DurationNameLookup",
	"DurationConnect",
	"DurationSSLHandshake",
	"DurationMakeRequest",
	"DurationReceiveResponse",
	"RoundTripTime",
}

local function defaultAnalytics(analyticsKey: string, method, _: string, data, durationMs: number, status)
	local customFields = {
		analyticsKey = analyticsKey,
		method = method,
		durationMs = durationMs,
		status = status,
	}
	if data and data.stats then
		for _, key in keys do
			local stat = data.stats[key]
			if typeof(stat) == "number" then
				customFields[key] = stat * 1000
			end
		end
		local wasRequestRetried = data.stats.WasRequestRetried
		if typeof(wasRequestRetried) == "number" then
			customFields.WasRequestRetried = wasRequestRetried
		end
	end

	TelemetryService:LogEvent(v, {
		customFields = customFields,
		standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo },
	})

	if shouldSample(game:GetFastInt("LuaHttpClientRequestStatusEventHundredthsPercent")) then -- inferred equivalent call
		TelemetryService:LogCounter(v2, {
			customFields = {
				analyticsKey = analyticsKey,
				method = method,
				status = status,
				statusCode = data and data.statusCode or "unknown",
				httpError = if data and data.httpError then byHttpError[data.httpError] else nil,
			},
		})
	end

	local v4 = if data then payloadSizeOf(data.responseBody) else nil -- inferred equivalent call
	if v4 ~= nil and shouldSample(game:GetFastInt("LuaHttpClientPayloadSizeEventHundredthsPercent")) then -- inferred equivalent call
		TelemetryService:LogStat(v3, {
			customFields = { analyticsKey = analyticsKey },
		}, v4)
	end
end

return { defaultAnalytics = defaultAnalytics }