local abs = math.abs
local clamp = math.clamp
local exp = math.exp
local rad = math.rad
local sign = math.sign
local sqrt = math.sqrt
local tan = math.tan

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local userSettings = UserSettings()
local gameSettings = userSettings.GameSettings
local Lighting = game:GetService("Lighting")

local localPlayer = Players.LocalPlayer
if not localPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local playerGui
local freecam

local currentCamera = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local currentCamera2 = Workspace.CurrentCamera
	if currentCamera2 then
		currentCamera = currentCamera2
	end
end)

local freecamDepthOfField
local freecamCustomGui
local functions

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserExitFreecamBreaksWithShiftlock")
end)
local v = success and result

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserShowGuiHideToggles")
end)
local v2 = success2 and result2

local success3, result3 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFixFreecamDeltaTimeCalculation")
end)
local v3 = success3 and result3

local success4, result4 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFixFreecamGuiChangeVisibility2")
end)
local v4 = success4 and result4

local success5, result5 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamControlSpeed")
end)
local v5 = success5 and result5

local success6, result6 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamTiltControl")
end)
local v6 = success6 and result6

local success7, result7 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamSmoothnessControl")
end)
local v7 = success7 and result7

local success8, result8 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamGuiDestabilization")
end)
local v8 = success8 and result8

local success9, result9 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamDepthOfFieldEffect3")
end)
local v9 = success9 and result9

local success10, result10 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamPlayerLock2")
end)
local v10 = success10 and result10

local success11, result11 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamPlayerLockResetHeight")
end)
local v11 = success11 and result11

local success12, result12 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamCustomGui")
end)
local v12 = success12 and result12

local low = Enum.ContextActionPriority.Low.Value
local high = Enum.ContextActionPriority.High.Value
local list = { Enum.KeyCode.LeftShift, Enum.KeyCode.P }
local items = {
	[Enum.KeyCode.Z] = true,
	[Enum.KeyCode.C] = true,
}
local items2 = {
	[Enum.KeyCode.ButtonL1] = true,
	[Enum.KeyCode.ButtonR1] = true,
}
local items3 = { [Enum.KeyCode.BackSlash] = true }
local items4 = { [Enum.KeyCode.Slash] = true }
local items5 = {
	[Enum.KeyCode.R] = true,
	[Enum.KeyCode.T] = true,
}
local items6 = { [Enum.KeyCode.G] = true }

local items7 = { [Enum.KeyCode.X] = true }

local items8 = { [Enum.KeyCode.L] = true }

local v13 = Vector2.new(0.75, 1) * 8

local freq = 1.5
local freq2 = 1
local freq3 = 4
local freq4 = 1

local nowsByKeyCode = {}
local lastTime = 0

local depthOfFieldEffects = {}

local childAddedConnection
local childAddedConnection2
local childAddedConnection3
local playerAddedConnection
local playerRemovingConnection

local flag = false
local z = 20
local y = 0
local players = {}
local v14 = 1
local playerLockRootPart

local enabled = false
local enabled2 = false

local class = {}
class.__index = class

function class.new(freq, p)
	local self = setmetatable({}, class)
	self.f = freq
	self.p = p
	self.v = p * 0
	return self
end

function class:Update(p, p2)
	local v = self.f * 2 * math.pi
	local p3 = self.p
	local v15 = self.v

	local difference = p2 - p3
	local v16 = exp(-v * p)

	local sum = p2 + (v15 * p - difference * (v * p + 1)) * v16
	local product = (v * p * (difference * v - v15) + v15) * v16

	self.p = sum
	self.v = product

	return sum
end

function class:SetFreq(freq)
	self.f = freq
end

function class:Reset(p)
	self.p = p
	self.v = p * 0
end

local p = Vector3.new()

local vector = if v6 then Vector3.new() else Vector2.new()

local fieldOfView = 0

local object = class.new(freq, Vector3.new())
local object2 = class.new(freq2, Vector2.new())
local object3 = class.new(freq3, 0)
local object4 = class.new(freq4, 0)

local functions2 = {}

local function fCurve(x): number -- 1 equivalent call inferred from this helper
	return (exp(2 * x) - 1) / 6.38905609893065
end

local function fDeadzone(x) -- 1 equivalent call inferred from this helper
	return fCurve((x - 0.15) / 0.85) -- inferred equivalent call
end

local function thumbstickCurve(value: number): number
	return sign(value) * clamp(fDeadzone(abs(value)), 0, 1) -- inferred equivalent call
end

local state = {
	ButtonX = 0,
	ButtonY = 0,
	DPadDown = 0,
	DPadUp = 0,
	DPadLeft = 0,
	DPadRight = 0,
	ButtonL2 = 0,
	ButtonR2 = 0,
	ButtonL1 = 0,
	ButtonR1 = 0,
	Thumbstick1 = Vector2.new(),
	Thumbstick2 = Vector2.new(),
}

