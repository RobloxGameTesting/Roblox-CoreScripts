local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")

local responsive = script:FindFirstAncestor("Responsive")
local parent = responsive.Parent

local StandardBreakpoints = require(script.Parent.CommonConfigs.StandardBreakpoints)

local InputMode = require(script.Parent.InputMode)
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal
local FindFirstAncestorWithTag = require(script.Parent.FindFirstAncestorWithTag)

local v = { __mode = "k" }
local object = setmetatable({}, v)

local class = {}
class.__index = class

local rules = StandardBreakpoints.rules

local class2 = {}
class2.__index = class2

function class2.new(config)
	local self = {
		_hasSizeRules = false,
		_hasInputRules = false,

		_config = config or {},

		_currentRule = { Key = "Default" },
		_currentKey = "Default",
	}

	local hasSizeRules = false
	local hasInputRules = false

	for _, value in config do
		hasSizeRules = hasSizeRules
			or value.minWidth ~= nil
			or value.maxWidth ~= nil
			or value.minHeight ~= nil
			or value.maxHeight ~= nil
			or value.maxRatio ~= nil
			or value.minRatio ~= nil

		hasInputRules = hasInputRules or value.preferredInput ~= nil or value.lastInput ~= nil
	end

	self._hasSizeRules = hasSizeRules
	self._hasInputRules = hasInputRules

	return setmetatable(self, class2)
end

function class2:hasSizeRules()
	return self._hasSizeRules
end
function class2:hasInputRules()
	return self._hasInputRules
end

function class2:currentRule()
	return self._currentRule
end
function class2:currentKey()
	return self._currentKey
end

function class2:resolve(p: number, p2: number, preferredInput: string, lastInput: string, spatial: boolean): boolean
	local currentKey = "Default"
	local currentRule = {}

	local ratio = p / p2

	for _, value in self._config do
		local flag = (value.minWidth == nil or p >= value.minWidth)
			and (value.maxWidth == nil or p <= value.maxWidth)
			and (value.minHeight == nil or p2 >= value.minHeight)
			and (value.maxHeight == nil or p2 <= value.maxHeight)
			and (value.minRatio == nil or ratio >= value.minRatio)
			and (value.maxRatio == nil or ratio <= value.maxRatio)
			and (value.preferredInput == nil or preferredInput == value.preferredInput)
			and (value.lastInput == nil or lastInput == value.lastInput)
			and (value.spatial == nil or spatial == value.spatial)

		if flag then
			currentRule = value
			currentKey = value.Key
			break
		end
	end

	if currentKey ~= self._currentKey then
		self._currentKey = currentKey
		self._currentRule = currentRule
		return true
	end

	return false
end

function class.new()
	local state = {
		_layerCollectorSizeConnection = nil,
		_inputModeConnection = nil,
		_vrEnabledConnection = nil,

		_vrEnabled = VRService.VREnabled,

		_changed = Signal.new(),

		_absoluteSize = Vector2.zero,
		_hasInputRules = false,
		_hasSizeRules = false,
		_refCount = 1,

		_configResolvers = { default = {} },
	}

	local self = setmetatable(state, class)

	state._inputModeConnection = InputMode.connect(function()
		if state._hasInputRules then
			self:resolve()
		end
	end)

	state._vrEnabledConnection = VRService:GetPropertyChangedSignal("VREnabled"):Connect(function()
		state._vrEnabled = VRService.VREnabled
		self:resolve()
	end)

	return self
end

function class:incRef()
	self._refCount += 1
end

function class:destroy()
	if self._refCount > 1 then
		self._refCount -= 1
		return
	end

	if self._layerCollectorSizeConnection then
		self._layerCollectorSizeConnection:Disconnect()
		self._layerCollectorSizeConnection = nil
	end
	if self._inputModeConnection then
		self._inputModeConnection:disconnect()
		self._inputModeConnection = nil
	end
	if self._vrEnabledConnection then
		self._vrEnabledConnection:Disconnect()
		self._vrEnabledConnection = nil
	end
	self._changed = nil
	for k, v in object do
		if v == self then
			object[k] = nil
		end
	end
end

function class:connect(onChanged)
	if self._changed == nil then
		error("Connecting to dead signal!")
	end
	return self._changed:connect(onChanged)
end

function class:currentRule(value: string?)
	value = value or "default"
	return self._configResolvers[value]:currentRule()
end

function class:currentKey(value: string?)
	value = value or "default"
	return self._configResolvers[value]:currentKey()
end

function class:updateAbsoluteSize(layerCollector)
	local absoluteSize = layerCollector.AbsoluteSize

	if layerCollector:IsA("LayerCollector") then
		local success, result = pcall(function()
			return layerCollector.IgnoreGuiInset
		end)
		if success and result then
			local guiInset = GuiService:GetGuiInset()
			absoluteSize += guiInset
		end
	end

	if absoluteSize.X ~= self._absoluteSize.X or absoluteSize.Y ~= self._absoluteSize.Y then
		self._absoluteSize = absoluteSize
		if self._hasSizeRules then
			self:resolve()
		end
	end
end

function class:resolve()
	if not self._configResolvers then
		return
	end

	local x = self._absoluteSize.X or 1
	local y = self._absoluteSize.Y or 1
	local preferred = InputMode.preferred()
	local last = InputMode.last()
	local vrEnabled = self._vrEnabled

	local flag = false
	for _, configResolver in self._configResolvers do
		if configResolver:resolve(x, y, preferred, last, vrEnabled) then
			flag = true
		end
	end

	if flag then
		self._changed:fire()
	end
end

function is_array(default): boolean
	return type(default) == "table" and default[1] ~= nil
end

function class:setConfig(default)
	if is_array(default) then
		default = { default = default }
	end

	local hasSizeRules = false
	local hasInputRules = false
	local configResolvers = {}

	if default then
		for k, config in default do
			configResolvers[k] = class2.new(config)
			hasSizeRules = hasSizeRules or configResolvers[k]:hasSizeRules()
			hasInputRules = hasInputRules or configResolvers[k]:hasInputRules()
		end
	end

	self._hasInputRules = hasInputRules
	self._hasSizeRules = hasSizeRules
	self._configResolvers = configResolvers
	self:resolve()
end

function class:setLocalInstance(instance, value)
	if typeof(instance) ~= "Instance" then
		error("setLocalInstance arg1 expects Instance")
		return
	end

	local instance2
	if typeof(value) == "string" then
		instance2 = FindFirstAncestorWithTag(instance, value) or instance
	elseif typeof(value) == "Instance" then
		instance2 = value
	else
		instance2 = instance:FindFirstAncestorWhichIsA("LayerCollector")
	end

	if instance2 == nil then
		instance2 = instance
	end

	if self._layerCollectorSizeConnection then
		self._layerCollectorSizeConnection:Disconnect()
		self._layerCollectorSizeConnection = nil
	end

	if instance2 then
		self._layerCollectorSizeConnection = instance2:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			self:updateAbsoluteSize(instance2)
		end)
		self:updateAbsoluteSize(instance2)
	end
end

return {
	DefaultKey = "Default",
	bindContainer = function(key, p)
		local entry = object[key]
		local flag = p == nil
		if flag and entry then
			entry:incRef()
			return entry
		end

		local object2 = class.new()
		object2:setLocalInstance(key, key)
		object2:setConfig(p or rules)

		if flag then
			object[key] = object2
		end

		return object2
	end,
}