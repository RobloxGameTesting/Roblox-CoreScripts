local debugPrint = require(script.Parent.debugPrint)
local InputBindingKind = require(script.Parent.InputBindingKind)
local Config = require(script.Parent.Config)

local set = {
	[Enum.UserInputType.Keyboard] = true,
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true,
	[Enum.UserInputType.Gamepad5] = true,
	[Enum.UserInputType.Gamepad6] = true,
	[Enum.UserInputType.Gamepad7] = true,
	[Enum.UserInputType.Gamepad8] = true,
}

local dict = {}

local function initializeEngineGamepadState() -- 1 equivalent call inferred from this helper
	return {
		gamepadConnectedConnection = nil,
		gamepadDisconnectedConnection = nil,
		onStepConnections = 0,
		primaryGamepadState = {},
	}
end

local function getEngineState(key) -- 4 equivalent calls inferred from this helper
	if dict[key] == nil then
		dict[key] = initializeEngineGamepadState() -- inferred equivalent call
	end

	return dict[key]
end

local function updatePrimaryGamepad(data)
	local engineState = getEngineState(data) -- inferred equivalent call
	local userInputType = Enum.UserInputType.Gamepad1
	for _, navigationGamepad in ipairs(data.getNavigationGamepads()) do
		if data.getGamepadConnected(navigationGamepad) then
			userInputType = navigationGamepad
			break
		end
	end

	local gamepadState = data.getGamepadState(userInputType)

	engineState.primaryGamepadState = {}
	for _, state in ipairs(gamepadState) do
		engineState.primaryGamepadState[state.KeyCode] = state
	end
end

local function getInputEvent(action, callback) -- 2 equivalent calls inferred from this helper
	return function(input)
		if callback(input) then
			debugPrint("[EVENT] Process input: ", input.KeyCode, "-", input.UserInputState)
			action(input)
		end
	end
end

local function wrapWithGamepadStateListener(data, connection)
	local engineState = getEngineState(data) -- inferred equivalent call
	if engineState.onStepConnections == 0 then
		updatePrimaryGamepad(data)
		engineState.gamepadConnectedConnection = data.subscribeToGamepadConnected(function()
			updatePrimaryGamepad(data)
		end)
		engineState.gamepadDisconnectedConnection = data.subscribeToGamepadDisconnected(function()
			updatePrimaryGamepad(data)
		end)
	end
	engineState.onStepConnections += 1

	return function()
		connection:Disconnect()

		engineState.onStepConnections -= 1
		if engineState.onStepConnections == 0 then
			engineState.gamepadConnectedConnection:Disconnect()
			engineState.gamepadConnectedConnection = nil
			engineState.gamepadDisconnectedConnection:Disconnect()
			engineState.gamepadDisconnectedConnection = nil
		end
	end
end

local function connectToEvent(data, data2)
	local function matchesBindingKeyCode(input): boolean -- 2 equivalent calls inferred from this helper
		if
			Config.DebugKeyboardBindings
			and table.find(Config.DebugKeyboardBindings[data.keyCode] or {}, input.KeyCode)
		then
			return true
		end

		return input.KeyCode == data.keyCode
	end

	if data.kind == InputBindingKind.Begin then
		local function matchInput(input)
			return set[input.UserInputType]
				and input.UserInputState == Enum.UserInputState.Begin
				and matchesBindingKeyCode(input) -- inferred equivalent call
		end

		local connection = data2.subscribeToInputBegan(getInputEvent(data.action, matchInput)) -- inferred equivalent call

		return function()
			connection:Disconnect()
		end
	elseif data.kind == InputBindingKind.End then
		local function matchInput(input)
			return set[input.UserInputType]
				and input.UserInputState == Enum.UserInputState.End
				and matchesBindingKeyCode(input) -- inferred equivalent call
		end

		local connection = data2.subscribeToInputEnded(getInputEvent(data.action, matchInput)) -- inferred equivalent call

		return function()
			connection:Disconnect()
		end
	elseif data.kind == InputBindingKind.Step then
		local engineState = getEngineState(data2) -- inferred equivalent call
		local connection = data2.subscribeToRenderStepped(function(p)
			data.action(engineState.primaryGamepadState[data.keyCode], p)
		end)

		return wrapWithGamepadStateListener(data2, connection)
	elseif data.kind == InputBindingKind.MoveStep then
		local engineState = getEngineState(data2) -- inferred equivalent call
		local connection = data2.subscribeToRenderStepped(function(p)
			local v = {
				[Enum.KeyCode.Thumbstick1] = engineState.primaryGamepadState[Enum.KeyCode.Thumbstick1],
				[Enum.KeyCode.DPadUp] = engineState.primaryGamepadState[Enum.KeyCode.DPadUp],
				[Enum.KeyCode.DPadDown] = engineState.primaryGamepadState[Enum.KeyCode.DPadDown],
				[Enum.KeyCode.DPadLeft] = engineState.primaryGamepadState[Enum.KeyCode.DPadLeft],
				[Enum.KeyCode.DPadRight] = engineState.primaryGamepadState[Enum.KeyCode.DPadRight],
			}

			data.action(v, p)
		end)

		return wrapWithGamepadStateListener(data2, connection)
	end
	return nil
end

local function makeInputBinding(kind) -- 3 equivalent calls inferred from this helper
	return function(keyCode, action, meta)
		assert(
			typeof(keyCode) == "EnumItem" and keyCode.EnumType == Enum.KeyCode,
			"Invalid argument #1: expected a member of Enum.KeyCode"
		)

		assert(typeof(action) == "function", "Invalid argument #2: expected a function")

		return {
			kind = kind,
			keyCode = keyCode,
			action = action,
			meta = meta,
		}
	end
end

local function onMoveStepInputBinding(action)
	return {
		kind = InputBindingKind.MoveStep,
		action = action,
	}
end

local function getUniqueKey(p): string
	if p.keyCode then
		return tostring(p.kind) .. "-" .. tostring(p.keyCode)
	end
	return tostring(p.kind)
end

return {
	getUniqueKey = getUniqueKey,
	connectToEvent = connectToEvent,
	PublicInterface = {
		onBegin = makeInputBinding(InputBindingKind.Begin), -- inferred equivalent call
		onEnd = makeInputBinding(InputBindingKind.End), -- inferred equivalent call
		onStep = makeInputBinding(InputBindingKind.Step), -- inferred equivalent call
		onMoveStep = onMoveStepInputBinding,
	},
}