local FFlagDevConsoleKeyCollisionFix = require(script.Parent.Flags.FFlagDevConsoleKeyCollisionFix)

local Signal = require(script.Parent.Parent.Parent.Signal)
local SoundService = game:GetService("SoundService")
local TextService = game:GetService("TextService")
local MeshContentProvider = game:GetService("MeshContentProvider")
local KeyframeSequenceProvider = game:GetService("KeyframeSequenceProvider")

local Stats = game:GetService("Stats")
local StatsUtils = require(script.Parent.Parent.Parent.Parent.Stats.StatsUtils)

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

local ClientMemoryData = {}
ClientMemoryData.__index = ClientMemoryData

function ClientMemoryData.new()
	local self = {}
	setmetatable(self, ClientMemoryData)

	self._pollingId = 0
	self._totalMemory = 0
	self._memoryData = {}
	self._memoryDataSorted = {}
	self._treeViewUpdatedSignal = Signal.new()
	self._totalMemoryUpdated = Signal.new()
	self._sortType = ChartHeaderNames[1]
	self._isRunning = false

	self._doGranularMemUpdate = {}
	self._granularMemTable = {}

	return self
end

local function GetMemoryPerformanceStatsItem(): Instance? -- 1 equivalent call inferred from this helper
	local performanceStats = Stats and Stats:FindFirstChild("PerformanceStats")
	if not performanceStats then
		return nil
	end
	local performanceStat = performanceStats:FindFirstChild(
		StatsUtils.StatNames[StatsUtils.StatType_Memory]
	)
	return performanceStat
end

local function fetchSoundMemoryData()
	local soundMemoryData = SoundService:GetSoundMemoryData()
	local soundMemoryData2 = {}

	for name, value in pairs(soundMemoryData) do
		table.insert(soundMemoryData2, {
			name = name,
			value = value,
		})
	end

	table.sort(soundMemoryData2, function(a, b)
		return a.value > b.value
	end)

	return soundMemoryData2
end

local function fetchGraphicsTextureMemoryData()
	local paginatedMemory = Stats:GetPaginatedMemoryByTexture(Enum.TextureQueryType.NonHumanoid, 0, 100)
	local statsPaginatedMemory = Stats:GetPaginatedMemoryByTexture(Enum.TextureQueryType.NonHumanoidOrphaned, 0, 100)
	local graphicsTextureMemoryData = {}

	local function aggregateData(graphicsTextureMemoryData, paginatedMemory)
		for _, result in ipairs(paginatedMemory.Results) do
			local value = result.MemoryInBytes / 1048576
			table.insert(graphicsTextureMemoryData, {
				name = result.TextureId,
				value = value,
			})
		end
	end

	aggregateData(graphicsTextureMemoryData, paginatedMemory)
	aggregateData(graphicsTextureMemoryData, statsPaginatedMemory)

	table.sort(graphicsTextureMemoryData, function(a, b)
		return a.value > b.value
	end)
	return graphicsTextureMemoryData
end

local function fetchGraphicsTextureCharacterMemoryData()
	local paginatedMemory = Stats:GetPaginatedMemoryByTexture(Enum.TextureQueryType.Humanoid, 0, 100)
	local statsPaginatedMemory = Stats:GetPaginatedMemoryByTexture(Enum.TextureQueryType.HumanoidOrphaned, 0, 100)
	local graphicsTextureCharacterMemoryData = {}

	local function aggregateData(graphicsTextureCharacterMemoryData, paginatedMemory)
		for _, result in ipairs(paginatedMemory.Results) do
			local value = result.MemoryInBytes / 1048576
			local moreInfo = {}

			local textureId = result.TextureId
			local texts = {}
			for _, text in pairs(string.split(textureId, " ")) do
				local text2 = string.sub(text, 1, 2)
				if text2 == "T[" then
					table.insert(texts, text)
				end
			end

			local set = {}
			for _, text in pairs(texts) do
				local text2 = string.split(text, ".mesh:")[2]

				local start = string.find(text2, ":", 12)

				if start ~= nil then
					start -= 1
				end
				local text3 = string.sub(text2, 1, start)
				set[text3] = true
			end

			for name, _ in pairs(set) do
				table.insert(moreInfo, { name = name })
			end

			table.sort(moreInfo, function(a, b)
				return a.name < b.name
			end)

			if FFlagDevConsoleKeyCollisionFix then
				table.insert(graphicsTextureCharacterMemoryData, {
					name = "Composite Texture",
					id = result.TextureId,
					value = value,
					moreInfo = moreInfo,
				})
			else
				table.insert(graphicsTextureCharacterMemoryData, {
					name = "Composite Texture",
					value = value,
					moreInfo = moreInfo,
				})
			end
		end
	end
	aggregateData(graphicsTextureCharacterMemoryData, paginatedMemory)
	aggregateData(graphicsTextureCharacterMemoryData, statsPaginatedMemory)

	return graphicsTextureCharacterMemoryData
