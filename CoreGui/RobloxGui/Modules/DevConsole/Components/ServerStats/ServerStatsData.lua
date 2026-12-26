local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Signal = require(script.Parent.Parent.Parent.Signal)

local newDevConsoleMaxGraphCount = tonumber(settings():GetFVariable("NewDevConsoleMaxGraphCount"))

local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local ServerStatsData = {}
ServerStatsData.__index = ServerStatsData

function ServerStatsData.new()
	local self = {}
	setmetatable(self, ServerStatsData)

	self._serverStatsUpdated = Signal.new()
	self._serverStatsPing = Signal.new()
	self._serverStatsData = {}
	self._serverStatsDataCount = 0
	self._lastUpdateTime = 0
	self._isRunning = false
	return self
end

function ServerStatsData:avgPing()
	return self._serverStatsPing
end

function ServerStatsData:Signal()
	return self._serverStatsUpdated
end

function ServerStatsData:getCurrentData()
	return self._serverStatsData
end

function ServerStatsData:updateValue(key, item)
	if not self._serverStatsData[key] then
		local circularBuffer = CircularBuffer.new(newDevConsoleMaxGraphCount)
		circularBuffer:push_back({
			value = item,
			time = self._lastUpdateTime,
		})
		self._serverStatsData[key] = {
			max = item,
			min = item,
			dataSet = circularBuffer,
		}
	else
		local entry = self._serverStatsData[key]
		local max = entry.max
		local min = entry.min

		local v = {
			value = item,
			time = self._lastUpdateTime,
		}

		local result = self._serverStatsData[key].dataSet:push_back(v)

		if result then
			local iterator = self._serverStatsData[key].dataSet:iterator()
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

		self._serverStatsData[key].max = max < item and item or max
		self._serverStatsData[key].min = min < item and min or item
	end
end

function ServerStatsData:isRunning()
	return self._isRunning
end

function ServerStatsData:start()
	local clientReplicator = getClientReplicator()
	if clientReplicator and not self._statsListenerConnection then
		self._statsListenerConnection = clientReplicator.StatsReceived:connect(function(items)
			if items then
				self._lastUpdateTime = os.time()
				local serverStatsDataCount = 0
				for k, item in pairs(items) do
					if type(item) == "number" then
						self:updateValue(k, item)
						serverStatsDataCount += 1
					end
				end

				self._serverStatsDataCount = serverStatsDataCount
				self._serverStatsUpdated:Fire(self._serverStatsData)
				if self._serverStatsData["Avg Data Ping ms"] then
					self._serverStatsPing:Fire(self._serverStatsData["Avg Data Ping ms"].dataSet:back().value)
				end
			end
		end)
		clientReplicator:RequestServerStats(true)
		self._isRunning = true
	end
end

function ServerStatsData:stop()
	if self._statsListenerConnection then
		self._statsListenerConnection:Disconnect()
		self._statsListenerConnection = nil
	end
	self._isRunning = false
end

return ServerStatsData