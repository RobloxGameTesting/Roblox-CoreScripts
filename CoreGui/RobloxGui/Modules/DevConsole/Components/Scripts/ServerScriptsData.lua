local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Signal = require(script.Parent.Parent.Parent.Signal)

local Constants = require(script.Parent.Parent.Parent.Constants)
local newDevConsoleMaxGraphCount = tonumber(settings():GetFVariable("NewDevConsoleMaxGraphCount"))

local ChartHeaderNames = Constants.ServerScriptsFormatting.ChartHeaderNames

local functions = {
	[ChartHeaderNames[1]] = function(a, b): boolean
		return a.dataStats.dataSet:back().name < b.dataStats.dataSet:back().name
	end,
	[ChartHeaderNames[2]] = function(a, b): boolean
		return a.dataStats.dataSet:back().data[1] < b.dataStats.dataSet:back().data[1]
	end,
	[ChartHeaderNames[3]] = function(a, b): boolean
		return a.dataStats.dataSet:back().data[2] < b.dataStats.dataSet:back().data[2]
	end,
}

local minOfTable = require(script.Parent.Parent.Parent.Util.minOfTable)
local maxOfTable = require(script.Parent.Parent.Parent.Util.maxOfTable)
local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local ServerScriptsData = {}
ServerScriptsData.__index = ServerScriptsData

function ServerScriptsData.new()
	local self = {}
	setmetatable(self, ServerScriptsData)

	self._serverScriptsUpdated = Signal.new()
	self._serverScriptsData = {}
	self._lastUpdate = 0
	self._sortedScriptsData = {}
	self._sortType = ChartHeaderNames[1]
	self._isRunning = false

	return self
end

function ServerScriptsData:setSortType(sortType)
	if functions[sortType] then
		self._sortType = sortType

		table.sort(self._sortedScriptsData, functions[self._sortType])
	else
		error(string.format("attempted to pass invalid sortType: %s", tostring(sortType)), 2)
	end
end

function ServerScriptsData:getSortType()
	return self._sortType
end

function ServerScriptsData:Signal()
	return self._serverScriptsUpdated
end

function ServerScriptsData:getCurrentData()
	return self._sortedScriptsData
end

function ServerScriptsData:updateScriptsData(scripts)
	self._lastUpdate = os.time()
	for name, Script in pairs(scripts) do
		if not self._serverScriptsData[name] then
			local circularBuffer = CircularBuffer.new(newDevConsoleMaxGraphCount)
			circularBuffer:push_back({
				data = Script,
				time = self._lastUpdate,
			})

			self._serverScriptsData[name] = {
				max = Script,
				min = Script,
				dataSet = circularBuffer,
			}

			local v = {
				name = name,
				dataStats = self._serverScriptsData[name],
			}

			table.insert(self._sortedScriptsData, v)
		else
			local dict = {}
			for k, v in pairs(self._serverScriptsData[name].max) do
				dict[k] = v
			end

			local dict2 = {}
			for k, v in pairs(self._serverScriptsData[name].min) do
				dict2[k] = v
			end

			local v = {
				data = Script,
				time = self._lastUpdate,
			}

			local result = self._serverScriptsData[name].dataSet:push_back(v)

			if result then
				for k, v2 in pairs(result.data) do
					if dict[k] == v2 then
						local iterator = self._serverScriptsData[name].dataSet:iterator()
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
						local iterator = self._serverScriptsData[name].dataSet:iterator()
						local result2 = iterator:next()
						dict2[k] = dict[k]

						while result2 do
							dict2[k] = dict2[k] < result2.data[k] and dict2[k] or result2.data[k]
							result2 = iterator:next()
						end
					end
				end
			end

			self._serverScriptsData[name].max = maxOfTable(dict, Script)
			self._serverScriptsData[name].min = minOfTable(dict2, Script)
		end
	end
end

function ServerScriptsData:isRunning()
	return self._isRunning
end

function ServerScriptsData:start()
	local clientReplicator = getClientReplicator()
	if clientReplicator and not self._statsListenerConnection then
		self._statsListenerConnection = clientReplicator.StatsReceived:connect(function(p)
			if p then
				self._lastUpdate = os.time()

				local scripts = p.Scripts
				if scripts then
					self:updateScriptsData(scripts)
				end

				self._serverScriptsUpdated:Fire(self._sortedScriptsData)
			end
		end)
		clientReplicator:RequestServerStats(true)
		self._isRunning = true
	end
end

function ServerScriptsData:stop()
	if self._statsListenerConnection then
		self._statsListenerConnection:Disconnect()
		self._statsListenerConnection = nil
	end
	self._isRunning = false
end

return ServerScriptsData