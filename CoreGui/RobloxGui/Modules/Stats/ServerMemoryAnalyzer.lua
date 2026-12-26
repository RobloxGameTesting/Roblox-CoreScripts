local CoreGui = game:GetService("CoreGui")

local BaseMemoryAnalyzer = require(CoreGui.RobloxGui.Modules.Stats.BaseMemoryAnalyzer)
local TreeViewItem = require(CoreGui.RobloxGui.Modules.Stats.TreeViewItem)
local CommonUtil = require(CoreGui.RobloxGui.Modules.Common.CommonUtil)

local function __ReadAndSumValues(treeViewItem, items)
	local sum = 0

	for k, item in pairs(items) do
		local v = item / 1048576
		sum += v
		local child = treeViewItem:getOrMakeChildById(k)
		child:setLabelAndValue(k, v)
	end
	return sum
end

local ServerMemoryAnalyzer = {}

setmetatable(ServerMemoryAnalyzer, BaseMemoryAnalyzer)
ServerMemoryAnalyzer.__index = ServerMemoryAnalyzer

function ServerMemoryAnalyzer.new(p)
	local baseMemoryAnalyzer = BaseMemoryAnalyzer.new(p)
	setmetatable(baseMemoryAnalyzer, ServerMemoryAnalyzer)

	baseMemoryAnalyzer._cachedRootTreeViewItem = nil
	baseMemoryAnalyzer._coreTreeViewItem = nil
	baseMemoryAnalyzer._placeTreeViewItem = nil
	baseMemoryAnalyzer._untrackedTreeViewItem = nil

	baseMemoryAnalyzer._isVisible = false

	return baseMemoryAnalyzer
end

function ServerMemoryAnalyzer:filterServerMemoryTreeStats(player)
	if player.ServerMemoryTree == nil then
		return {}
	end
	return player.ServerMemoryTree
end

function ServerMemoryAnalyzer:updateWithTreeStats(items)
	local v = 0

	if self._cachedRootTreeViewItem == nil then
		self._cachedRootTreeViewItem = TreeViewItem.new("root", nil)

		self._coreTreeViewItem = self._cachedRootTreeViewItem:getOrMakeChildById("CoreMemory")
		self._placeTreeViewItem = self._cachedRootTreeViewItem:getOrMakeChildById("PlaceMemory")
		self._untrackedTreeViewItem = self._cachedRootTreeViewItem:getOrMakeChildById("UntrackedMemory")
	end

	for k, item in pairs(items) do
		if k == "totalServerMemory" then
			v = item / 1048576
		elseif k == "developerTags" then
			local sum = __ReadAndSumValues(self._placeTreeViewItem, item)
			self._placeTreeViewItem:setLabelAndValue("PlaceMemory", sum)
		elseif k == "internalCategories" then
			local sum = __ReadAndSumValues(self._coreTreeViewItem, item)
			self._coreTreeViewItem:setLabelAndValue("CoreMemory", sum)
		end
	end

	self._cachedRootTreeViewItem:setLabelAndValue("Memory", v)

	local difference = v - (self._coreTreeViewItem:getValue() + self._placeTreeViewItem:getValue())
	self._untrackedTreeViewItem:setLabelAndValue("UntrackedMemory", difference)

	self:renderUpdates()
end

function ServerMemoryAnalyzer:getMemoryUsageTree()
	return self._cachedRootTreeViewItem
end

function ServerMemoryAnalyzer:setVisible(isVisible)
	self._isVisible = isVisible
	if self._isVisible then
		self:renderUpdates()
	end
end

return ServerMemoryAnalyzer