local state2 = {
	W = 0,
	A = 0,
	S = 0,
	D = 0,
	E = 0,
	Q = 0,
	U = 0,
	H = 0,
	J = 0,
	K = 0,
	I = 0,
	Y = 0,
	Up = 0,
	Down = 0,
	Left = 0,
	Right = 0,
	LeftShift = 0,
	RightShift = 0,
	Z = 0,
	C = 0,
	Comma = 0,
	Period = 0,
	LeftBracket = 0,
	RightBracket = 0,
	Semicolon = 0,
	Quote = 0,
	V = 0,
	B = 0,
	N = 0,
	M = 0,
	BackSlash = 0,
	Minus = 0,
	Equals = 0,
	Slash = 0,
	R = 0,
	T = 0,
	G = 0,
	X = 0,
	L = 0,
}

local state3 = {
	Delta = Vector2.new(),
	MouseWheel = 0,
}

local v15 = Vector2.new(1, 1) * 0.04908738521234052
local v16 = v15 / 60
local v17 = Vector2.new(1, 1) * math.rad(22.5)

local config = {
	FarIntensity = {
		ADJ = 0.1,
		MIN = 0,
		MAX = 1,
	},
	NearIntensity = {
		ADJ = 0.1,
		MIN = 0,
		MAX = 1,
	},
	FocusDistance = {
		ADJ = 20,
		MIN = 0,
		MAX = 200,
	},
	FocusRadius = {
		ADJ = 5,
		MIN = 0,
		MAX = 50,
	},
}

local navSpeed = 1
local rollSpeed = 1
local fovSpeed = 1

function functions2.Vel(x)
	if v5 then
		navSpeed = clamp(navSpeed + x * (state2.Up - state2.Down + state.DPadUp - state.DPadDown) * 0.75, 0.01, 4)
	else
		navSpeed = clamp(navSpeed + x * (state2.Up - state2.Down) * 0.75, 0.01, 4)
	end
	local product = Vector3.new(
		thumbstickCurve(state.Thumbstick1.X),
		thumbstickCurve(state.ButtonR2) - thumbstickCurve(state.ButtonL2),
		thumbstickCurve(-state.Thumbstick1.Y)
	) * Vector3.one

	local product2 = Vector3.new(
		state2.D - state2.A + state2.K - state2.H,
		state2.E - state2.Q + state2.I - state2.Y,
		state2.S - state2.W + state2.J - state2.U
	) * Vector3.one

	local isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)

	return (product + product2) * (navSpeed * (isKeyDown and 0.25 or 1))
end

function functions2.Pan(x)
	local product = Vector2.new(
		thumbstickCurve(state.Thumbstick2.Y),
		thumbstickCurve(-state.Thumbstick2.X)
	) * v17
	local product2 = state3.Delta * v15
	if v3 and x > 0 then
		product2 = state3.Delta / x * v16
	end

	state3.Delta = Vector2.new()
	return product + product2
end

function functions2.Fov(x)
	if v5 then
		fovSpeed = clamp(fovSpeed + x * (state2.Right - state2.Left + state.DPadRight - state.DPadLeft) * 0.75, 0.01, 4)
	end
	local v = (state.ButtonX - state.ButtonY) * 0.25
	local v18 = state3.MouseWheel * 1
	if v3 and x > 0 then
		v18 = state3.MouseWheel / x * (1 / 60)
	end

	state3.MouseWheel = 0
	if v5 then
		return (v + v18) * fovSpeed
	end
	return v + v18
end

function functions2.Roll(x)
	rollSpeed = clamp(rollSpeed + x * (state2.Period - state2.Comma) * 0.75, 0.01, 4)

	local v = (state.ButtonR1 - state.ButtonL1) * 1
	local v18 = (state2.C - state2.Z) * 1

	return (v + v18) * rollSpeed
end

function functions2.SpringControl(x)
	if v9 then
		local isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
		local isKeyDown2 = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
			or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)

		if isKeyDown or isKeyDown2 then
			return
		end
	end

	freq = clamp(freq + x * (state2.RightBracket - state2.LeftBracket) * 0.75, 0.01, 10)
	object:SetFreq(freq)

	freq2 = clamp(freq2 + x * (state2.Quote - state2.Semicolon) * 0.75, 0.01, 10)
	object2:SetFreq(freq2)

	freq3 = clamp(freq3 + x * (state2.B - state2.V) * 0.75, 0.01, 10)
	object3:SetFreq(freq3)

	freq4 = clamp(freq4 + x * (state2.M - state2.N) * 0.75, 0.01, 10)
	object4:SetFreq(freq4)
end

