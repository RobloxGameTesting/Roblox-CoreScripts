local ErrorReporters = script:FindFirstAncestor("ErrorReporters")
local parent = ErrorReporters.Parent
local SentrySdk = require(parent.SentrySdk)
local Client = SentrySdk.Client
local RunService = game:GetService("RunService")

local Cryo = require(parent.Cryo)
local t = require(parent.t)

local ErrorQueue = require(script.Parent.Parent.ErrorQueue)
local FIntOldestUAVersionToReportErrors = require(script.Parent.Parent.FIntOldestUAVersionToReportErrors)

local FIntSentryErrorLevelQueueTimeLimitSeconds = require(script.Parent.Parent.FIntSentryErrorLevelQueueTimeLimitSeconds)

local FIntSentryDebugLevelQueueTimeLimitSeconds = require(script.Parent.Parent.FIntSentryDebugLevelQueueTimeLimitSeconds)
local ErrorReport = require(script.Parent.ErrorReport)
local SentryReporterUtility = require(script.Parent.SentryReporterUtility)
local Constants = require(script.Parent.Constants)

local FFlagLuaAppSentryReportIxpLayersAsFeatureFlags = require(script.Parent.Flags.FFlagLuaAppSentryReportIxpLayersAsFeatureFlags)
local buildIxpFeatureFlagsContext = require(script.Parent.buildIxpFeatureFlagsContext)

local IAttributes = ErrorReport.IAttributes
local IAnnotations = ErrorReport.IAnnotations

local isDevelopmentMode = require(script.Parent.isDevelopmentMode)

local defineFastFlag = game:DefineFastFlag("SentryReportBreadcrumbs", false)

local function latestBreadcrumbs(breadcrumbs) -- 1 equivalent call inferred from this helper
	local len = #breadcrumbs
	if len <= 100 then
		return breadcrumbs
	end

	local breadcrumbs2 = {}
	for i = len - 100 + 1, len do
		table.insert(breadcrumbs2, breadcrumbs[i])
	end
	return breadcrumbs2
end

local function truncateLog(text: string): (string, boolean) -- 1 equivalent call inferred from this helper
	local result = string.len(text)

	if result <= 20971520 then
		return text, false
	end

	local text2 = string.format(
		"[LOG TRUNCATED - Original size: %.2f MB, kept latest %.2f MB]\n\n",
		result / 1048576,
		20
	)

	local v = 20971520 - string.len(text2)
	local v2 = result - v + 1

	return text2 .. string.sub(text, v2), true
end

local SentryReporter = {}
SentryReporter.__index = SentryReporter

local function createSentryClient(dsn: string, environment: string?, release: string?, httpService) -- 1 equivalent call inferred from this helper
	return Client:new({
		dsn = dsn,
		environment = environment,
		release = release,
	}, httpService)
end

local function buildErrorKey(a: string, b: string): string -- 1 equivalent call inferred from this helper
	return string.format("%s | %s", a or "", b or "")
end

local strictInterface = t.strictInterface({
	httpService = t.some(
		t.instanceOf("HttpService"),
		t.interface({
			JSONEncode = t.callback,
			JSONDecode = t.callback,
			RequestInternal = t.callback,
		})
	),
	processErrorReportMethod = t.optional(t.callback),
	debugQueueOptions = t.optional(t.table),
	errorQueueOptions = t.optional(t.table),
	generateLogMethod = t.optional(t.callback),
	logIntervalInSeconds = t.optional(t.numberPositive),
	dsn = t.string,
	environment = t.optional(t.string),
	release = t.optional(t.string),
	errorQueuedCallback = t.optional(t.callback),
	errorFlushedCallback = t.optional(t.callback),
	sentryClientSuccessCallback = t.optional(t.callback),
	sentryClientFailureCallback = t.optional(t.callback),
	logAttachmentSuccessCallback = t.optional(t.callback),
	logAttachmentFailureCallback = t.optional(t.callback),
	disableDevelopmentLogging = t.optional(t.boolean),
	ixpService = t.optional(t.some(
		t.instanceOf("IXPService"),
		t.interface({
			GetRegisteredUserLayersToStatus = t.callback,
			GetUserLayerVariables = t.callback,
		})
	)),
})