end

local function fetchGraphicsMeshPartsMemoryData()
	local contentMemoryData = MeshContentProvider:getContentMemoryData()
	local graphicsMeshPartsMemoryData = {}

	for name, v in pairs(contentMemoryData) do
		table.insert(graphicsMeshPartsMemoryData, {
			name = name,
			value = v / 1048576,
		})
	end

	table.sort(graphicsMeshPartsMemoryData, function(a, b)
		return a.value > b.value
	end)

	return graphicsMeshPartsMemoryData
end

local function fetchFuncAnimation()
	local memStats = KeyframeSequenceProvider:GetMemStats()
	local funcAnimation = {}

	for name, memStat in pairs(memStats) do
		table.insert(funcAnimation, {
			name = name,
			value = memStat / 1048576,
		})
	end

	table.sort(funcAnimation, function(a, b)
		return a.value > b.value
	end)

	return funcAnimation
end

local function fetchFontMemoryData()
	local fontMemoryData = TextService:GetFontMemoryData()
	local fontMemoryData2 = {}

	for name, v in pairs(fontMemoryData) do
		table.insert(fontMemoryData2, {
			name = name,
			value = v / 1048576,
		})
	end

	table.sort(fontMemoryData2, function(a, b)
		return a.value > b.value
	end)

	return fontMemoryData2
end

function ClientMemoryData:updateCachedData(memoryAnalyzerStatName, callback)
	if self._doGranularMemUpdate[memoryAnalyzerStatName] then
		self._doGranularMemUpdate[memoryAnalyzerStatName] = false
		self._granularMemTable[memoryAnalyzerStatName] = callback()
	end
end

function ClientMemoryData:getAdditionalMemoryFunc(memoryAnalyzerStatName)
	local v
	if memoryAnalyzerStatName == "Sounds" then
		v = fetchSoundMemoryData
	elseif memoryAnalyzerStatName == "GraphicsTexture" then
		v = fetchGraphicsTextureMemoryData
	elseif memoryAnalyzerStatName == "GraphicsTextureCharacter" then
		v = fetchGraphicsTextureCharacterMemoryData
	elseif memoryAnalyzerStatName == "GraphicsMeshParts" then
		v = fetchGraphicsMeshPartsMemoryData
	elseif memoryAnalyzerStatName == "csgDictionary" then
	elseif memoryAnalyzerStatName == "Animation" then
		v = fetchFuncAnimation
	elseif memoryAnalyzerStatName == "gui/FontData" and game:GetEngineFeature("TextServiceGetFontMemoryData") then
		v = fetchFontMemoryData
	end

	if v then
		return function()
			self:updateCachedData(memoryAnalyzerStatName, v)
			return self._granularMemTable[memoryAnalyzerStatName]
		end
	end

	return nil
end