function functions2.DoF(x)
	local isKeyDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	local isKeyDown2 = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
		or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)

	if isKeyDown then
		freecamDepthOfField.FarIntensity = clamp(
			freecamDepthOfField.FarIntensity + x * (state2.RightBracket - state2.LeftBracket) * config.FarIntensity.ADJ,
			config.FarIntensity.MIN,
			config.FarIntensity.MAX
		)

		freecamDepthOfField.InFocusRadius = clamp(
			freecamDepthOfField.InFocusRadius + x * (state2.Equals - state2.Minus) * config.FocusRadius.ADJ,
			config.FocusRadius.MIN,
			config.FocusRadius.MAX
		)
	elseif isKeyDown2 then
		freecamDepthOfField.NearIntensity = clamp(
			freecamDepthOfField.NearIntensity
				+ x * (state2.RightBracket - state2.LeftBracket) * config.NearIntensity.ADJ,
			config.NearIntensity.MIN,
			config.NearIntensity.MAX
		)
	else
		freecamDepthOfField.FocusDistance = clamp(
			freecamDepthOfField.FocusDistance + x * (state2.Equals - state2.Minus) * config.FocusDistance.ADJ,
			config.FocusDistance.MIN,
			config.FocusDistance.MAX
		)
	end
end

local function resetKeys(items, state) -- 8 equivalent calls inferred from this helper
	for k, _ in pairs(items) do
		if state[k.Name] then
			state[k.Name] = 0
		end
	end
end

local function handleDoubleTapReset(keyCode)
	local now = os.clock()

	local now2 = nowsByKeyCode[keyCode]
	local elapsed = now2 and now - now2 or -1

	if now2 and elapsed <= 0.25 and now - lastTime >= 0.1 then
		vector = Vector3.new(vector.x, vector.y, 0)
		object4:Reset(0)
		if v9 then
			resetKeys(items2, state) -- inferred equivalent call
			resetKeys(items, state2) -- inferred equivalent call
		else
			state.ButtonL1 = 0
			state.ButtonR1 = 0
			state2.C = 0
			state2.Z = 0
		end
		lastTime = now
	end

	nowsByKeyCode[keyCode] = now
end

local function findPlayerLockRootPart(p)
	if not players or #players < 1 then
		return nil
	end

	for _ = 1, #players do
		v14 = (v14 - 1 + p) % #players + 1

		local player = players[v14]
		local character = player and player.Character

		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.RootPart then
				return humanoid.RootPart
			end
		end

		if p == 0 then
			p = 1
		end
	end

	flag = false
	return nil
end

