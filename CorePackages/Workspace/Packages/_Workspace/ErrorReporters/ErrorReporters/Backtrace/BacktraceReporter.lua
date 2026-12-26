local parent = script:FindFirstAncestor("ErrorReporters").Parent
local RunService = game:GetService("RunService")

local Cryo = require(parent.Cryo)
local t = require(parent.t)

local BacktraceReport = require(script.Parent.BacktraceReport)
local ErrorQueue = require(script.Parent.Parent.ErrorQueue)
local FFlagLuaAppEnableBacktraceSessionInfo = require(script.Parent.Flags.FFlagLuaAppEnableBacktraceSessionInfo)

local isStudio = RunService:IsStudio()

local FIntOldestUAVersionToReportErrors = require(script.Parent.Parent.FIntOldestUAVersionToReportErrors)

local BacktraceReporter = {}
BacktraceReporter.__index = BacktraceReporter

local strictInterface = t.strictInterface({
	httpService = t.some(
		t.instanceOf("HttpService"),
		t.interface({
			JSONEncode = t.callback,
			JSONDecode = t.callback,
			RequestInternal = t.callback,
		})
	),
	token = t.string,
	processErrorReportMethod = t.optional(t.callback),
	queueOptions = t.optional(t.table),
	generateLogMethod = t.optional(t.callback),
	logIntervalInSeconds = t.optional(t.numberPositive),
})

function BacktraceReporter.new(data)
	local success, result = strictInterface(data)
	local v

	if success then
		v = {
			_isEnabled = true,
			_httpService = data.httpService,
			_errorQueue = nil,
			_reportUrl = game:GetFastString("ErrorUploadToBacktraceBaseUrl") .. "token=" .. data.token,
			_processErrorReportMethod = data.processErrorReportMethod,

			_sharedAttributes = {},
			_sharedAnnotations = {},
			_generateLogMethod = data.generateLogMethod,
			_logIntervalInSeconds = data.logIntervalInSeconds or 60,
			_lastLogTime = 0,
		}
	elseif isStudio or _G.__DEV__ then
		error("invalid arguments for BacktraceReporter: " .. result)
	else
		v = { _isEnabled = false }
	end

	setmetatable(v, BacktraceReporter)

	if v._isEnabled then
		v._errorQueue = ErrorQueue.new(function(...)
			v:_reportErrorFromErrorQueue(...)
		end, data.queueOptions)

		v._errorQueue:startTimer()
	end

	return v
end

function BacktraceReporter:isTooOldToReportErrors(): boolean
	local robloxVersion = RunService:GetRobloxVersion()
	local number = tonumber(string.match(robloxVersion, ".(%d+)."))
	if not number then
		return false
	end
	return number < FIntOldestUAVersionToReportErrors
end

function BacktraceReporter:sendErrorReport(report, log)
	if not self._isEnabled then
		return
	end

	if self:isTooOldToReportErrors() then
		return
	end

	if isStudio or _G.__DEV__ then
		assert(report:validate())
	end

	local success, result = pcall(function()
		return self._httpService:JSONEncode(report)
	end)

	if not success then
		warn("Cannot convert report to Json")
		return
	end

	pcall(function()
		local internal = self._httpService:RequestInternal({
			Url = self._reportUrl .. "&format=json",
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = result,
		})

		internal:Start(function(_, p)
			if p.StatusCode == 200 and log ~= nil then
				local success, result = pcall(function()
					return self._httpService:JSONDecode(p.Body)
				end)

				if success and result._rxid ~= nil then
					self:_sendLogToReport(result._rxid, log)
				end
			end
		end)
	end)
end

function BacktraceReporter:_sendLogToReport(rxid, body)
	if type(body) ~= "string" or #body == 0 then
		return
	end

	pcall(function()
		local internal = self._httpService:RequestInternal({
			Url = self._reportUrl .. "&object=" .. rxid .. "&attachment_name=log.txt",
			Method = "POST",
			Headers = { ["Content-Type"] = "text/plain" },
			Body = body,
		})

		internal:Start(function(_, _) end)
	end)
end

function BacktraceReporter:_generateLog()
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

function BacktraceReporter:_generateErrorReport(p, p2, stackDetails, p3)
	local backtraceReport
	if type(stackDetails) == "table" then
		backtraceReport = BacktraceReport.fromDetails(stackDetails)
	else
		backtraceReport = BacktraceReport.fromMessageAndStack(p, p2)
	end

	if FFlagLuaAppEnableBacktraceSessionInfo and p3 ~= nil then
		backtraceReport:addAttributes(p3)
	end

	backtraceReport:addAttributes(self._sharedAttributes)
	backtraceReport:addAnnotations(self._sharedAnnotations)

	if type(stackDetails) == "string" and stackDetails ~= "" then
		backtraceReport:addAnnotations({ stackDetails = stackDetails })
	end

	return backtraceReport
end

function BacktraceReporter:reportErrorImmediately(p, p2, stackDetails, p3)
	if not self._isEnabled then
		return
	end

	local errorReport = self:_generateErrorReport(p, p2, stackDetails, p3)

	if self._processErrorReportMethod ~= nil then
		errorReport = self._processErrorReportMethod(errorReport)
	end

	local log = self:_generateLog()

	self:sendErrorReport(errorReport, log)
end

function BacktraceReporter:reportErrorDeferred(p, p2, stackDetails, p3)
	if not self._isEnabled then
		return
	end

	local text = string.format("%s | %s", p, p2)
	local v = {}

	if not self._errorQueue:hasError(text) then
		local backtraceReport = self:_generateErrorReport(p, p2, stackDetails, p3)

		if self._processErrorReportMethod ~= nil then
			backtraceReport = self._processErrorReportMethod(backtraceReport)
		end

		v = {
			backtraceReport = backtraceReport,
			log = self:_generateLog(),
		}
	end

	self._errorQueue:addError(text, v)
end

function BacktraceReporter:_reportErrorFromErrorQueue(_, p, errorCount)
	local backtraceReport = p.backtraceReport
	local log = p.log

	backtraceReport:addAttributes({ ErrorCount = errorCount })

	self:sendErrorReport(backtraceReport, log)
end

local IAttributes = BacktraceReport.IAttributes

function BacktraceReporter:updateSharedAttributes(p)
	local joined = Cryo.Dictionary.join(self._sharedAttributes, p)

	local iAttributes, err = IAttributes(joined)
	if not iAttributes then
		if isStudio or _G.__DEV__ then
			assert(iAttributes, err)
		else
			return
		end
	end

	self._sharedAttributes = joined
end

local IAnnotations = BacktraceReport.IAnnotations

function BacktraceReporter:updateSharedAnnotations(p)
	local joined = Cryo.Dictionary.join(self._sharedAnnotations, p)

	local iAnnotations, err = IAnnotations(joined)
	if not iAnnotations then
		if isStudio or _G.__DEV__ then
			assert(iAnnotations, err)
		else
			return
		end
	end

	self._sharedAnnotations = joined
end

function BacktraceReporter:reportAllErrors()
	if self._errorQueue ~= nil then
		self._errorQueue:reportAllErrors()
	end
end

function BacktraceReporter:stop()
	self._isEnabled = false

	if self._errorQueue ~= nil then
		self:reportAllErrors()
		self._errorQueue:stopTimer()
	end
end

return BacktraceReporter