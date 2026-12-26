local TelemetryService = game:GetService("TelemetryService")
local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")

local ImageShareError = require(SduiSharedUtilities.ImageShare.ImageShareError)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local v = {
	eventName = "Sdui_PageLoadTimer",
	description = "Duration for sdui page loading, network requests",
	lastUpdated = { 25, 11, 18 },
	backends = {
		"Points",
		"EventIngest",
	},
	throttlingPercentage = game:DefineFastInt("SduiPageTimerEventHundredthsPercent", 0),
}

local v2 = {
	eventName = "Sdui_LoadMoreFromApi",
	description = "Event log for pagination request",
	lastUpdated = { 26, 1, 9 },
	backends = {
		"Points",
		"EventIngest",
	},
	throttlingPercentage = game:DefineFastInt("SduiLoadMoreFromApiEventHundredthsPercent", 0),
}

local v3 = {
	eventName = "Sdui_PageStatus",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 25, 11, 18 },
	description = "Status code for sdui page requests",
}

local v4 = {
	eventName = "Sdui_PagePayloadSize",
	backends = { "RobloxTelemetryStat" },
	lastUpdated = { 25, 11, 19 },
	description = "Payload size for sdui page requests",
}

local v5 = {
	eventName = "Sdui_RequestOutcome",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 8, 31 },
	description = "Terminal outcome of sdui page requests, bucketed by endpoint",
}

local v6 = {
	eventName = "Sdui_RequestRetry",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 8, 31 },
	description = "Retry attempts for sdui page requests, bucketed by endpoint",
}

local function sendLoadTimerEvent(customFields)
	TelemetryService:LogEvent(v, {
		customFields = customFields,
		standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo },
	})
end

local dict = {
	[Enum.HttpError.OK] = "OK",
	[Enum.HttpError.InvalidUrl] = "InvalidUrl",
	[Enum.HttpError.DnsResolve] = "DnsResolve",
	[Enum.HttpError.ConnectFail] = "ConnectFail",
	[Enum.HttpError.OutOfMemory] = "OutOfMemory",
	[Enum.HttpError.TimedOut] = "Timedout",
	[Enum.HttpError.TooManyRedirects] = "TooManyRedirects",
	[Enum.HttpError.InvalidRedirect] = "InvalidRedirect",
	[Enum.HttpError.NetFail] = "NetFail",
	[Enum.HttpError.Aborted] = "Aborted",
	[Enum.HttpError.SslConnectFail] = "SslConnectFail",
	[Enum.HttpError.SslVerificationFail] = "SslVerificationFail",
	[Enum.HttpError.Unknown] = "Unknown",
}

local function sendPageStatusEvent(pageKey: string, statusCode: number?, key)
	TelemetryService:LogCounter(v3, {
		customFields = {
			pageKey = pageKey,
			statusCode = statusCode or "unknown",
			httpError = if key then dict[key] else nil,
		},
	})
end

local function sendPagePayloadSizeEvent(pageKey: string, value)
	local v

	if typeof(value) == "buffer" then
		v = buffer.len(value)
	elseif typeof(value) == "string" then
		v = string.len(value)
	else
		return
	end
	TelemetryService:LogStat(v4, {
		customFields = { pageKey = pageKey },
	}, v)
end

local function sendRequestOutcomeCounter(
	pageKey: string,
	endpoint: string,
	outcome: string,
	statusCode: number?,
	httpError
)
	TelemetryService:LogCounter(v5, {
		customFields = {
			pageKey = pageKey,
			endpoint = endpoint,
			outcome = outcome,
			statusCode = statusCode or "unknown",
			httpError = if httpError ~= nil and httpError ~= Enum.HttpError.OK then dict[httpError] else nil,
		},
	})
end

local function sendRequestRetryCounter(pageKey: string, endpoint: string, attempt: number)
	TelemetryService:LogCounter(v6, {
		customFields = {
			pageKey = pageKey,
			endpoint = endpoint,
			attempt = attempt,
		},
	})
end

local v7 = {
	eventName = "Sdui_MissingRoot",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 10, 5 },
	description = "Mounted SDUI content has no root after the request deadline and grace period",
}

local function sendMissingRoot(surface: string, kind: string, inFlight: boolean)
	TelemetryService:LogCounter(v7, {
		customFields = {
			surface = surface,
			status = if kind == "Ready" or kind == "NotReady" or kind == "Failed" then kind else "unknown",
			inFlight = tostring(inFlight),
		},
		standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo },
	})
end

local v8 = {
	eventName = "Sdui_StaleResponseDiscarded",
	backends = { "RobloxTelemetryCounter" },
	lastUpdated = { 26, 10, 6 },
	description = "SDUI response work discarded after the authenticated account changed",
}

local function sendStaleResponseDiscarded(surface: string, mode: string, stage: string)
	TelemetryService:LogCounter(v8, {
		customFields = {
			surface = surface,
			mode = mode,
			stage = stage,
		},
		standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo },
	})
end

local v9 = {
	eventName = "Sdui_ImageShareFunnel",
	backends = { "EventIngest" },
	lastUpdated = { 26, 12, 9 },
	description = "One row per step of an SDUI image share, joined on shareFlowId",
	throttlingPercentage = 10000,
}

local function sendImageShareFunnelEvent(customFields)
	TelemetryService:LogEvent(v9, {
		customFields = customFields,
		standardizedFields = {
			Enum.TelemetryStandardizedField.AddOsInfo,
			Enum.TelemetryStandardizedField.AddSessionInfo,
		},
	})
end

local function sendLoadMoreEvent(surfaceKey: string)
	TelemetryService:LogEvent(v2, {
		customFields = { surfaceKey = surfaceKey },
		standardizedFields = { Enum.TelemetryStandardizedField.AddOsInfo },
	})
end

return {
	sendLoadTimerEvent = sendLoadTimerEvent,
	sendPageStatusEvent = sendPageStatusEvent,
	sendPagePayloadSizeEvent = sendPagePayloadSizeEvent,
	sendLoadMoreEvent = sendLoadMoreEvent,
	sendRequestOutcomeCounter = sendRequestOutcomeCounter,
	sendRequestRetryCounter = sendRequestRetryCounter,
	sendMissingRoot = sendMissingRoot,
	sendStaleResponseDiscarded = sendStaleResponseDiscarded,
	sendImageShareFunnelEvent = sendImageShareFunnelEvent,
}