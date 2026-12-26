local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TelemetryService = game:GetService("TelemetryService")

local Dash = require(parent.Dash)

local FFlagAbuseReportImproveErrorEvents = require(GenericAbuseReporting.Flags.FFlagAbuseReportImproveErrorEvents)

local telemetryEventType = {
	ReportStarted = "OpenDialog",
	ReportAbandoned = "EarlyClose",
	ReportCompleted = "Close",
	Submit = "Submit",
	SubmitSuccess = "SubmitSuccess",
	SubmitFail = "SubmitFail",
	BackAction = "BackAction",
	NodeDone = "NodeDone",
	SelectItem = "SelectItem",
	IsUserBlockAvailable = "IsUserBlockAvailable",
	IsUserMuteAvailable = "IsUserMuteAvailable",
	DidBlockUser = "DidBlockUser",
	DidUnblockUser = "DidUnblockUser",
	DidMuteUser = "DidMuteUser",
	HelplineShown = "HelplineShown",
	HelplineOpened = "HelplineOpened",
	LinkOpened = "LinkOpened",
	Error = "Error",
	CommentInput = "CommentInput",
	TextChannelSwitch = "TextChannelSwitch",
	EmptyState = "EmptyState",
	SceneCaptureResult = "SceneCaptureResult",
	ConfigLoaded = "ConfigLoaded",
}

local linkOpenedSource = {
	Footer = "footer",
	NextAction = "next_action",
}

local submitSource = {
	Flow = "flow",
	SceneSelection = "sceneSelection",
}

local keys = { "errorMessage", "message", "error" }

local function getBoundedUtf8String(p, p2: number): string? -- 2 equivalent calls inferred from this helper
	local text = tostring(p)
	if utf8.len(text) == nil then
		return nil
	end
	if p2 >= #text then
		return text
	end

	local result = utf8.offset(text, 0, p2 + 1)
	return string.sub(text, 1, result - 1)
end

local function setBoundedMetadata(error_metadata, key: string, value) -- 10 equivalent calls inferred from this helper
	if value ~= nil then
		local boundedUtf8String = getBoundedUtf8String(value, 1000) -- inferred equivalent call
		if boundedUtf8String ~= nil then
			error_metadata[key] = boundedUtf8String
		end
	end
end

local function getFallbackErrorMessage(value) -- 1 equivalent call inferred from this helper
	if type(value) ~= "table" then
		return nil
	end

	for _, key in keys do
		local entry = value[key]
		if type(entry) == "string" then
			return entry
		end
	end
	return nil
end

local function getHeader(headers, text: string)
	if type(headers) ~= "table" then
		return nil
	end

	local text2 = string.lower(text)
	for text3, header in headers do
		if type(text3) == "string" and string.lower(text3) == text2 then
			return header
		end
	end
	return nil
end

local function setBoundedNumericHeaderMetadata(error_metadata, p: string, headers, text: string) -- 2 equivalent calls inferred from this helper
	local header = tonumber(getHeader(headers, text))
	if header then
		setBoundedMetadata(error_metadata, p, header) -- inferred equivalent call
	end
end