function ClientMemoryData:recursiveUpdateEntry(memoryData, memoryDataSorted, memoryPerformanceStatsItem)
	local memoryAnalyzerStatName = StatsUtils.GetMemoryAnalyzerStatName(memoryPerformanceStatsItem.DisplayName)
	local value = memoryPerformanceStatsItem:GetValue()

	local children = memoryPerformanceStatsItem:GetChildren()

	if not memoryData[memoryAnalyzerStatName] then
		local circularBuffer = CircularBuffer.new(newDevConsoleMaxGraphCount)

		circularBuffer:push_back({
			data = value,
			time = self._lastUpdate,
		})

		memoryData[memoryAnalyzerStatName] = {
			min = value,
			max = value,
			dataSet = circularBuffer,
			children = #children > 0 and {},
			sortedChildren = #children > 0 and {},
		}

		local additionalMemoryFunc = self:getAdditionalMemoryFunc(memoryAnalyzerStatName)
		if additionalMemoryFunc then
			memoryData[memoryAnalyzerStatName].additionalInfoFunc = additionalMemoryFunc
			self._doGranularMemUpdate[memoryAnalyzerStatName] = true
		end

		local v = {
			name = memoryAnalyzerStatName,
			dataStats = memoryData[memoryAnalyzerStatName],
		}

		table.insert(memoryDataSorted, v)
	else
		local max = memoryData[memoryAnalyzerStatName].max
		local min = memoryData[memoryAnalyzerStatName].min

		local v = {
			data = value,
			time = self._lastUpdate,
		}

		if
			memoryData[memoryAnalyzerStatName].additionalInfoFunc
			and memoryData[memoryAnalyzerStatName].dataSet:back().data ~= v.data
		then
			self._doGranularMemUpdate[memoryAnalyzerStatName] = true
		end

		local result = memoryData[memoryAnalyzerStatName].dataSet:push_back(v)

		if result then
			local iterator = memoryData[memoryAnalyzerStatName].dataSet:iterator()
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

		memoryData[memoryAnalyzerStatName].max = max < value and value or max
		memoryData[memoryAnalyzerStatName].min = min < value and min or value
	end

	local dataStat = memoryData[memoryAnalyzerStatName]

	local displayNameSet = {}

	for _, child in ipairs(children) do
		displayNameSet[child.DisplayName] = true

		self:recursiveUpdateEntry(
			dataStat.children,
			dataStat.sortedChildren,
			child
		)
	end

	if dataStat.children then
		for name, _ in pairs(dataStat.children) do
			if displayNameSet[name] == nil then
				dataStat.children[name] = nil

				for index, sortedChild in ipairs(dataStat.sortedChildren) do
					if name == sortedChild.name then
						table.remove(dataStat.sortedChildren, index)
						break
					end
				end
			end
		end
	end
end

function ClientMemoryData:totalMemSignal()
	return self._totalMemoryUpdated
end

function ClientMemoryData:treeUpdatedSignal()
	return self._treeViewUpdatedSignal
end

function ClientMemoryData:getSortType()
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

function ClientMemoryData:setSortType(sortType)
	if functions[sortType] then
		self._sortType = sortType

		recursiveSort(self._memoryDataSorted, functions[self._sortType])
	else
		error(string.format("attempted to pass invalid sortType: %s", tostring(sortType)), 2)
	end
end

function ClientMemoryData:getMemoryData()
	return self._memoryDataSorted
end

function ClientMemoryData:isRunning()
	return self._isRunning
end

function ClientMemoryData:start()
	spawn(function()
		self._pollingId += 1
		local pollingId = self._pollingId
		self._isRunning = true
		while pollingId == self._pollingId do
			local memoryPerformanceStatsItem = GetMemoryPerformanceStatsItem() -- inferred equivalent call
			if not memoryPerformanceStatsItem then
				return
			end
			self._lastUpdate = os.time()
			self:recursiveUpdateEntry(self._memoryData, self._memoryDataSorted, memoryPerformanceStatsItem)

			if self._totalMemory ~= memoryPerformanceStatsItem:getValue() then
				self._totalMemory = memoryPerformanceStatsItem:getValue()
				self._totalMemoryUpdated:Fire(self._totalMemory)
			end

			self._treeViewUpdatedSignal:Fire(self._memoryDataSorted)

			wait(3)
		end
		self._isRunning = false
	end)
end

function ClientMemoryData:stop()
	self._pollingId += 1
end

return ClientMemoryData