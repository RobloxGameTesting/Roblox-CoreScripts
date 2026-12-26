local Signal = require(script.Parent.Parent.Parent.Signal)
local CircularBuffer = require(script.Parent.Parent.Parent.CircularBuffer)
local Constants = require(script.Parent.Parent.Parent.Constants)
local ChartHeaderNames = Constants.MemoryFormatting.ChartHeaderNames

local newDevConsoleMaxGraphCount = tonumber(settings():GetFVariable("NewDevConsoleMaxGraphCount"))

local functions = {
	[ChartHeaderNames[1]] = function(a, b): boolean
		return a.name < b.name
	end,
	[ChartHeaderNames[2]] = function(a, b): boolean
		return a.dataStats.dataSet:back().data < b.dataStats.dataSet:back().data
	end,
}

local getClientReplicator = require(script.Parent.Parent.Parent.Util.getClientReplicator)

local ServerMemoryData = {}
ServerMemoryData.__index = ServerMemoryData

function ServerMemoryData.new()
	local self = {}

	setmetatable(self, ServerMemoryData)
	self._init = false
	self._isRunning = false
	self._totalMemory = 0

	self._memoryData = {}
	self._memoryDataSorted = {}

	self._coreTreeData = {}
	self._coreTreeDataSorted = {}

	self._placeTreeData = {}
	self._placeTreeDataSorted = {}

	self._placeScriptTreeData = {}
	self._placeScriptTreeDataSorted = {}

	self._coreScriptTreeData = {}
	self._coreScriptTreeDataSorted = {}

	self._treeViewUpdated = Signal.new()
	self._sortType = ChartHeaderNames[1]

	return self
end

function ServerMemoryData:updateEntry(dataStats, list, name, p)
	if not dataStats[name] then
		local circularBuffer = CircularBuffer.new(newDevConsoleMaxGraphCount)

		circularBuffer:push_back({
			data = p,
			time = self._lastUpdate,
		})

		dataStats[name] = {
			min = p,
			max = p,
			dataSet = circularBuffer,
		}

		local v = {
			name = name,
			dataStats = dataStats[name],
		}

		table.insert(list, v)
	else
		local max = dataStats[name].max
		local min = dataStats[name].min

		local v = {
			data = p,
			time = self._lastUpdate,
		}

		local result = dataStats[name].dataSet:push_back(v)

		if result then
			local iterator = dataStats[name].dataSet:iterator()
			local result2 = iterator:next()
			if max == result.data then
				max = min
				while result2 do
					max = max > result2.data and max or result2.data
					result2 = iterator:next()
				end
			end
			if min == result.data then
				min = max
				while result2 do
					min = min < result2.data and min or result2.data
					result2 = iterator:next()
				end
			end
		end

		dataStats[name].max = max < p and p or max
		dataStats[name].min = min < p and min or p
	end
end

function ServerMemoryData:updateEntryList(treeData, treeDataSorted, items)
	local sum = 0
	for k, item in pairs(items) do
		local v = item / 1048576
		sum += v

		self:updateEntry(treeData, treeDataSorted, k, v)
	end

	for name, _ in pairs(treeData) do
		if items[name] == nil then
			treeData[name] = nil

			for index, item in ipairs(treeDataSorted) do
				if name == item.name then
					table.remove(treeDataSorted, index)
					break
				end
			end
		end
	end

	return sum
end