local function formatErrorDetailForAnalytics(p: string, value, p2)
	local v = if type(value) == "string" then value else nil
	local error_metadata = {}
	if type(value) == "table" then
		setBoundedMetadata(error_metadata, "status_code", value.StatusCode) -- inferred equivalent call
		setBoundedMetadata(error_metadata, "http_error", value.HttpError) -- inferred equivalent call
		setBoundedMetadata(error_metadata, "is_cached", value.IsCached) -- inferred equivalent call
		setBoundedMetadata(error_metadata, "is_prefetch", value.IsPrefetch) -- inferred equivalent call

		if value.isJSONValid == false then
			error_metadata.reason = "invalid_json"
		end

		local stats = value.Stats
		if type(stats) == "table" then
			local roundTripTime = tonumber(stats.RoundTripTime)
			if roundTripTime then
				setBoundedMetadata(error_metadata, "round_trip_milliseconds", roundTripTime * 1000) -- inferred equivalent call
			end
			setBoundedMetadata(error_metadata, "was_request_retried", stats.WasRequestRetried) -- inferred equivalent call
		end

		setBoundedNumericHeaderMetadata(error_metadata, "retry_after_seconds", value.Headers, "Retry-After") -- inferred equivalent call

		setBoundedNumericHeaderMetadata( -- inferred equivalent call
			error_metadata,
			"upstream_service_time_milliseconds",
			value.Headers,
			"x-envoy-upstream-service-time"
		)

		if next(error_metadata) == nil then
			v = getFallbackErrorMessage(value) -- inferred equivalent call

			error_metadata.reason = "unknown"
		end

		if type(value.Body) == "string" then
			setBoundedMetadata(error_metadata, "body_size_bytes", #value.Body) -- inferred equivalent call
		end

		if p2 and p2.includeResponseBody and value.Body ~= nil then
			setBoundedMetadata( -- inferred equivalent call
				error_metadata,
				"response_body",
				if type(value.Body) == "string" then value.Body else Dash.pretty(value.Body, { depth = 10 })
			)
		end
	end

	if next(error_metadata) == nil then
		error_metadata.reason = "unknown"
	end
	setBoundedMetadata(error_metadata, "runtime_message", v) -- inferred equivalent call
	return {
		error_message = getBoundedUtf8String(p, 1000) or "Unknown error", -- inferred equivalent call

		error_metadata = error_metadata,
	}
end

local function isArray(list): boolean -- 1 equivalent call inferred from this helper
	local count = 0
	for _ in list do
		count += 1
	end
	return count == #list and count > 0
end

local function flattenForTelemetry(items)
	local texts = {}
	for k, item in items do
		if type(item) == "table" then
			if isArray(item) then -- inferred equivalent call
				local texts2 = {}
				for _, v in item do
					table.insert(texts2, tostring(v))
				end
				texts[k] = "[" .. table.concat(texts2, ", ") .. "]"
			else
				for k2, v in item do
					texts[tostring(k2)] = tostring(v)
				end
			end
		else
			texts[k] = tostring(item)
		end
	end
	return texts
end

local v = {
	eventName = "DynamicAbuseReportEventV2",
	description = "Event to track dynamic abuse report v2",
	lastUpdated = { 2026, 9, 10 },
	backends = {
		"EventIngest",
		"Points",
	},
	throttlingPercentage = game:DefineFastInt("DynamicAbuseReportV2ThrottleHundredthsPercent", 0),
	links = "https://github.rbx.com/Roblox/proto-schemas/pull/13201",
}

local function getCoreScriptVersion() -- 1 equivalent call inferred from this helper
	if not game:GetEngineFeature("CoreScriptVersionEnabled") then
		return nil
	end

	local success, result = pcall(function()
		return RunService:GetCoreScriptVersion()
	end)

	return if success then result else nil
end

local coreScriptVersion = getCoreScriptVersion() -- inferred equivalent call

local function sendAnalyticsEvent(p, p2)
	local v2 = {
		user_id = LocalPlayer and LocalPlayer.UserId or nil,
		client_version = coreScriptVersion,
	}

	local customFields = flattenForTelemetry(Dash.join(p, p2, v2))

	if
		FFlagAbuseReportImproveErrorEvents
		and p2.sub_event_type == "Error"
		and p2.error_detail.error_metadata ~= nil
	then
		local success, result = pcall(HttpService.JSONEncode, HttpService, p2.error_detail.error_metadata)
		if success and type(result) == "string" then
			customFields.error_metadata = result
		else
			customFields = Dash.omit(customFields, { "error_metadata" })
		end
	end

	TelemetryService:LogEvent(v, {
		customFields = customFields,
		eventContext = p.abuse_vector,
	})
end

return {
	sendAnalyticsEvent = sendAnalyticsEvent,
	TelemetryEventType = telemetryEventType,
	LinkOpenedSource = linkOpenedSource,
	SubmitSource = submitSource,
	formatErrorDetailForAnalytics = formatErrorDetailForAnalytics,
}