local function Keypress(_, userInputState, input)
	state2[input.KeyCode.Name] = if userInputState == Enum.UserInputState.Begin then 1 else 0

	if v6 and items[input.KeyCode] and input.UserInputState == Enum.UserInputState.Begin then
		handleDoubleTapReset(input.KeyCode)
	end

	if v9 and items3[input.KeyCode] and input.UserInputState == Enum.UserInputState.Begin then
		if freecamDepthOfField.Enabled then
			for _, depthOfFieldEffect in ipairs(depthOfFieldEffects) do
				if depthOfFieldEffect.Parent then
					depthOfFieldEffect.Enabled = true
				end
			end
			if childAddedConnection2 then
				childAddedConnection2:Disconnect()
				childAddedConnection2 = nil
			end
			if childAddedConnection3 then
				childAddedConnection3:Disconnect()
				childAddedConnection3 = nil
			end
			depthOfFieldEffects = {}
		else
			depthOfFieldEffects = {}

			for _, depthOfFieldEffect in ipairs(currentCamera:GetChildren()) do
				if depthOfFieldEffect:IsA("DepthOfFieldEffect") and depthOfFieldEffect.Enabled then
					depthOfFieldEffects[#depthOfFieldEffects + 1] = depthOfFieldEffect
					depthOfFieldEffect.Enabled = false
				end
			end
			for _, depthOfFieldEffect in ipairs(Lighting:GetChildren()) do
				if depthOfFieldEffect:IsA("DepthOfFieldEffect") and depthOfFieldEffect.Enabled then
					depthOfFieldEffects[#depthOfFieldEffects + 1] = depthOfFieldEffect
					depthOfFieldEffect.Enabled = false
				end
			end
			childAddedConnection2 = currentCamera.ChildAdded:Connect(function(depthOfFieldEffect)
				if depthOfFieldEffect:IsA("DepthOfFieldEffect") and depthOfFieldEffect.Enabled then
					depthOfFieldEffects[#depthOfFieldEffects + 1] = depthOfFieldEffect
					depthOfFieldEffect.Enabled = false
				end
			end)
			childAddedConnection3 = Lighting.ChildAdded:Connect(function(depthOfFieldEffect)
				if depthOfFieldEffect:IsA("DepthOfFieldEffect") and depthOfFieldEffect.Enabled then
					depthOfFieldEffects[#depthOfFieldEffects + 1] = depthOfFieldEffect
					depthOfFieldEffect.Enabled = false
				end
			end)
		end

		freecamDepthOfField.Enabled = not freecamDepthOfField.Enabled
		resetKeys(items3, state2) -- inferred equivalent call
	end

	if v10 then
		if items4[input.KeyCode] and input.UserInputState == Enum.UserInputState.Begin then
			flag = not flag
			if flag then
				z = 20
				if v11 then
					y = 0
				end
				playerLockRootPart = findPlayerLockRootPart(0)
			end
			resetKeys(items4, state2) -- inferred equivalent call
		end
		if items5[input.KeyCode] and input.UserInputState == Enum.UserInputState.Begin then
			if flag and #players > 0 then
				local difference = state2.T - state2.R
				playerLockRootPart = findPlayerLockRootPart(difference)
			end
			resetKeys(items5, state2) -- inferred equivalent call
		end
	end

	if v12 then
		if items6[input.keyCode] and input.UserInputState == Enum.UserInputState.Begin then
			if freecam and freecam.Parent then
				freecam.Enabled = not freecam.Enabled
			end
			resetKeys(items6, state2) -- inferred equivalent call
		end

		if items7[input.keyCode] and input.UserInputState == Enum.UserInputState.Begin then
			enabled = not enabled
			if functions then
				local screenGuis = functions.getScreenGuis()
				for _, v in pairs(screenGuis) do
					if v.Parent and v ~= freecam then
						v.Enabled = enabled
					end
				end
			end
			resetKeys(items7, state2) -- inferred equivalent call
		end

		if items8[input.keyCode] and input.UserInputState == Enum.UserInputState.Begin then
			enabled2 = not enabled2
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, enabled2)
			resetKeys(items8, state2) -- inferred equivalent call
		end
	end

	return Enum.ContextActionResult.Sink
end

local function GpButton(_, userInputState, input)
	state[input.KeyCode.Name] = if userInputState == Enum.UserInputState.Begin then 1 else 0

	if v6 and items2[input.KeyCode] and input.UserInputState == Enum.UserInputState.Begin then
		handleDoubleTapReset(input.KeyCode)
	end

	return Enum.ContextActionResult.Sink
end

local function MousePan(_, _, p)
	local delta = p.Delta
	state3.Delta = Vector2.new(-delta.y, -delta.x)
	return Enum.ContextActionResult.Sink
end

local function Thumb(_, _, input)
	state[input.KeyCode.Name] = input.Position
	return Enum.ContextActionResult.Sink
end

local function Trigger(_, _, input)
	state[input.KeyCode.Name] = input.Position.z
	return Enum.ContextActionResult.Sink
end

local function MouseWheel(_, _, input)
	state3[input.UserInputType.Name] = -input.Position.z
	return Enum.ContextActionResult.Sink
end

local function Zero(items) -- 3 equivalent calls inferred from this helper
	for k, item in pairs(items) do
		items[k] = item * 0
	end
end

function functions2.StartCapture()
	if v5 then
		ContextActionService:BindActionAtPriority(
			"FreecamKeyboard",
			Keypress,
			false,
			high,
			Enum.KeyCode.W,
			Enum.KeyCode.U,
			Enum.KeyCode.A,
			Enum.KeyCode.H,
			Enum.KeyCode.S,
			Enum.KeyCode.J,
			Enum.KeyCode.D,
			Enum.KeyCode.K,
			Enum.KeyCode.E,
			Enum.KeyCode.I,
			Enum.KeyCode.Q,
			Enum.KeyCode.Y
		)

		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardControlSpeed",
			Keypress,
			false,
			high,
			Enum.KeyCode.Up,
			Enum.KeyCode.Down,
			Enum.KeyCode.Left,
			Enum.KeyCode.Right
		)

		ContextActionService:BindActionAtPriority(
			"FreecamGamepadControlSpeed",
			GpButton,
			false,
			high,
			Enum.KeyCode.DPadUp,
			Enum.KeyCode.DPadDown,
			Enum.KeyCode.DPadLeft,
			Enum.KeyCode.DPadRight
		)
	else
		ContextActionService:BindActionAtPriority(
			"FreecamKeyboard",
			Keypress,
			false,
			high,
			Enum.KeyCode.W,
			Enum.KeyCode.U,
			Enum.KeyCode.A,
			Enum.KeyCode.H,
			Enum.KeyCode.S,
			Enum.KeyCode.J,
			Enum.KeyCode.D,
			Enum.KeyCode.K,
			Enum.KeyCode.E,
			Enum.KeyCode.I,
			Enum.KeyCode.Q,
			Enum.KeyCode.Y,
			Enum.KeyCode.Up,
			Enum.KeyCode.Down
		)
	end

	if v6 then
		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardTiltControl",
			Keypress,
			false,
			high,
			Enum.KeyCode.Z,
			Enum.KeyCode.C
		)

		ContextActionService:BindActionAtPriority(
			"FreecamGamepadTiltControl",
			GpButton,
			false,
			high,
			Enum.KeyCode.ButtonL1,
			Enum.KeyCode.ButtonR1
		)

		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardTiltControlSpeed",
			Keypress,
			false,
			high,
			Enum.KeyCode.Comma,
			Enum.KeyCode.Period
		)

		if v7 then
			ContextActionService:BindActionAtPriority(
				"FreecamKeyboardSmoothnessControl",
				Keypress,
				false,
				high,
				Enum.KeyCode.LeftBracket,
				Enum.KeyCode.RightBracket,
				Enum.KeyCode.Semicolon,
				Enum.KeyCode.Quote,
				Enum.KeyCode.V,
				Enum.KeyCode.B,
				Enum.KeyCode.N,
				Enum.KeyCode.M
			)
		end
	end

	if v9 then
		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardDoFToggle",
			Keypress,
			false,
			high,
			Enum.KeyCode.BackSlash
		)
		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardDoFControls",
			Keypress,
			false,
			high,
			Enum.KeyCode.Minus,
			Enum.KeyCode.Equals
		)
	end

	if v10 then
		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardPlayerLockToggle",
			Keypress,
			false,
			high,
			Enum.KeyCode.Slash
		)

		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardPlayerLockSwitch",
			Keypress,
			false,
			high,
			Enum.KeyCode.R,
			Enum.KeyCode.T
		)
	end

	if v12 then
		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardCustomGuiToggle",
			Keypress,
			false,
			high,
			Enum.KeyCode.G
		)

		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardPlayerGuiToggle",
			Keypress,
			false,
			high,
			Enum.KeyCode.X
		)

		ContextActionService:BindActionAtPriority(
			"FreecamKeyboardLeaderboardToggle",
			Keypress,
			false,
			high,
			Enum.KeyCode.L
		)
	end

	ContextActionService:BindActionAtPriority(
		"FreecamMousePan",
		MousePan,
		false,
		high,
		Enum.UserInputType.MouseMovement
	)
	ContextActionService:BindActionAtPriority(
		"FreecamMouseWheel",
		MouseWheel,
		false,
		high,
		Enum.UserInputType.MouseWheel
	)
	ContextActionService:BindActionAtPriority(
		"FreecamGamepadButton", GpButton, false, high, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY
	)
	ContextActionService:BindActionAtPriority(
		"FreecamGamepadTrigger", Trigger, false, high, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonL2
	)
	ContextActionService:BindActionAtPriority(
		"FreecamGamepadThumbstick", Thumb, false, high, Enum.KeyCode.Thumbstick1, Enum.KeyCode.Thumbstick2
	)
