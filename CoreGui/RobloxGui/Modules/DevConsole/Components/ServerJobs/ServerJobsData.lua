local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Signal = require(script.Parent.Parent.Parent.Signal)

local Constants = require(script.Parent.Parent.Parent.Constants)
local ChartHeaderNames = Constants.ServerJobsFormatting.ChartHeaderNames

local newDevConsoleMaxGraphCount = tonumber(settings():GetFVariable("NewDevConsoleMaxGraphCount"))

local functions = {
	[ChartHeaderNames[1]] = function(a, b): boolean
		return a.name < b.name
	end,
	[ChartHeaderNames[2]] = function(a, b): boolean
		return a.dataStats.dataSet:back().data[1] < b.dataStats.dataSet:back().data[1]
	end,
	[ChartHeaderNames[3]] = function(a, b): boolean
		return a.dataStats.dataSet:back().data[2] < b.dataStats.dataSet:back().data[2]
	end,
	[ChartHeaderNames[4]] = function(a, b): boolean
		return a.dataStats.dataSet:back().data[3] < b.dataStats.dataSet:back().data[3]
	end,
}

local minOfTable = require(script.Parent.Parent.Parent.Util.minOfTable)
local maxOfTable = require(script.Parent.Parent.Parent.Util.maxOfTable)
local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local ServerJobsData = {}
ServerJobsData.__index = ServerJobsData

function ServerJobsData.new()
	local self = {}
	setmetatable(self, ServerJobsData)

	self._serverJobsUpdated = Signal.new()
	self._serverJobsData = {}
	self._sortedJobsData = {}
	self._sortType = ChartHeaderNames[1]
	self._lastUpdate = 0
	self._isRunning = false

	return self
end

function ServerJobsData:setSortType(sortType)
	if functions[sortType] then
		self._sortType = sortType

		table.sort(self._sortedJobsData, functions[self._sortType])
	else
		error(string.format("attempted to pass invalid sortType: %s", tostring(sortType)), 2)
	end
end

function ServerJobsData:getSortType()
	return self._sortType
end

function ServerJobsData:Signal()
	return self._serverJobsUpdated
end

function ServerJobsData:getCurrentData()
	return self._sortedJobsData
end

function ServerJobsData:updateServerJobsData(jobs)
	self._lastUpdate = os.time()
	for name, job in pairs(jobs) do
		if not self._serverJobsData[name] then
			local circularBuffer = CircularBuffer.new(newDevConsoleMaxGraphCount)
			circularBuffer:push_back({
				data = job,
				time = self._lastUpdate,
			})

			self._serverJobsData[name] = {
				max = job,
				min = job,
				dataSet = circularBuffer,
			}

			local v = {
				name = name,
				dataStats = self._serverJobsData[name],
			}

			table.insert(self._sortedJobsData, v)
		else
			local dict = {}
			for k, v in pairs(self._serverJobsData[name].max) do
				dict[k] = v
			end

			local dict2 = {}
			for k, v in pairs(self._serverJobsData[name].min) do
				dict2[k] = v
			end

			local v = {
				data = job,
				time = self._lastUpdate,
			}

			local result = self._serverJobsData[name].dataSet:push_back(v)

			if result then
				for k, v2 in pairs(result.data) do
					if dict[k] == v2 then
						local iterator = self._serverJobsData[name].dataSet:iterator()
						local result2 = iterator:next()
						dict[k] = dict2[k]

						while result2 do
							dict[k] = result2.data[k] < dict[k] and dict[k] or result2.data[k]
							result2 = iterator:next()
						end
					end
				end
				for k, v2 in pairs(result.data) do
					if dict2[k] == v2 then
						local iterator = self._serverJobsData[name].dataSet:iterator()
						local result2 = iterator:next()
						dict2[k] = dict[k]

						while result2 do
							dict2[k] = dict2[k] < result2.data[k] and dict2[k] or result2.data[k]
							result2 = iterator:next()
						end
					end
				end
			end

			self._serverJobsData[name].max = maxOfTable(dict, job)
			self._serverJobsData[name].min = minOfTable(dict2, job)
		end
	end
end

function ServerJobsData:isRunning()
	return self._isRunning
end

function ServerJobsData:start()
	local clientReplicator = getClientReplicator()
	if clientReplicator and not self._statsListenerConnection then
		self._statsListenerConnection = clientReplicator.StatsReceived:connect(function(p)
			local jobs = p.Jobs

			if jobs then
				self:updateServerJobsData(jobs)
				self._serverJobsUpdated:Fire(self._sortedJobsData)
			end
		end)
		clientReplicator:RequestServerStats(true)
		self._isRunning = true
	end
end

function ServerJobsData:stop()
	if self._statsListenerConnection then
		self._statsListenerConnection:Disconnect()
		self._statsListenerConnection = nil
		self._isRunning = false
	end
end

return ServerJobsData