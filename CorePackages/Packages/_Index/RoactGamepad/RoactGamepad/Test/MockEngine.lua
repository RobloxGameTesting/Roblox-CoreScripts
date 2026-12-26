local parent = script.Parent.Parent.Parent
local Cryo = require(parent.Cryo)

local createSignal = require(script.Parent.Parent.createSignal)

local MockEngine = {}
MockEngine.__index = MockEngine

local set = {
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true,
	[Enum.UserInputType.Gamepad5] = true,
	[Enum.UserInputType.Gamepad6] = true,
	[Enum.UserInputType.Gamepad7] = true,
	[Enum.UserInputType.Gamepad8] = true,
	[Enum.UserInputType.Keyboard] = true,
}

local list = {
	Enum.KeyCode.Thumbstick2,
	Enum.KeyCode.DPadDown,
	Enum.KeyCode.DPadUp,
	Enum.KeyCode.ButtonL3,
	Enum.KeyCode.ButtonL2,
	Enum.KeyCode.DPadRight,
	Enum.KeyCode.ButtonR1,
	Enum.KeyCode.ButtonSelect,
	Enum.KeyCode.ButtonStart,
	Enum.KeyCode.ButtonY,
	Enum.KeyCode.DPadLeft,
	Enum.KeyCode.ButtonR2,
	Enum.KeyCode.ButtonR3,
	Enum.KeyCode.ButtonX,
	Enum.KeyCode.Thumbstick1,
	Enum.KeyCode.ButtonB,
	Enum.KeyCode.ButtonA,
	Enum.KeyCode.ButtonL1,
}

local byKeyCode = {
	[Enum.KeyCode.DPadUp] = "NextSelectionUp",
	[Enum.KeyCode.Up] = "NextSelectionUp",
	[Enum.KeyCode.DPadDown] = "NextSelectionDown",
	[Enum.KeyCode.Down] = "NextSelectionDown",
	[Enum.KeyCode.DPadLeft] = "NextSelectionLeft",
	[Enum.KeyCode.Left] = "NextSelectionLeft",
	[Enum.KeyCode.DPadRight] = "NextSelectionRight",
	[Enum.KeyCode.Right] = "NextSelectionRight",
}

local function defaultInputObject(keyCode) -- 1 equivalent call inferred from this helper
	return {
		KeyCode = keyCode,
		Delta = Vector3.new(),
		Position = Vector3.new(),
		UserInputType = Enum.UserInputType.Gamepad1,
		UserInputState = Enum.UserInputState.End,
	}
end

local function wrapDisconnector(disconnect) -- 7 equivalent calls inferred from this helper
	return { Disconnect = disconnect }
end

function MockEngine.new()
	local self = setmetatable({
		__mockSelected = nil,

		__connectedGamepads = {},
		__gamepadStates = {},

		__selectionChangedSignal = createSignal(),
		__inputSignal = createSignal(),
		__renderStepped = createSignal(),
		__gamepadConnected = createSignal(),
		__gamepadDisconnected = createSignal(),
		__interface = nil,
	}, MockEngine)

	local interface = {
		getSelection = function()
			return self.__mockSelected
		end,
		setSelection = function(mockSelected)
			self.__mockSelected = mockSelected

			self.__selectionChangedSignal:fire()
		end,
		getGamepadConnected = function(key)
			return self.__connectedGamepads[key] or false
		end,
		getGamepadState = function(key)
			if self.__gamepadStates[key] == nil then
				self:__initializeGamepadState(key)
			end

			return self.__gamepadStates[key]
		end,
		getNavigationGamepads = function(_)
			return Cryo.Dictionary.keys(self.__connectedGamepads)
		end,
		subscribeToSelectionChanged = function(p)
			return wrapDisconnector(self.__selectionChangedSignal:subscribe(p)) -- inferred equivalent call
		end,

		subscribeToInputBegan = function(input)
			return wrapDisconnector(self.__inputSignal:subscribe(input)) -- inferred equivalent call
		end,

		subscribeToInputChanged = function(input)
			return wrapDisconnector(self.__inputSignal:subscribe(input)) -- inferred equivalent call
		end,

		subscribeToInputEnded = function(input)
			return wrapDisconnector(self.__inputSignal:subscribe(input)) -- inferred equivalent call
		end,

		subscribeToRenderStepped = function(p)
			return wrapDisconnector(self.__renderStepped:subscribe(p)) -- inferred equivalent call
		end,

		subscribeToGamepadConnected = function(p)
			return wrapDisconnector(self.__gamepadConnected:subscribe(p)) -- inferred equivalent call
		end,

		subscribeToGamepadDisconnected = function(p)
			return wrapDisconnector(self.__gamepadDisconnected:subscribe(p)) -- inferred equivalent call
		end,
	}

	self.__interface = interface

	return self, interface
end

function MockEngine:__initializeGamepadState(key)
	self.__gamepadStates[key] = Cryo.List.map(list, function(keyCode)
		return defaultInputObject(keyCode) -- inferred equivalent call
	end)
end

function MockEngine:simulateSelectionChanged(mockSelected)
	self.__mockSelected = mockSelected
	self.__selectionChangedSignal:fire()
end

function MockEngine:simulateInput(input)
	input = Cryo.Dictionary.join({
		Delta = Vector3.new(),
		Position = Vector3.new(),
		UserInputType = Enum.UserInputType.Gamepad1,
	}, input)

	assert(
		typeof(input.KeyCode) == "EnumItem" and input.KeyCode.EnumType == Enum.KeyCode,
		"Invalid inputObject.KeyCode: expected a member of Enum.KeyCode"
	)

	assert(set[input.UserInputType], "Invalid inputObject.UserInputType")

	local keyCode = input.KeyCode
	local entry = byKeyCode[keyCode]

	if entry ~= nil and self.__interface.getSelection() ~= nil then
		self.__interface.setSelection(self.__interface.getSelection()[entry])
	end

	if input.UserInputType ~= Enum.UserInputType.Keyboard then
		local userInputType = input.UserInputType

		if not self.__connectedGamepads[userInputType] then
			self:connectGamepad(userInputType)
		end

		local __gamepadState = self.__gamepadStates[userInputType]
		local result = Cryo.List.findWhere(__gamepadState, function(input)
			return input.KeyCode == keyCode
		end)

		if result == nil then
			error(
				("Invalid InputObject: KeyCode %s is not possible on %s"):format(
					tostring(keyCode),
					tostring(userInputType)
				),
				2
			)
		end

		for k, v in pairs(input) do
			__gamepadState[result][k] = v
		end
	end

	self.__inputSignal:fire(input)
end

function MockEngine:renderStep(dt)
	if dt == nil then
		dt = 1 / 30
	end

	self.__renderStepped:fire(dt)
end

function MockEngine:connectGamepad(userInputType)
	assert(
		typeof(userInputType) == "EnumItem" and userInputType.EnumType == Enum.UserInputType,
		"Invalid argument #1: expected a member of Enum.UserInputType"
	)

	self.__connectedGamepads[userInputType] = true
	self:__initializeGamepadState(userInputType)

	self.__gamepadConnected:fire(userInputType)
end

function MockEngine:disconnectGamepad(value)
	assert(
		typeof(value) == "EnumItem" and value.EnumType == Enum.UserInputType,
		"Invalid argument #1: expected a member of Enum.UserInputType"
	)

	self.__connectedGamepads[value] = nil
	self.__gamepadDisconnected:fire(value)
end

return MockEngine