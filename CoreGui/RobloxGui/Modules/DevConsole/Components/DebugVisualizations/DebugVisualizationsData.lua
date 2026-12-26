local Signal = require(script.Parent.Parent.Parent.Signal)

local Constants = require(script.Parent.Parent.Parent.Constants)
local ChartHeaderNames = Constants.DebugVisualizationsFormatting.ChartHeaderNames

local DebugVisualizationsStaticContent = require(script.Parent.DebugVisualizationsStaticContent)
local defineFastFlag = game:DefineFastFlag("SlimDevConsole2", false)
local defineFastFlag2 = game:DefineFastFlag("SlimTintModeTelemetry", false)
local DebugVisualizationsTelemetry = require(script.Parent.DebugVisualizationsTelemetry)

local functions = {
	[ChartHeaderNames[1]] = function(a, b): boolean
		return a.name < b.name
	end,
	[ChartHeaderNames[2]] = function(p, p2)
		return if p.settingInfo.Value ~= p2.settingInfo.Value then p.settingInfo.Value else p.name < p2.name
	end,
	[ChartHeaderNames[3]] = function(a, b): boolean
		if a.settingInfo.Type ~= b.settingInfo.Type then
			return a.settingInfo.Type < b.settingInfo.Type
		end
		return a.name < b.name
	end,
	[ChartHeaderNames[4]] = function(a, b): boolean
		return a.name < b.name
	end,
}

local DebugVisualizationsData = {}
DebugVisualizationsData.__index = DebugVisualizationsData

function DebugVisualizationsData.new()
	local self = {}
	setmetatable(self, DebugVisualizationsData)

	self._visualizationsUpdated = Signal.new()
	self._visualizationsData = {}
	self._visualizationCounter = 0
	self._sortedVisualizationData = {}
	self._sortType = ChartHeaderNames[3]
	self._isRunning = false
	return self
end

function DebugVisualizationsData:setSortType(sortType)
	if functions[sortType] then
		self._sortType = sortType
		table.sort(self._sortedVisualizationData, functions[self._sortType])
		self._visualizationsUpdated:Fire(self._sortedVisualizationData)
	else
		error(string.format("attempted to pass invalid sortType: %s", tostring(sortType)), 2)
	end
end

function DebugVisualizationsData:getSortType()
	return self._sortType
end

function DebugVisualizationsData:Signal()
	return self._visualizationsUpdated
end

function DebugVisualizationsData:getCurrentData()
	return self._sortedVisualizationData
end

function DebugVisualizationsData:updateDebugVisualizationDataEntry(name, p)
	if p == nil then
		self._visualizationsData[name] = nil
		for index, v in pairs(self._sortedVisualizationData) do
			if v.name == name then
				table.remove(self._sortedVisualizationData, index)
				return
			end
		end
	elseif self._visualizationsData[name] then
		self._visualizationsData[name] = p
	else
		self._visualizationCounter += 1
		self._visualizationsData[name] = p
		local v = {
			name = name,
			settingInfo = self._visualizationsData[name],
			valueChangeCallback = function(p, value)
				self:_toggleValue(p, value)
			end,
			counter = self._visualizationCounter,
		}
		table.insert(self._sortedVisualizationData, v)
	end
end

function DebugVisualizationsData:isRunning()
	return self._isRunning
end

function DebugVisualizationsData:_toggleValue(key: string, value)
	if defineFastFlag then
		local entry = self._visualizationsData[key]
		if entry and entry.Kind == "Dropdown" then
			local service = settings():GetService(entry.Service)
			service[entry.Setter](service, value)
			entry.Value = value
			if defineFastFlag2 and key == "SlimTintMode" then
				DebugVisualizationsTelemetry.logSlimTintModeSelected(value)
			end
			table.sort(self._sortedVisualizationData, functions[self._sortType])
			self._visualizationsUpdated:Fire(self._sortedVisualizationData)
			return
		end
	end

	local physics = settings().Physics
	if physics[key] ~= nil then
		if value and self._visualizationsData[key].Type == "Box" then
			for _, v in pairs(self._visualizationsData) do
				if v.Type == "Box" and physics[v.Name] ~= nil then
					physics[v.Name] = false
					self._visualizationsData[v.Name].Value = false
				end
			end
		end

		physics[key] = value
		self._visualizationsData[key].Value = value

		table.sort(self._sortedVisualizationData, functions[self._sortType])
		self._visualizationsUpdated:Fire(self._sortedVisualizationData)
	end
end

function _constructInfo(key, data)
	local value
	local dropDownList
	local enumItems

	if defineFastFlag and data.kind == "Dropdown" then
		local success, result = pcall(function()
			return settings():GetService(data.service)
		end)
		if success and result then
			value = result[data.getter](result)
			local availableTintModes = result:GetAvailableTintModes(Enum.SlimViewContext.Player, true)
			enumItems = {}
			dropDownList = {}
			for i, availableTintMode in ipairs(availableTintModes) do
				enumItems[i] = Enum.SlimTintMode[availableTintMode]
				dropDownList[i] = availableTintMode
			end
		end
	else
		local physics = settings().Physics
		value = false
		if physics[key] ~= nil then
			value = physics[key]
		end
	end

	local tagstring = ""
	for i, tag in ipairs(data.tags) do
		tagstring ..= tag
		tagstring ..= i ~= #data.tags and ", " or ""
	end

	local state = {
		Name = data.name,
		Value = value,
		Type = data.type,
		Kind = if defineFastFlag then data.kind else nil,
		Tags = data.tags,
		Tagstring = tagstring,
		Description = data.description,
		LearnMoreUrl = if defineFastFlag then data.learnMoreUrl else nil,
	}

	if defineFastFlag and data.kind == "Dropdown" then
		state.DropDownList = dropDownList
		state.EnumItems = enumItems
		state.Service = data.service
		state.Setter = data.setter
	end

	return state
end

function DebugVisualizationsData:start()
	for k, data in pairs(DebugVisualizationsStaticContent) do
		self:updateDebugVisualizationDataEntry(k, _constructInfo(k, data))
	end
	table.sort(self._sortedVisualizationData, functions[self._sortType])
	self._isRunning = true
end

function DebugVisualizationsData:stop()
	self._isRunning = false
end

return DebugVisualizationsData