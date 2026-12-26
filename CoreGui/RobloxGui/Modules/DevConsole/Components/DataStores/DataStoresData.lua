local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Signal = require(script.Parent.Parent.Parent.Signal)

local newDevConsoleMaxGraphCount = tonumber(settings():GetFVariable("NewDevConsoleMaxGraphCount"))

local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local DataStoresData = {}
DataStoresData.__index = DataStoresData

function DataStoresData.new()
	local self = {}
	setmetatable(self, DataStoresData)

	self._dataStoresUpdated = Signal.new()
	self._dataStoresData = {}
	self._dataStoresDataCount = 0
	self._lastUpdateTime = 0
	self._isRunning = false
	return self
end

function DataStoresData:Signal()
	return self._dataStoresUpdated
end

function DataStoresData:getCurrentData()
	return self._dataStoresData, self._dataStoresDataCount
end

function DataStoresData:updateValue(key, value)
	if not self._dataStoresData[key] then
		local circularBuffer = CircularBuffer.new(newDevConsoleMaxGraphCount)
		circularBuffer:push_back({
			value = value,
			time = self._lastUpdateTime,
		})

		self._dataStoresData[key] = {
			max = value,
			min = value,
			dataSet = circularBuffer,
		}
	else
		local entry = self._dataStoresData[key]
		local max = entry.max
		local min = entry.min

		local v = {
			value = value,
			time = self._lastUpdateTime,
		}
		local result = self._dataStoresData[key].dataSet:push_back(v)

		if result then
			local iterator = self._dataStoresData[key].dataSet:iterator()
			local result2 = iterator:next()
			if max == result.value then
				max = min
				while result2 do
					max = max > result2.value and max or result2.value
					result2 = iterator:next()
				end
			end
			if min == result.value then
				min = max
				while result2 do
					min = min < result2.value and min or result2.value
					result2 = iterator:next()
				end
			end
		end

		self._dataStoresData[key].max = max < value and value or max
		self._dataStoresData[key].min = min < value and min or value
	end
end

function DataStoresData:isRunning()
	return self._isRunning
end

function DataStoresData:start()
	local clientReplicator = getClientReplicator()
	if clientReplicator and not self._statsListenerConnection then
		self._statsListenerConnection = clientReplicator.StatsReceived:connect(function(p)
			local dataStoreBudget = p.DataStoreBudget
			self._lastUpdateTime = os.time()
			if dataStoreBudget then
				local dataStoresDataCount = 0
				for k, v in pairs(dataStoreBudget) do
					if type(v) == "number" then
						self:updateValue(k, v)
						dataStoresDataCount += 1
					end
				end
				self._dataStoresDataCount = dataStoresDataCount
				self._dataStoresUpdated:Fire(self._dataStoresData, self._dataStoresDataCount)
			end
		end)
		clientReplicator:RequestServerStats(true)
		self._isRunning = true
	end
end

function DataStoresData:stop()
	if self._statsListenerConnection then
		self._statsListenerConnection:Disconnect()
		self._statsListenerConnection = nil
	end
	self._isRunning = false
end

return DataStoresData