end

function functions2.StopCapture()
	if not v12 then
		navSpeed = 1
		if v5 then
			fovSpeed = 1
		end
		if v6 then
			rollSpeed = 1
		end
	end
	Zero(state) -- inferred equivalent call
	Zero(state2) -- inferred equivalent call
	Zero(state3) -- inferred equivalent call
	ContextActionService:UnbindAction("FreecamKeyboard")
	if v5 then
		ContextActionService:UnbindAction("FreecamKeyboardControlSpeed")
		ContextActionService:UnbindAction("FreecamGamepadControlSpeed")
	end
	if v6 then
		ContextActionService:UnbindAction("FreecamKeyboardTiltControl")
		ContextActionService:UnbindAction("FreecamGamepadTiltControl")
		ContextActionService:UnbindAction("FreecamKeyboardTiltControlSpeed")
		if v7 then
			ContextActionService:UnbindAction("FreecamKeyboardSmoothnessControl")
		end
	end
	if v9 then
		ContextActionService:UnbindAction("FreecamKeyboardDoFToggle")
		ContextActionService:UnbindAction("FreecamKeyboardDoFControls")
	end
	if v10 then
		ContextActionService:UnbindAction("FreecamKeyboardPlayerLockToggle")
		ContextActionService:UnbindAction("FreecamKeyboardPlayerLockSwitch")
	end
	if v12 then
		ContextActionService:UnbindAction("FreecamKeyboardCustomGuiToggle")
		ContextActionService:UnbindAction("FreecamKeyboardPlayerGuiToggle")
		ContextActionService:UnbindAction("FreecamKeyboardLeaderboardToggle")
	end
	ContextActionService:UnbindAction("FreecamMousePan")
	ContextActionService:UnbindAction("FreecamMouseWheel")
	ContextActionService:UnbindAction("FreecamGamepadButton")
	ContextActionService:UnbindAction("FreecamGamepadTrigger")
	ContextActionService:UnbindAction("FreecamGamepadThumbstick")
end

function functions2.getNavSpeed()
	return navSpeed
end

function functions2.getFovSpeed()
	return fovSpeed
end