function SentryReporter.new(data)
	local success, result = strictInterface(data)

	if not success then
		if isDevelopmentMode then
			error("invalid arguments for SentryReporter: " .. result)
		else
			return nil
		end
	end

	local self = {
		_isEnabled = true,
		_httpService = data.httpService,
		_ixpService = if FFlagLuaAppSentryReportIxpLayersAsFeatureFlags then data.ixpService else nil,
		_debugLevelQueue = nil,
		_errorLevelQueue = nil,
		_processErrorReportMethod = data.processErrorReportMethod,

		_sharedAttributes = {},
		_sharedAnnotations = {},
		_generateLogMethod = data.generateLogMethod,
		_logIntervalInSeconds = data.logIntervalInSeconds or 5,
		_lastLogTime = 0,
		_dsn = data.dsn,
		_environment = data.environment,
		_release = data.release,
		_sentryClient = createSentryClient(data.dsn, data.environment, data.release, data.httpService), -- inferred equivalent call

		_errorQueuedCallback = data.errorQueuedCallback or nil,
		_errorFlushedCallback = data.errorFlushedCallback or nil,
		_sentryClientSuccessCallback = data.sentryClientSuccessCallback or nil,
		_sentryClientFailureCallback = data.sentryClientFailureCallback or nil,
		_logAttachmentSuccessCallback = data.logAttachmentSuccessCallback or nil,
		_logAttachmentFailureCallback = data.logAttachmentFailureCallback or nil,

		_shouldLogDevelopmentInfo = isDevelopmentMode and data.disableDevelopmentLogging ~= true,
	}

	setmetatable(self, SentryReporter)

	local function reportQueuedError(_: string, p, p2: number)
		local result = self:sendErrorReport(p.errorReport, p.log)

		if result and self._errorFlushedCallback ~= nil then
			self._errorFlushedCallback(p2)
		end
	end

	local joined = Cryo.Dictionary.join(
		{ queueTimeLimit = FIntSentryDebugLevelQueueTimeLimitSeconds },
		data.debugQueueOptions or {}
	)

	local errorQueue = ErrorQueue.new(reportQueuedError, joined)
	self._debugLevelQueue = errorQueue

	errorQueue:startTimer()
	local errorQueue2 = ErrorQueue.new(
		reportQueuedError,
		Cryo.Dictionary.join({
			queueTimeLimit = FIntSentryErrorLevelQueueTimeLimitSeconds,
			flushImmediately = true,
		}, data.errorQueueOptions or {})
	)
	self._errorLevelQueue = errorQueue2

	errorQueue2:startTimer()

	return self
end

function SentryReporter:isTooOldToReportErrors(): boolean
	local robloxVersion = RunService:GetRobloxVersion()
	local number = tonumber(string.match(robloxVersion, ".(%d+)."))
	if not number then
		return false
	end
	return number < FIntOldestUAVersionToReportErrors
end

