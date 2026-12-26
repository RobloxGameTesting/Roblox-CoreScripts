local LogService = game:GetService("LogService")
local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Signal = require(script.Parent.Parent.Parent.Signal)

local Constants = require(script.Parent.Parent.Parent.Constants)
local ChartHeaderNames = Constants.NetworkFormatting.ChartHeaderNames

local newDevConsoleMaxHttpCount = tonumber(settings():GetFVariable("NewDevConsoleMaxHttpCount"))

local functions = {
	[ChartHeaderNames[1]] = function(a, b): boolean
		return a.Num < b.Num
	end,
	[ChartHeaderNames[2]] = function(a, b): boolean
		return a.Method < b.Method
	end,
	[ChartHeaderNames[3]] = function(a, b): boolean
		return a.Status < b.Status
	end,
	[ChartHeaderNames[4]] = function(a, b): boolean
		return a.Time < b.Time
	end,
	[ChartHeaderNames[5]] = function(a, b): boolean
		return a.RequestType < b.RequestType
	end,
	[ChartHeaderNames[6]] = function(a, b): boolean
		return a.Url < b.Url
	end,
}

local function newHttpEntry(num, method, status, time, requestType, url, response) -- 1 equivalent call inferred from this helper
	return {
		Num = num,
		Method = method,
		Status = status,
		Time = time,
		RequestType = requestType,
		Url = url,
		Response = response,
	}
end

local NetworkData = {}
NetworkData.__index = NetworkData

function NetworkData.new(isClient)
	local self = {}
	setmetatable(self, NetworkData)

	self._isRunning = false
	self._isClient = isClient
	self._httpResultSignal = isClient and LogService.HttpResultOut or LogService.ServerHttpResultOut

	self._httpEntryAdded = Signal.new()
	self._httpSummaryTable = {}
	self._httpSummaryCount = 0
	self._httpEntryBuffer = CircularBuffer.new(newDevConsoleMaxHttpCount)

	self._httpLifeTimeEntryCount = 0
	self._sortType = ChartHeaderNames[1]
	return self
end

function NetworkData:addHttpEntry(data)
	self._httpLifeTimeEntryCount += 1

	local httpEntry = newHttpEntry( -- inferred equivalent call
		self._httpLifeTimeEntryCount, data.Method, data.Status, data.Time, data.RequestType, data.URL, data.Response
	)

	self._httpEntryBuffer:push_back(httpEntry)

	local requestType = data.RequestType
	local httpSummary = self._httpSummaryTable[requestType]

	if httpSummary then
		httpSummary.RequestCount += 1
		if data.Status >= 400 then
			httpSummary.FailedCount += 1
		end

		httpSummary.AverageTime = (
			httpSummary.AverageTime * httpSummary.RequestCount
			+ data.Time
			- httpSummary.AverageTime
		)
			/ httpSummary.RequestCount

		if data.Time < httpSummary.MinTime then
			httpSummary.MinTime = data.Time
		end
		if data.Time > httpSummary.MaxTime then
			httpSummary.MaxTime = data.Time
		end
	else
		self._httpSummaryCount += 1

		self._httpSummaryTable[requestType] = {
			RequestType = requestType,
			RequestCount = 1,
			FailedCount = 0,
			AverageTime = data.Time,
			MinTime = data.Time,
			MaxTime = data.Time,
		}

		if data.Status >= 400 then
			self._httpSummaryTable[data.RequestType].FailedCount = 1
		end
	end
end

function NetworkData:setSortType(sortType)
	if functions[sortType] then
		self._sortType = sortType
		self._httpEntryAdded:Fire(
			self._httpSummaryTable,
			self._httpSummaryCount,
			self:getSortedEntries()
		)
	else
		error(string.format("attempted to pass invalid sortType: %s", tostring(sortType)), 2)
	end
end

function NetworkData:getSortType()
	return self._sortType
end

function NetworkData:resetHttpEntryList()
	self._httpSummaryTable = {}
	self._httpEntryBuffer:reset()
	self._httpLifeTimeEntryCount = 0
	if self._isClient then
		local httpResultHistory = LogService:GetHttpResultHistory()

		if httpResultHistory then
			for _, data in pairs(httpResultHistory) do
				self:addHttpEntry(data)
			end
		end
	end
end

function NetworkData:Signal()
	return self._httpEntryAdded
end

function NetworkData:getSortedEntries()
	local iterator = self._httpEntryBuffer:iterator()
	local sortedEntry = iterator:next()
	local sortedEntries = {}
	local i = 1

	while sortedEntry do
		sortedEntries[i] = sortedEntry
		i += 1
		sortedEntry = iterator:next()
	end

	table.sort(sortedEntries, functions[self._sortType])

	return sortedEntries
end

function NetworkData:getCurrentData()
	return {
		summaryTable = self._httpSummaryTable,
		summaryCount = self._httpSummaryCount,
		entryList = self:getSortedEntries(),
	}
end

function NetworkData:isRunning()
	return self._isRunning
end

function NetworkData:start()
	if not self._httpResultConnection then
		if self._additionHttpSetup then
			self._additionHttpSetup()
		end

		self._httpResultConnection = self._httpResultSignal:connect(function(data)
			self:addHttpEntry(data)
			self._httpEntryAdded:Fire(
				self._httpSummaryTable,
				self._httpSummaryCount,
				self:getSortedEntries()
			)
		end)

		self:resetHttpEntryList()

		if not self._isClient then
			self._onHttpResultApprovedConnection = LogService.OnHttpResultApproved:connect(function(flag)
				LogService:RequestHttpResultApproved()
				if flag then
					self._onHttpResultApprovedConnection:Disconnect()
					self._onHttpResultApprovedConnection = nil
				end
			end)
			LogService:RequestServerHttpResult()
		end
		self._isRunning = true
	end
end

function NetworkData:stop()
	if self._httpResultConnection then
		self._httpResultConnection:Disconnect()
		self._httpResultConnection = nil
	end
	self._isRunning = false
end

return NetworkData