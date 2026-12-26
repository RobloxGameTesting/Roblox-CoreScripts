local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local BaseMemoryAnalyzer = require(CoreGui.RobloxGui.Modules.Stats.BaseMemoryAnalyzer)
local CommonUtil = require(CoreGui.RobloxGui.Modules.Common.CommonUtil)
local StatsUtils = require(CoreGui.RobloxGui.Modules.Stats.StatsUtils)
local TreeViewItem = require(CoreGui.RobloxGui.Modules.Stats.TreeViewItem)

local function __GetMemoryPerformanceStatsItem(): Instance? -- 1 equivalent call inferred from this helper
	local performanceStats = Stats and Stats:FindFirstChild("PerformanceStats")
	if performanceStats == nil then
		return nil
	end

	local performanceStat = performanceStats:FindFirstChild(
		StatsUtils.StatNames[StatsUtils.StatType_Memory]
	)
	return performanceStat
end

local function __FillInMemoryUsageTreeRecursive(rootTreeViewItem, performanceStat)
	local name = performanceStat.Name
	local memoryAnalyzerStatName = StatsUtils.GetMemoryAnalyzerStatName(name)
	local value = performanceStat:GetValue()

	rootTreeViewItem:setLabelAndValue(memoryAnalyzerStatName, value)

	local children = performanceStat:GetChildren()

	local list = CommonUtil.SortByName(children)

	for _, item in ipairs(list) do
		local name2 = item.Name
		local child = rootTreeViewItem:getOrMakeChildById(name2)
		__FillInMemoryUsageTreeRecursive(child, item)
	end
end

local ClientMemoryAnalyzer = {}

setmetatable(ClientMemoryAnalyzer, BaseMemoryAnalyzer)
ClientMemoryAnalyzer.__index = ClientMemoryAnalyzer

function ClientMemoryAnalyzer.new(p)
	local baseMemoryAnalyzer = BaseMemoryAnalyzer.new(p)
	setmetatable(baseMemoryAnalyzer, ClientMemoryAnalyzer)

	baseMemoryAnalyzer._rootTreeViewItem = nil

	baseMemoryAnalyzer._shouldListenForUpdates = false

	baseMemoryAnalyzer._spawnedLoopScheduled = false

	return baseMemoryAnalyzer
end

function ClientMemoryAnalyzer:startListeningForUpdates()
	self._shouldListenForUpdates = true

	if self._spawnedLoopScheduled then
		return
	end
	self._spawnedLoopScheduled = true

	spawn(function()
		while self._shouldListenForUpdates do
			self:refreshMemoryUsageTree()
			self:renderUpdates()
			wait(1)
		end

		self._spawnedLoopScheduled = false
	end)
end

function ClientMemoryAnalyzer:stopListeningForUpdates()
	self._shouldListenForUpdates = false
end

function ClientMemoryAnalyzer:refreshMemoryUsageTree()
	if self._rootTreeViewItem == nil then
		self._rootTreeViewItem = TreeViewItem.new("root", nil)
	end
	local performanceStat = __GetMemoryPerformanceStatsItem() -- inferred equivalent call
	if performanceStat == nil then
		return nil
	end

	__FillInMemoryUsageTreeRecursive(self._rootTreeViewItem, performanceStat)
end

function ClientMemoryAnalyzer:getMemoryUsageTree()
	return self._rootTreeViewItem
end

return ClientMemoryAnalyzer