function SentryReporter:_sendLogAttachment(p: string, text: string)
	local result = string.len(text)
	local data, v = truncateLog(text) -- inferred equivalent call
	if v and self._shouldLogDevelopmentInfo then
		local text2 = string.format(
			"Log attachment truncated: original %.2f MB, sending latest %.2f MB",
			result / 1048576,
			20
		)
		print("[Sentry] " .. text2)
	end

	local list = {
		{
			filename = "app.log",
			data = data,
			content_type = "text/plain",
		},
	}

	if self._shouldLogDevelopmentInfo and not v then
		local text2 = string.format("Sending log attachment for event: %s (%.2f KB)", p, result / 1024)
		print("[Sentry] " .. text2)
	end

	self._sentryClient:send_event_with_attachments(p, list, function(flag, p2, _)
		if flag then
			if self._shouldLogDevelopmentInfo then
				print("[Sentry] Successfully attached log to event:", p)
			end

			if self._logAttachmentSuccessCallback ~= nil then
				self._logAttachmentSuccessCallback()
			end
		else
			if self._shouldLogDevelopmentInfo then
				local v = if type(p2) == "table" then p2.error or "unknown error" else tostring(p2)
				warn("[Sentry] Failed to attach log:", v)
			end

			if self._logAttachmentFailureCallback ~= nil then
				self._logAttachmentFailureCallback(p2)
			end
		end
	end)
end

function SentryReporter:_handleSentryExceptionCallback(flag: boolean, p, p2: string?, text: string?)
	if flag then
		if self._shouldLogDevelopmentInfo then
			print("[Sentry] Successfully reported error to Sentry:", p2)
		end

		if self._sentryClientSuccessCallback ~= nil then
			self._sentryClientSuccessCallback()
		end

		if text and p2 then
			self:_sendLogAttachment(p2, text)
		end
	else
		if self._shouldLogDevelopmentInfo then
			local v = if type(p) == "table" then p.error or "unknown error" else tostring(p)
			warn("[Sentry] Failed to report error to Sentry:", v)
		end

		if self._sentryClientFailureCallback ~= nil then
			self._sentryClientFailureCallback(p)
		end
	end
end

function SentryReporter:sendErrorReport(errorReport, log: string?): boolean
	if not self._isEnabled then
		return false
	end

	if self:isTooOldToReportErrors() then
		return false
	end

	if isDevelopmentMode then
		assert(errorReport:validate())
	end

	local message = errorReport.message or "Unknown error message"
	local level = errorReport.level or Constants.DEFAULT_ERROR_LEVEL

	local errorToContext = SentryReporterUtility.parseErrorToContext(errorReport)
	local threadsToSentry = SentryReporterUtility.parseThreadsToSentry(errorReport.threads)

	if FFlagLuaAppSentryReportIxpLayersAsFeatureFlags then
		errorToContext.flags = buildIxpFeatureFlagsContext(self._ixpService or game:GetService("IXPService"))
	end

	local stacktrace
	if threadsToSentry and threadsToSentry.values then
		for _, value in ipairs(threadsToSentry.values) do
			if value.main == true or value.crashed == true then
				stacktrace = value.stacktrace
				break
			end
		end
	end

	local latestBreadcrumbs2
	if defineFastFlag and errorReport.breadcrumbs and #errorReport.breadcrumbs > 0 then
		latestBreadcrumbs2 = latestBreadcrumbs(errorReport.breadcrumbs) -- inferred equivalent call
	end

	if self._shouldLogDevelopmentInfo then
		print("[Sentry] Report Context:", errorToContext)
		print("[Sentry] Threads:", threadsToSentry)
		print("[Sentry] Main Stacktrace:", stacktrace)
		print("[Sentry] Level:", level)
		print("[Sentry] Breadcrumbs:", latestBreadcrumbs2)
	end

	self._sentryClient:capture_exception(
		{
			type = "LuaError",
			message = message,
			stacktrace = stacktrace,
		},
		level,
		errorToContext,
		threadsToSentry,
		function(p, p2, p3)
			self:_handleSentryExceptionCallback(p, p2, p3, log)
		end,
		latestBreadcrumbs2,
		errorReport.timestamp,
		errorReport.tags
	)

	return true
end

function SentryReporter:_sendLogToReport(_: string, value: string?)
	if type(value) ~= "string" or #value == 0 then
		return
	end

	pcall(function() end)
end

function SentryReporter:_generateLog()
	if self._generateLogMethod ~= nil and tick() - self._lastLogTime > self._logIntervalInSeconds then
		self._lastLogTime = tick()

		local success, result = pcall(function()
			return self._generateLogMethod()
		end)

		if success and type(result) == "string" and #result > 0 then
			return result
		end
	end

	return nil