function ServerMemoryData:updateWithTreeStats(serverMemoryTree)
	local state = {
		PlaceMemory = 0,
		CoreMemory = 0,
		UntrackedMemory = 0,
		PlaceScriptMemory = 0,
		CoreScriptMemory = 0,
	}

	for k, item in pairs(serverMemoryTree) do
		if k == "totalServerMemory" then
			self._totalMemory = item / 1048576
		elseif k == "developerTags" then
			state.PlaceMemory = self:updateEntryList(self._placeTreeData, self._placeTreeDataSorted, item)
		elseif k == "internalCategories" then
			state.CoreMemory = self:updateEntryList(self._coreTreeData, self._coreTreeDataSorted, item)
		elseif k == "placeScriptMemoryCategories" then
			state.PlaceScriptMemory = self:updateEntryList(
				self._placeScriptTreeData,
				self._placeScriptTreeDataSorted,
				item
			)
		elseif k == "coreScriptMemoryCategories" then
			state.CoreScriptMemory = self:updateEntryList(
				self._coreScriptTreeData,
				self._coreScriptTreeDataSorted,
				item
			)
		end
	end

	state.UntrackedMemory = self._totalMemory - state.PlaceMemory - state.CoreMemory

	if self._init then
		for k, state2 in pairs(state) do
			self:updateEntry(
				self._memoryData.Memory.children,
				self._memoryData.Memory.sortedChildren,
				k,
				state2
			)
		end

		self:updateEntry(self._memoryData, self._memoryDataSorted, "Memory", self._totalMemory)
	else
		local children = {}
		local sortedChildren = {}

		for k, state2 in pairs(state) do
			self:updateEntry(children, sortedChildren, k, state2)
		end

		self:updateEntry(self._memoryData, self._memoryDataSorted, "Memory", self._totalMemory)

		children.PlaceMemory.children = self._placeTreeData
		children.PlaceMemory.sortedChildren = self._placeTreeDataSorted

		children.CoreMemory.children = self._coreTreeData
		children.CoreMemory.sortedChildren = self._coreTreeDataSorted

		children.PlaceScriptMemory.children = self._placeScriptTreeData
		children.PlaceScriptMemory.sortedChildren = self._placeScriptTreeDataSorted

		children.CoreScriptMemory.children = self._coreScriptTreeData
		children.CoreScriptMemory.sortedChildren = self._coreScriptTreeDataSorted

		self._memoryData.Memory.children = children
		self._memoryData.Memory.sortedChildren = sortedChildren

		self._init = true
	end
end

function ServerMemoryData:totalMemSignal()
	return self._totalMemoryUpdated
end

function ServerMemoryData:treeUpdatedSignal()
	return self._treeViewUpdated
end

function ServerMemoryData:getSortType()
	return self._sortType
end

local function recursiveSort(memoryDataSorted, comparator)
	table.sort(memoryDataSorted, comparator)
	for _, item in pairs(memoryDataSorted) do
		if item.dataStats.sortedChildren then
			recursiveSort(item.dataStats.sortedChildren, comparator)
		end
	end
end

function ServerMemoryData:setSortType(sortType)
	if functions[sortType] then
		self._sortType = sortType
		recursiveSort(self._memoryDataSorted, functions[self._sortType])
	else
		error(string.format("attempted to pass invalid sortType: %s", tostring(sortType)), 2)
	end
end

function ServerMemoryData:getMemoryData()
	return self._memoryDataSorted
end

function ServerMemoryData:isRunning()
	return self._isRunning
end

function ServerMemoryData:start()
	local clientReplicator = getClientReplicator()
	if clientReplicator and not self._statsListenerConnection then
		self._statsListenerConnection = clientReplicator.StatsReceived:connect(function(p)
			if not p.ServerMemoryTree then
				return
			end
			self._lastUpdate = os.time()

			local serverMemoryTree = p.ServerMemoryTree
			if serverMemoryTree then
				self:updateWithTreeStats(serverMemoryTree)
				self._treeViewUpdated:Fire(self._memoryDataSorted)
			end
		end)
		clientReplicator:RequestServerStats(true)
		self._isRunning = true
	end
end

function ServerMemoryData:stop()
	local clientReplicator = getClientReplicator()
	if clientReplicator then
		clientReplicator:RequestServerStats(false)
		self._statsListenerConnection:Disconnect()
		self._isRunning = false
	end
end

return ServerMemoryData