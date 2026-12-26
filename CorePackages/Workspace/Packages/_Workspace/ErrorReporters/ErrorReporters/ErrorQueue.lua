local Package = script.Parent.Parent

local RunService = game:GetService("RunService")

local Cryo = require(Package.Cryo)
local t = require(Package.t)

local ErrorQueue = {}
ErrorQueue.__index = ErrorQueue

local tuple = t.tuple(
	t.callback,
	t.optional(t.strictInterface({
		queueTimeLimit = t.optional(t.numberPositive),
		queueErrorLimit = t.optional(t.numberPositive),
		queueKeyLimit = t.optional(t.numberPositive),
		flushImmediately = t.optional(t.boolean),
	}))
)

function ErrorQueue.new(reportMethod, options)
	assert(tuple(reportMethod, options))

	local options2 = options or {}

	local self = {
		_reportMethod = reportMethod,
		_queueTimeLimit = options2.queueTimeLimit or 30,
		_queueErrorLimit = options2.queueErrorLimit or 30,
		_queueKeyLimit = options2.queueKeyLimit or 10,
		_flushImmediately = options2.flushImmediately == true,

		_errors = {},
		_totalErrorCount = 0,
		_totalKeyCount = 0,
		_runningTime = 0,
		_renderSteppedConnection = nil,
	}

	setmetatable(self, ErrorQueue)

	return self
end

function ErrorQueue:hasError(value: string): boolean
	if type(value) ~= "string" or value == "" then
		return false
	end
	return self._errors[value] ~= nil
end

function ErrorQueue:addError(value: string, data)
	if type(value) ~= "string" or value == "" then
		return
	end

	if self._errors[value] then
		self._errors[value].count = self._errors[value].count + 1
	else
		self._errors[value] = {
			data = data,
			count = 1,
		}
		self._totalKeyCount += 1
	end

	self._totalErrorCount += 1

	if self:isReadyToReport() then
		self:reportAllErrors()
	end
end

function ErrorQueue:isReadyToReport(): boolean
	return self._totalKeyCount >= self._queueKeyLimit
		or self._totalErrorCount >= self._queueErrorLimit
		or self._totalErrorCount > 0 and self._runningTime >= self._queueTimeLimit
end

function ErrorQueue:reportAllErrors()
	local joined = Cryo.Dictionary.join(self._errors, {})

	self._errors = {}
	self._totalErrorCount = 0
	self._totalKeyCount = 0
	self._runningTime = 0

	for k, v in pairs(joined) do
		self._reportMethod(k, v.data, v.count)
	end
end

function ErrorQueue:_onRenderStep(dt: number)
	self._runningTime += dt

	if self:isReadyToReport() then
		self:reportAllErrors()
	end
end

function ErrorQueue:startTimer()
	if self._renderSteppedConnection == nil then
		self._runningTime = if self._flushImmediately then self._queueTimeLimit else 0

		self._renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			self:_onRenderStep(dt)
		end)
	end
end

function ErrorQueue:stopTimer()
	if self._renderSteppedConnection ~= nil then
		self._renderSteppedConnection:Disconnect()
		self._runningTime = 0
		self._renderSteppedConnection = nil
	end
end

return ErrorQueue