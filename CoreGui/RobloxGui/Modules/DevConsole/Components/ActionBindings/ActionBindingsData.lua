local ContextActionService = game:GetService("ContextActionService")
local Signal = require(script.Parent.Parent.Parent.Signal)

local Constants = require(script.Parent.Parent.Parent.Constants)
local ChartHeaderNames = Constants.ActionBindingsFormatting.ChartHeaderNames

local functions = {
	[ChartHeaderNames[1]] = function(a, b): boolean
		return a.counter < b.counter
	end,
	[ChartHeaderNames[2]] = function(a, b): boolean
		if a.actionInfo.priorityLevel == b.actionInfo.priorityLevel then
			return a.counter < b.counter
		end
		return a.actionInfo.priorityLevel < b.actionInfo.priorityLevel
	end,
	[ChartHeaderNames[3]] = function(p, p2)
		if p.actionInfo.isCore == p2.actionInfo.isCore then
			return p.counter < p2.counter
		end
		return p.actionInfo.isCore
	end,

	[ChartHeaderNames[4]] = function(a, b): boolean
		return a.name:lower() < b.name:lower()
	end,
	[ChartHeaderNames[5]] = function(a, b): boolean
		return tostring(a.actionInfo.inputTypes[1]) < tostring(b.actionInfo.inputTypes[1])
	end,
}

local ActionBindingsData = {}
ActionBindingsData.__index = ActionBindingsData

function ActionBindingsData.new()
	local self = {}
	setmetatable(self, ActionBindingsData)

	self._bindingsUpdated = Signal.new()
	self._bindingsData = {}
	self._bindingCounter = 0
	self._sortedBindingData = {}
	self._sortType = ChartHeaderNames[1]
	self._isRunning = false
	return self
end

function ActionBindingsData:setSortType(sortType)
	if functions[sortType] then
		self._sortType = sortType
		table.sort(self._sortedBindingData, functions[self._sortType])
		self._bindingsUpdated:Fire(self._sortedBindingData)
	else
		error(string.format("attempted to pass invalid sortType: %s", tostring(sortType)), 2)
	end
end

function ActionBindingsData:getSortType()
	return self._sortType
end

function ActionBindingsData:Signal()
	return self._bindingsUpdated
end

function ActionBindingsData:getCurrentData()
	return self._sortedBindingData
end

function ActionBindingsData:updateBindingDataEntry(name, p)
	if p == nil then
		self._bindingsData[name] = nil
		for index, v in pairs(self._sortedBindingData) do
			if v.name == name then
				table.remove(self._sortedBindingData, index)
				return
			end
		end
	elseif self._bindingsData[name] then
		self._bindingsData[name] = p
	else
		self._bindingCounter += 1
		self._bindingsData[name] = p
		local v = {
			name = name,
			actionInfo = self._bindingsData[name],
			counter = self._bindingCounter,
		}
		table.insert(self._sortedBindingData, v)
	end
end

function ActionBindingsData:isRunning()
	return self._isRunning
end

function ActionBindingsData:start()
	local allBoundActionInfo = ContextActionService:GetAllBoundActionInfo()
	for k, v in pairs(allBoundActionInfo) do
		v.isCore = false
		self:updateBindingDataEntry(k, v)
	end

	local allBoundCoreActionInfo = ContextActionService:GetAllBoundCoreActionInfo()
	for k, v in pairs(allBoundCoreActionInfo) do
		v.isCore = true
		self:updateBindingDataEntry(k, v)
	end

	if not self._actionChangedConnection then
		self._actionChangedConnection = ContextActionService.BoundActionChanged:connect(
			function(name, name2, p)
				self:updateBindingDataEntry(name, nil)
				self:updateBindingDataEntry(name2, p)
				self._bindingsUpdated:Fire(self._sortedBindingData)
			end
		)
	end
	if not self._actionAddedConnection then
		self._actionAddedConnection = ContextActionService.BoundActionAdded:connect(
			function(name, _, p, isCore)
				p.isCore = isCore
				self:updateBindingDataEntry(name, p)
				self._bindingsUpdated:Fire(self._sortedBindingData)
			end
		)
	end
	if not self._actionRemovedConnection then
		self._actionRemovedConnection = ContextActionService.BoundActionRemoved:connect(
			function(name, _, _)
				self:updateBindingDataEntry(name, nil)
				self._bindingsUpdated:Fire(self._sortedBindingData)
			end
		)
	end
	self._isRunning = true
end

function ActionBindingsData:stop()
	if self.actionChangedConnector then
		self.actionChangedConnector:Disconnect()
		self.actionChangedConnector = nil
	end
	if self.actionAddedConnector then
		self.actionAddedConnector:Disconnect()
		self.actionAddedConnector = nil
	end
	if self.actionRemovedConnector then
		self.actionRemovedConnector:Disconnect()
		self.actionRemovedConnector = nil
	end
	self._isRunning = false
end

return ActionBindingsData