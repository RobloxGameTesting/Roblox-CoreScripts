local LogService = game:GetService("LogService")
local TextService = game:GetService("TextService")

local Constants = require(script.Parent.Parent.Parent.Constants)
local MainWindow = Constants.DefaultFontSize.MainWindow
local Log = Constants.Font.Log
local MaxStringSize = Constants.LogFormatting.MaxStringSize

local EnumToMsgTypeName = Constants.EnumToMsgTypeName

local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Signal = require(script.Parent.Parent.Parent.Signal)

local newDevConsoleMaxLogCount = tonumber(settings():GetFVariable("NewDevConsoleMaxLogCount"))
local patterns = { "ClassDescriptor failed to learn", "EventDescriptor failed to learn", "Type failed to learn" }

local convertTimeStamp = require(script.Parent.Parent.Parent.Util.convertTimeStamp)

local LogData = {}
LogData.__index = LogData

local function messageEntry(text: string, p: string, kind: number, context)
	local charCount = #text
	local message
	if charCount < MaxStringSize then
		message = string.format("%s -- %s", p, text)
	else
		message = string.format("%s -- %s", p, string.sub(text, 1, MaxStringSize))
	end

	local textSize = TextService:GetTextSize(message, MainWindow, Log, Vector2.new())

	if context and next(context) == nil then
		context = nil
	end

	return {
		Message = message,
		CharCount = charCount,
		Type = kind,
		Dims = textSize,
		Context = context,
		Expanded = false,
	}
end

local function ignoreWarningMessageOnAdd(p)
	if p.Type ~= Enum.MessageType.MessageWarning.Value then
		return false
	end
	local found = false
	for _, pattern in ipairs(patterns) do
		if string.find(p.Message, pattern) ~= nil then
			found = true
			break
		end
	end
	return found
end

local function isMessageFiltered(p, filters, searchTerm): boolean
	if #searchTerm == 0 and not next(filters) then
		return false
	end

	if next(filters) and not filters[EnumToMsgTypeName[p.Type]] then
		return false
	end

	if #searchTerm > 0 and string.find(p.Message:lower(), searchTerm:lower()) == nil then
		return false
	end

	return true
end

local function validActiveFilters(filters) -- 3 equivalent calls inferred from this helper
	local v = false
	for _, filter in pairs(filters) do
		v = v or filter
	end
	return v
end

local function filterMessages(logDataSearched, object, filters, searchTerm)
	logDataSearched:reset()
	local validActiveFilters2 = validActiveFilters(filters) -- inferred equivalent call
	if #searchTerm == 0 and not validActiveFilters2 then
		return
	end

	local count = 0
	local result = object:next()
	while result do
		if isMessageFiltered(result, filters, searchTerm) then
			count += 1
			logDataSearched:push_back(result)
		end
		result = object:next()
	end

	if count == 0 then
		if #searchTerm > 0 then
			local messageEntry2 = messageEntry(string.format('"%s" was not found', searchTerm), "", 0)
			logDataSearched:push_back(messageEntry2)
		else
			local messageEntry2 = messageEntry("No Messages were found", "", 0)
			logDataSearched:push_back(messageEntry2)
		end
	end
end

function LogData:checkErrorWarningCounter(value)
	if value == Enum.MessageType.MessageWarning.Value then
		self._warningCount += 1
		self._errorWarningSignal:Fire(self._errorCount, self._warningCount)
	elseif value == Enum.MessageType.MessageError.Value then
		self._errorCount += 1
		self._errorWarningSignal:Fire(self._errorCount, self._warningCount)
	end
end

function LogData.new(isClient)
	local self = {}
	setmetatable(self, LogData)

	self._initialized = false
	self._isRunning = false
	self._isClient = isClient

	self._logData = CircularBuffer.new(newDevConsoleMaxLogCount)
	self._logDataSearched = CircularBuffer.new(newDevConsoleMaxLogCount)
	self._searchTerm = ""

	self._commandLineHistory = CircularBuffer.new(100)
	self._commandLineIndex = 0

	self._filters = {}
	for _, key in pairs(EnumToMsgTypeName) do
		self._filters[key] = true
	end

	self._errorCount = isClient and 0
	self._warningCount = isClient and 0
	self._logDataUpdate = Signal.new()
	self._errorWarningSignal = isClient and Signal.new()
	self._filterUpdated = Signal.new()

	return self
end

function LogData:Signal()
	return self._logDataUpdate
end

function LogData:errorWarningSignal()
	return self._errorWarningSignal
end

function LogData:filterUpdatedSignal()
	return self._filterUpdated
end

function LogData:setSearchTerm(searchTerm)
	if self._searchTerm ~= searchTerm then
		self._searchTerm = searchTerm

		if self._searchTerm == "" then
			self._logDataSearched:reset()
			self._logDataUpdate:Fire(self._logData)
		else
			filterMessages(
				self._logDataSearched,
				self._logData:iterator(),
				self._filters,
				self._searchTerm
			)
			self._logDataUpdate:Fire(self._logDataSearched)
		end
	end