end

function SentryReporter:_generateErrorReport(p: string, p2: string, stackDetails, p3, level)
	local errorReport

	if type(stackDetails) == "table" then
		local v = if level ~= nil then Cryo.Dictionary.join(stackDetails, { level = level }) else stackDetails
		errorReport = ErrorReport.fromDetails(v)
	else
		errorReport = ErrorReport.fromMessageAndStack(p, p2, level)

		if type(stackDetails) == "string" then
			errorReport:addAnnotations({ stackDetails = stackDetails })
		end
	end
	errorReport.timestamp = os.time()

	if p3 ~= nil then
		errorReport:addCustomMetadata(p3)
	end

	errorReport:addAttributes(self._sharedAttributes)

	if self._sharedAnnotations and next(self._sharedAnnotations) ~= nil then
		errorReport:addAnnotations(self._sharedAnnotations)
	end

	if self._processErrorReportMethod ~= nil then
		errorReport = self._processErrorReportMethod(errorReport)
	end

	local log = self:_generateLog()

	return errorReport, log
end

function SentryReporter:reportErrorImmediately(p: string, p2: string, stackDetails, p3, level)
	if not self._isEnabled then
		return
	end

	local errorReport, log = self:_generateErrorReport(p, p2, stackDetails, p3, level)

	self:sendErrorReport(errorReport, log)
end

function SentryReporter:_getQueueForLevel(level)
	if self._errorLevelQueue ~= nil and (level or Constants.DEFAULT_ERROR_LEVEL) == "error" then
		return self._errorLevelQueue
	end

	return self._debugLevelQueue
end

function SentryReporter:reportErrorDeferred(p: string, p2: string, stackDetails, p3, level)
	if not self._isEnabled then
		return
	end
	local errorKey = buildErrorKey(p, p2) -- inferred equivalent call
	local queue = self:_getQueueForLevel(level)
	local v = {
		errorReport = nil,
		log = nil,
	}

	if not queue:hasError(errorKey) then
		local errorReport, log = self:_generateErrorReport(p, p2, stackDetails, p3, level)

		v = {
			errorReport = errorReport,
			log = log,
		}
	end

	if self._errorQueuedCallback ~= nil then
		self._errorQueuedCallback()
	end

	queue:addError(errorKey, v)
end

function SentryReporter:reportAllErrors()
	if self._debugLevelQueue ~= nil then
		self._debugLevelQueue:reportAllErrors()
	end

	if self._errorLevelQueue ~= nil then
		self._errorLevelQueue:reportAllErrors()
	end
end

function SentryReporter:stop()
	self._isEnabled = false

	if self._debugLevelQueue ~= nil then
		self:reportAllErrors()
		self._debugLevelQueue:stopTimer()
	end

	if self._errorLevelQueue ~= nil then
		self._errorLevelQueue:stopTimer()
	end
end

function SentryReporter:updateSharedAttributes(p)
	local joined = Cryo.Dictionary.join(self._sharedAttributes, p)

	local iAttributes, err = IAttributes(joined)
	if not iAttributes then
		if isDevelopmentMode then
			assert(iAttributes, err)
		else
			return
		end
	end

	self._sharedAttributes = joined
end

function SentryReporter:setTag(p: string, tag: string)
	self._sentryClient:set_tag(p, tag)
end

function SentryReporter:setUser(user)
	self._sentryClient:set_user(user)
end

function SentryReporter:updateSharedAnnotations(p)
	local joined = Cryo.Dictionary.join(self._sharedAnnotations, p)

	local iAnnotations, err = IAnnotations(joined)
	if not iAnnotations then
		if isDevelopmentMode then
			assert(iAnnotations, err)
		else
			return
		end
	end

	self._sharedAnnotations = joined
end

return SentryReporter