function functions2.getRollSpeed()
	return rollSpeed
end

local function StepFreecam(p2)
	if v7 then
		functions2.SpringControl(p2)
	end

	if v9 and freecamDepthOfField and freecamDepthOfField.Parent then
		functions2.DoF(p2)
	end

	local vector_2 = object:Update(p2, functions2.Vel(p2))
	local result = object2:Update(p2, functions2.Pan(p2))
	local result13 = object3:Update(p2, functions2.Fov(p2))
	local result14
	if v6 then
		result14 = object4:Update(p2, functions2.Roll(p2))
	end

	local v = sqrt(0.7002075382097097 / tan(rad(fieldOfView / 2)))

	fieldOfView = clamp(fieldOfView + result13 * 300 * (p2 / v), 1, 120)
	local cframe

	if v6 then
		local vector_3 = result * v13 * (p2 / v)
		vector += Vector3.new(vector_3.X, vector_3.Y, result14 * math.rad(-90) * (p2 / v))
		if v7 then
			vector = Vector3.new(vector.x % (2 * math.pi), vector.y % (2 * math.pi), vector.z % (2 * math.pi))
		else
			vector = Vector3.new(clamp(vector.x, math.rad(-90), math.rad(90)), vector.y % (2 * math.pi), vector.z)
		end

		cframe = CFrame.new(p)
			* CFrame.fromOrientation(vector.x, vector.y, vector.z)
			* CFrame.new(vector_2 * Vector3.new(64, 64, 64) * p2)
	else
		vector += result * v13 * (p2 / v)
		vector = Vector2.new(clamp(vector.x, math.rad(-90), math.rad(90)), vector.y % (2 * math.pi))

		cframe = CFrame.new(p)
			* CFrame.fromOrientation(vector.x, vector.y, 0)
			* CFrame.new(vector_2 * Vector3.new(64, 64, 64) * p2)
	end

	if v10 and flag and playerLockRootPart then
		local product = vector_2.Z * 64 * p2
		local product2 = vector_2.Y * 64 * p2
		z = clamp(z + product, 5, 50)
		y = clamp(y + product2, -10, 10)
		local cframe2 = CFrame.new(playerLockRootPart.Position + Vector3.new(0, y, 0))

		local cframe3
		if v6 then
			cframe3 = CFrame.fromOrientation(vector.x, vector.y, vector.z)
		else
			cframe3 = CFrame.fromOrientation(vector.x, vector.y, 0)
		end

		cframe = cframe2 * cframe3 * CFrame.new(0, 0, z)
	end

	if v12 and freecamCustomGui and freecamCustomGui.Parent and freecam and freecam.Parent and freecam.Enabled then
		local text = ""

		if p2 > 0 then
			local vector_3 = (cframe.p - p) / p2
			text ..= string.format("Velocity: (%.1f, %.1f, %.1f)\n", vector_3.X, vector_3.Y, vector_3.Z)
		end

		text ..= string.format("FOV: %.1f\n", fieldOfView)

		if v6 then
			text ..= string.format("Tilt: %.1f°\n", math.deg(vector.z))
		end

		if v7 then
			text ..= string.format("Stiffness (Vel): %.1f\n", freq)
			text ..= string.format("Stiffness (Pan): %.1f\n", freq2)
			text ..= string.format("Stiffness (FOV): %.1f\n", freq3)
			text ..= string.format("Stiffness (Roll): %.1f\n", freq4)
		end

		if v5 then
			text ..= string.format("Movement Speed: %.1f\n", functions2.getNavSpeed())
			text ..= string.format("Zoom Speed: %.1f\n", functions2.getFovSpeed())
			text ..= string.format("Tilt Speed: %.1f\n", functions2.getRollSpeed())
		end

		if v9 then
			if freecamDepthOfField and freecamDepthOfField.Parent and freecamDepthOfField.Enabled then
				text ..= string.format("Custom Depth Of Field: On\n")
				text ..= string.format(
					"Custom Depth Of Field Near Intensity: %.1f\n",
					freecamDepthOfField.NearIntensity
				)
				text ..= string.format("Custom Depth Of Field Far Intensity: %.1f\n", freecamDepthOfField.FarIntensity)
				text ..= string.format(
					"Custom Depth Of Field Focus Distance: %.1f\n",
					freecamDepthOfField.FocusDistance
				)
				text ..= string.format("Custom Depth Of Field Focus Radius: %.1f\n", freecamDepthOfField.InFocusRadius)
			else
				text ..= string.format("Custom Depth Of Field: Off\n")
			end
		end

		if v10 then
			if flag and #players > 0 then
				text ..= string.format("Player Lock: %s\n", players[v14].Name)
			else
				text ..= string.format("Player Lock: Off\n")
			end
		end

		freecamCustomGui.Text = text
	end

	p = cframe.p

	currentCamera.CFrame = cframe
	currentCamera.Focus = cframe
	currentCamera.FieldOfView = fieldOfView