end

function LogData:getSearchTerm()
	return self._searchTerm
end

function LogData:getCommandLineHistory()
	return self._commandLineHistory
end

function LogData:getCommandLineIndex()
	return self._commandLineIndex
end

function LogData:setCommandLineIndex(commandLineIndex)
	self._commandLineIndex = commandLineIndex
end

function LogData:getFilters()
	return self._filters
end

function LogData:setFilter(key, filter)
	local filter2 = self._filters[key]
	self._filters[key] = filter

	if not validActiveFilters(self._filters) then -- inferred equivalent call
		self._filters[key] = filter2
		return
	end

	filterMessages(
		self._logDataSearched,
		self._logData:iterator(),
		self._filters,
		self._searchTerm
	)
	self._logDataUpdate:Fire(self._logDataSearched)
	self._filterUpdated:Fire()
end

function LogData:setFilters(filters)
	self._filters = filters

	if not validActiveFilters(filters) then -- inferred equivalent call
		self._logDataSearched:reset()
		self._logDataUpdate:Fire(self._logData)
		return
	end

	filterMessages(
		self._logDataSearched,
		self._logData:iterator(),
		self._filters,
		self._searchTerm
	)
	self._logDataUpdate:Fire(self._logDataSearched)
	self._filterUpdated:Fire()
end

function LogData:getLogData()
	if #self._logDataSearched:getData() > 0 then
		return self._logDataSearched
	end
	return self._logData
end

function LogData:getErrorWarningCount()
	return self._errorCount, self._warningCount
end

function LogData:isRunning()
	return self._initialized
end

function LogData:start()
	if self._isClient then
		if not self._initialized then
			self._initialized = true
			local list = {}
			if #list == 0 then
				local logHistory = LogService:GetLogHistory()
				for _, v in ipairs(logHistory) do
					local messageEntry2 = messageEntry(
						v.message or "[DevConsole Error 1]",
						convertTimeStamp(v.timestamp),
						v.messageType.Value,
						v.context
					)
					if not ignoreWarningMessageOnAdd(messageEntry2) then
						self:checkErrorWarningCounter(v.messageType.Value)
						self._logData:push_back(messageEntry2)
					end
				end
			end
		end

		self._connection = LogService.MessageOut:connect(function(message, messageType, context)
			local messageEntry2 = messageEntry(
				message or "[DevConsole Error 2]",
				convertTimeStamp(os.time()),
				messageType.Value,
				context
			)

			if not ignoreWarningMessageOnAdd(messageEntry2) then
				self:checkErrorWarningCounter(messageType.Value)
				self._logData:push_back(messageEntry2)

				if #self._logDataSearched:getData() > 0 then
					if isMessageFiltered(messageEntry2, self._filters, self._searchTerm) then
						self._logDataSearched:push_back(messageEntry2)
						self._logDataUpdate:Fire(self._logDataSearched)
					end
				else
					self._logDataUpdate:Fire(self._logData)
				end
			end
		end)
	else
		self._connection = LogService.ServerMessageOut:connect(function(value, p, p2, context)
			local messageEntry2 = messageEntry(
				value or "[DevConsole Error 3]",
				convertTimeStamp(p2),
				p.Value,
				context
			)

			if not ignoreWarningMessageOnAdd(messageEntry2) then
				self._logData:push_back(messageEntry2)

				if #self._logDataSearched:getData() > 0 then
					if isMessageFiltered(messageEntry2, self._filters, self._searchTerm) then
						self._logDataSearched:push_back(messageEntry2)
						self._logDataUpdate:Fire(self._logDataSearched)
					end
				else
					self._logDataUpdate:Fire(self._logData)
				end
			end
		end)

		pcall(function()
			self._variantConnection = LogService.ServerContextOut:connect(function(options)
				if type(options) == "table" and options._structuredContext then
					local message = options._message or ""
					local messageType = options._messageType or 0
					local timestamp = options._timestamp or 0
					local structuredContext = options._structuredContext

					local messageEntry2 = messageEntry(
						message,
						convertTimeStamp(timestamp),
						messageType,
						structuredContext
					)

					if not ignoreWarningMessageOnAdd(messageEntry2) then
						self._logData:push_back(messageEntry2)

						if #self._logDataSearched:getData() > 0 then
							if isMessageFiltered(messageEntry2, self._filters, self._searchTerm) then
								self._logDataSearched:push_back(messageEntry2)
								self._logDataUpdate:Fire(self._logDataSearched)
							end
						else
							self._logDataUpdate:Fire(self._logData)
						end
					end
				end
			end)
		end)

		LogService:RequestServerOutput()
	end

	self._isRunning = true
end

function LogData:stop()
	self._initialized = false
	self._isRunning = false

	if self._connection then
		self._connection:Disconnect()
	end
	if self._variantConnection then
		self._variantConnection:Disconnect()
	end
end

return LogData