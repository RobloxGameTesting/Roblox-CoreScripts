local CorePackages = game:GetService("CorePackages")
local StarterGui = game:GetService("StarterGui")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal

local Chrome = require(CorePackages.Workspace.Packages.Chrome)

local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls

local availabilitySignalState = {
	Unavailable = 0,
	Loading = 1,
	Available = 2,
	Pinned = 3,
}

local AvailabilitySignal = {}
AvailabilitySignal.__index = AvailabilitySignal

function AvailabilitySignal.new(state: number)
	local self = {
		_state = state or availabilitySignalState.Unavailable,
		_forceUnavailable = if FFlagEnableConsoleExpControls then false else nil,
		_changeSignal = Signal.new(),
	}
	return setmetatable(self, AvailabilitySignal)
end

function AvailabilitySignal:connect(onChange)
	return self._changeSignal:connect(onChange)
end

function AvailabilitySignal:set(state: number)
	if self._state ~= state then
		self._state = state
		if not FFlagEnableConsoleExpControls or not self._forceUnavailable then
			self._changeSignal:fire(state)
		end
	end
end

function AvailabilitySignal:get()
	if FFlagEnableConsoleExpControls and self._forceUnavailable then
		return availabilitySignalState.Unavailable
	end
	return self._state
end

function AvailabilitySignal:available()
	self:set(availabilitySignalState.Available)
end

function AvailabilitySignal:loading()
	self:set(availabilitySignalState.Loading)
end

function AvailabilitySignal:unavailable()
	self:set(availabilitySignalState.Unavailable)
end

function AvailabilitySignal:pinned()
	self:set(availabilitySignalState.Pinned)
end

function AvailabilitySignal:forceUnavailable()
	if FFlagEnableConsoleExpControls and not self._forceUnavailable then
		self._forceUnavailable = true

		if self._state ~= availabilitySignalState.Unavailable then
			self._changeSignal:fire(availabilitySignalState.Unavailable)
		end
	end
end

function AvailabilitySignal:unforceUnavailable()
	if FFlagEnableConsoleExpControls and self._forceUnavailable then
		self._forceUnavailable = false

		if self._state ~= availabilitySignalState.Unavailable then
			self._changeSignal:fire(self._state)
		end
	end
end

local NotifySignal = {}
NotifySignal.__index = NotifySignal

function NotifySignal.new(excludeFromTotalCounts: boolean?)
	local self = {
		_value = { type = "empty", value = nil },
		_changeSignal = Signal.new(),
		_excludeFromTotalCounts = excludeFromTotalCounts or false,
	}
	return setmetatable(self, NotifySignal)
end

function NotifySignal:setExcludeFromTotalCounts(excludeFromTotalCounts: boolean)
	self._excludeFromTotalCounts = excludeFromTotalCounts
end

function NotifySignal:excludeFromTotalCounts()
	return self._excludeFromTotalCounts
end

function NotifySignal:connect(onChange)
	return self._changeSignal:connect(onChange)
end

function NotifySignal:get()
	return self._value
end

function NotifySignal:clear()
	if self._value and self._value.type ~= "empty" then
		self._value = { type = "empty", value = nil }
		self._changeSignal:fire(self._value)
	end
end

function NotifySignal:fireCount(value: number)
	local value2 = { type = "count", value = value }
	if self._value ~= value2 then
		self._value = value2
		self._changeSignal:fire(self._value)
	end
end

function NotifySignal:isEmpty()
	return self._value and self._value.type == "empty"
end

local ObservableValue = {}
ObservableValue.__index = ObservableValue

function ObservableValue.new(value)
	local self = {}
	self._value = value
	self._changeSignal = Signal.new()
	return setmetatable(self, ObservableValue)
end

function ObservableValue:get()
	return self._value
end

function ObservableValue:setMomentary(value, duration: number, value2)
	if self._value ~= value then
		self._value = value
		self._changeSignal:fire(value)
	end

	local momentaryClearThread = self._momentaryClearThread
	if momentaryClearThread then
		task.cancel(momentaryClearThread)
	end

	self._momentaryClearThread = task.delay(duration, function()
		self._momentaryClearThread = nil
		self.set(self, value2)
	end)
end

function ObservableValue:set(value)
	local momentaryClearThread = self._momentaryClearThread
	if momentaryClearThread then
		task.cancel(momentaryClearThread)
		self._momentaryClearThread = nil
	end

	if self._value ~= value then
		self._value = value
		self._changeSignal:fire(value)
	end
end

function ObservableValue:signal()
	return self._changeSignal
end

function ObservableValue:connect(onChange, callback)
	local connection = self._changeSignal:connect(onChange)
	if callback == true then
		onChange(self._value)
	end
	return connection
end

local MappedSignal = {}
MappedSignal.__index = MappedSignal
function MappedSignal.new(signal, fetchMapFunction, eventReceiver)
	if not signal then
		error("No signal provided to MappedSignal")
	end
	if not fetchMapFunction then
		error("No fetchMapFunction provided to MappedSignal")
	end
	local self = {}
	self._signal = signal
	self._fetchMapFunction = fetchMapFunction
	self._eventReceiver = eventReceiver
	return setmetatable(self, MappedSignal)
end

function MappedSignal:connect(callback)
	if not self._signal then
		warn("MappedSignal: Missing signal")
		return function() end
	end

	local function onSignal() -- 1 equivalent call inferred from this helper
		if self._eventReceiver then
			self._eventReceiver()
		end
		callback(self._fetchMapFunction())
	end
	local connection = self._signal:connect(onSignal)
	onSignal() -- inferred equivalent call

	return connection
end

function MappedSignal:get()
	return self._fetchMapFunction()
end

function setCoreGuiAvailability(p, p2, callback)
	local function updateAvailable() -- 1 equivalent call inferred from this helper
		local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(p2)
		if callback then
			callback(coreGuiEnabled)
		elseif coreGuiEnabled then
			p.availability:available()
		else
			p.availability:unavailable()
		end
	end

	local coreGuiChangedSignalConnection = StarterGui.CoreGuiChangedSignal:Connect(updateAvailable)
	updateAvailable() -- inferred equivalent call

	return coreGuiChangedSignalConnection
end

return {
	MappedSignal = MappedSignal,
	AvailabilitySignal = AvailabilitySignal,
	AvailabilitySignalState = availabilitySignalState,
	NotifySignal = NotifySignal,
	ObservableValue = ObservableValue,
	setCoreGuiAvailability = setCoreGuiAvailability,
}