end

local function CheckMouseLockAvailability() -- 1 equivalent call inferred from this helper
	local devEnableMouseLock = Players.LocalPlayer.DevEnableMouseLock
	local isScriptable = Players.LocalPlayer.DevComputerMovementMode == Enum.DevComputerMovementMode.Scriptable
	local isMouseLockSwitch = gameSettings.ControlMode == Enum.ControlMode.MouseLockSwitch
	local isClickToMove = gameSettings.ComputerMovementMode == Enum.ComputerMovementMode.ClickToMove
	return devEnableMouseLock and isMouseLockSwitch and not isClickToMove and not isScriptable
end

functions = {}

local mouseBehavior
local MouseIconEnabled
local cameraType
local focus
local cframe
local currentCameraFieldOfView
local screenGuis = {}
local set = {
	Backpack = true,
	Chat = true,
	Health = true,
	PlayerList = true,
}
local cores = {
	BadgesNotificationsActive = true,
	PointsNotificationsActive = true,
}

function functions.Push()
	for k in pairs(set) do
		set[k] = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType[k])
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[k], false)
	end
	for coreName in pairs(cores) do
		cores[coreName] = StarterGui:GetCore(coreName)
		StarterGui:SetCore(coreName, false)
	end
	local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		for _, screenGui in pairs(playerGui:GetChildren()) do
			if screenGui:IsA("ScreenGui") and screenGui.Enabled then
				screenGuis[#screenGuis + 1] = screenGui
				screenGui.Enabled = false
			end
		end
		if v4 then
			childAddedConnection = playerGui.ChildAdded:Connect(function(screenGui)
				if screenGui:IsA("ScreenGui") and screenGui.Enabled then
					screenGuis[#screenGuis + 1] = screenGui
					if v12 then
						screenGui.Enabled = enabled
					else
						screenGui.Enabled = false
					end
				end
			end)
		end
	end

	currentCameraFieldOfView = currentCamera.FieldOfView
	currentCamera.FieldOfView = 70

	cameraType = currentCamera.CameraType
	currentCamera.CameraType = Enum.CameraType.Custom

	cframe = currentCamera.CFrame
	focus = currentCamera.Focus

	MouseIconEnabled = UserInputService.MouseIconEnabled
	UserInputService.MouseIconEnabled = false

	if v and CheckMouseLockAvailability() then -- inferred equivalent call
		mouseBehavior = Enum.MouseBehavior.Default
	else
		mouseBehavior = UserInputService.MouseBehavior
	end
	UserInputService.MouseBehavior = Enum.MouseBehavior.Default
end

function functions.Pop()
	for k, enabled in pairs(set) do
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType[k], enabled)
	end
	for coreName, core in pairs(cores) do
		StarterGui:SetCore(coreName, core)
	end
	for _, v in pairs(screenGuis) do
		if v12 then
			if v.Parent and v ~= freecam then
				v.Enabled = true
			end
		elseif v.Parent then
			v.Enabled = true
		end
	end

	if v4 then
		if childAddedConnection then
			childAddedConnection:Disconnect()
			childAddedConnection = nil
		end

		screenGuis = {}
	end

	currentCamera.FieldOfView = currentCameraFieldOfView
	currentCameraFieldOfView = nil

	currentCamera.CameraType = cameraType
	cameraType = nil

	currentCamera.CFrame = cframe
	cframe = nil

	currentCamera.Focus = focus
	focus = nil

	UserInputService.MouseIconEnabled = MouseIconEnabled
	MouseIconEnabled = nil

	UserInputService.MouseBehavior = mouseBehavior
	mouseBehavior = nil
end

function functions.getScreenGuis()
	return screenGuis
end

local function removePlayerFromList(player)
	for index, player2 in ipairs(players) do
		if player2 == player then
			table.remove(players, index)

			if v14 == index and flag then
				flag = false
				v14 = 1
			end

			if index < v14 then
				v14 -= 1
			end

			if not (v14 > #players or v14 < 1) then
				break
			end
			v14 = 1

			return
		end
	end
end

local function initializePlayerList()
	players = Players:GetPlayers()

	for i, player in ipairs(players) do
		if player == localPlayer then
			v14 = i
			break
		end
	end

	playerAddedConnection = Players.PlayerAdded:Connect(function(player)
		table.insert(players, player)
	end)

	playerRemovingConnection = Players.PlayerRemoving:Connect(removePlayerFromList)
end

local function StartFreecam()
	if v10 then
		initializePlayerList()
	end

	if not v8 and v2 then
		script:SetAttribute("FreecamEnabled", true)
	end

	local cframe = currentCamera.CFrame
	if v6 then
		vector = Vector3.new(cframe:toEulerAnglesYXZ())
	else
		vector = Vector2.new(cframe:toEulerAnglesYXZ())
	end
	p = cframe.p
	fieldOfView = currentCamera.FieldOfView

	object:Reset(Vector3.new())
	object2:Reset(Vector2.new())
	object3:Reset(0)
	if v6 then
		object4:Reset(0)
	end

	if not v12 and v7 then
		freq = 1.5
		freq2 = 1
		freq3 = 4
		freq4 = 1
	end

	if v12 then
		playerGui = localPlayer:WaitForChild("PlayerGui")
		freecam = playerGui:WaitForChild("Freecam")
		if not freecamCustomGui or not freecamCustomGui.Parent then
			freecamCustomGui = Instance.new("TextLabel")
			freecamCustomGui.Name = "FreecamCustomGui"
			freecamCustomGui.TextColor3 = Color3.new(1, 1, 1)
			freecamCustomGui.Font = Enum.Font.SourceSansBold
			freecamCustomGui.TextSize = 20
			freecamCustomGui.TextStrokeTransparency = 0
			freecamCustomGui.BackgroundTransparency = 1
			freecamCustomGui.TextWrapped = true
			freecamCustomGui.TextXAlignment = Enum.TextXAlignment.Right
			freecamCustomGui.AutomaticSize = Enum.AutomaticSize.Y
			freecamCustomGui.AnchorPoint = Vector2.new(1, 1)
			freecamCustomGui.Position = UDim2.new(1, -10, 1, -10)
			freecamCustomGui.Size = UDim2.new(0, 400, 0, 0)
			freecamCustomGui.Parent = freecam
		end
	end

	functions.Push()

	if v9 and (not freecamDepthOfField or not freecamDepthOfField.Parent) then
		freecamDepthOfField = Instance.new("DepthOfFieldEffect")
		freecamDepthOfField.Enabled = false
		freecamDepthOfField.Name = "FreecamDepthOfField"
		freecamDepthOfField.Parent = currentCamera
	end

	RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam)
	functions2.StartCapture()
end

local function StopFreecam()
	if not v8 and v2 then
		script:SetAttribute("FreecamEnabled", false)
	end

	if v10 then
		if playerAddedConnection then
			playerAddedConnection:Disconnect()
			playerAddedConnection = nil
		end
		if playerRemovingConnection then
			playerRemovingConnection:Disconnect()
			playerRemovingConnection = nil
		end
		flag = false
		v14 = 1
		players = {}
	end

	if v9 and freecamDepthOfField and freecamDepthOfField.Parent then
		if freecamDepthOfField.Enabled then
			for _, depthOfFieldEffect in ipairs(depthOfFieldEffects) do
				if depthOfFieldEffect.Parent then
					depthOfFieldEffect.Enabled = true
				end
			end
			if childAddedConnection2 then
				childAddedConnection2:Disconnect()
				childAddedConnection2 = nil
			end
			if childAddedConnection3 then
				childAddedConnection3:Disconnect()
				childAddedConnection3 = nil
			end
			depthOfFieldEffects = {}
		end
		freecamDepthOfField.Enabled = false
	end

	if v12 then
		if freecam and freecam.Parent then
			freecam.Enabled = false
		end
		enabled = false
		enabled2 = false
	end

	functions2.StopCapture()
	RunService:UnbindFromRenderStep("Freecam")
	functions.Pop()
end

local freecamEnabled = false

local function ToggleFreecam() -- 1 equivalent call inferred from this helper
	if freecamEnabled then
		StopFreecam()
	else
		StartFreecam()
	end
	freecamEnabled = not freecamEnabled
	if v8 then
		script:SetAttribute("FreecamEnabled", freecamEnabled)
	end
end

local function CheckMacro(list)
	for i = 1, #list - 1 do
		if not UserInputService:IsKeyDown(list[i]) then
			return
		end
	end
	ToggleFreecam() -- inferred equivalent call
end

local function HandleActivationInput(_, userInputState, input)
	if userInputState == Enum.UserInputState.Begin and input.KeyCode == list[#list] then
		CheckMacro(list)
	end

	return Enum.ContextActionResult.Pass
end

ContextActionService:BindActionAtPriority("FreecamToggle", HandleActivationInput, false, low, list[#list])

if v8 or v2 then
	script:SetAttribute("FreecamEnabled", freecamEnabled)
	script:GetAttributeChangedSignal("FreecamEnabled"):Connect(function()
		local freecamEnabled2 = script:GetAttribute("FreecamEnabled")

		if typeof(freecamEnabled2) ~= "boolean" then
			script:SetAttribute("FreecamEnabled", freecamEnabled)
			return
		end

		if freecamEnabled2 ~= freecamEnabled then
			if freecamEnabled2 then
				StartFreecam()
				freecamEnabled = true
			else
				StopFreecam()
				freecamEnabled = false
			end
		end
	end)
end

return {}