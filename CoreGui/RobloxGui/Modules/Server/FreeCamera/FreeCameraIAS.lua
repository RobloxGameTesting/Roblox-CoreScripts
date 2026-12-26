local clamp = math.clamp
local exp = math.exp
local rad = math.rad
local sqrt = math.sqrt
local tan = math.tan

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local success, result = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamIASRefactor1")
end)
local v = success and result

local state = {
	AttributeName = "FreecamEnabled",

	Thumbstick = { Curvature = 2 },

	DoubleTap = {
		Threshold = 0.25,
		Debounce = 0.1,
	},

	PlayerLock = {
		DefaultZoom = 20,
		MinZoom = 5,
		MaxZoom = 50,
		DefaultHeight = 0,
		HeightRange = 10,
	},

	Movement = {
		Gain = Vector3.new(64, 64, 64),
		AdjSpeed = 0.75,
		MinSpeed = 0.01,
		MaxSpeed = 4,
		ShiftMul = 0.25,
		Stiffness = 1.5,
		AdjStiffness = 0.75,
		MinStiffness = 0.01,
		MaxStiffness = 10,
	},

	Pan = {
		Gain = Vector2.new(0.75, 1) * 8,
		MouseScale = Vector2.new(0.0008181230868723419, -0.0008181230868723419),
		TrackpadScale = Vector2.new(0.011453723216212788, -0.011453723216212788),
		GamepadScale = Vector2.new(math.rad(22.5), math.rad(22.5)),
		AdjSpeed = 0.75,
		MinSpeed = 0.01,
		MaxSpeed = 4,
		Stiffness = 1,
		AdjStiffness = 0.75,
		MinStiffness = 0.01,
		MaxStiffness = 10,
	},
	Fov = {
		Gain = 300,
		WheelScale = -0.01667,
		PinchScale = -0.008,
		GamepadScale = 0.25,
		AdjSpeed = 0.75,
		MinSpeed = 0.01,
		MaxSpeed = 4,
		Stiffness = 4,
		AdjStiffness = 0.75,
		MinStiffness = 0.01,
		MaxStiffness = 10,
	},

	Roll = {
		Gain = math.rad(-90),
		AdjSpeed = 0.75,
		MinSpeed = 0.01,
		MaxSpeed = 4,
		Stiffness = 1,
		AdjStiffness = 0.75,
		MinStiffness = 0.01,
		MaxStiffness = 10,
	},

	DoF = {
		FarIntensity = { Adj = 0.1, Min = 0, Max = 1 },
		NearIntensity = { Adj = 0.1, Min = 0, Max = 1 },
		FocusDistance = { Adj = 20, Min = 0, Max = 200 },
		FocusRadius = { Adj = 5, Min = 0, Max = 50 },
	},

	Bloom = {
		Intensity = { Adj = 0.05, Min = 0, Max = 1 },
		Size = { Adj = 2, Min = 0, Max = 56 },
		Threshold = { Adj = 0.05, Min = if v then 0.8 else 0, Max = if v then 4 else 1 },
	},

	Blur = {
		Size = { Adj = 2, Min = 0, Max = 56 },
	},

	ColorCorrection = {
		Brightness = { Adj = 0.05, Min = -1, Max = 1 },
		Contrast = { Adj = 0.05, Min = -1, Max = 1 },
		Saturation = { Adj = 0.05, Min = -1, Max = 1 },
	},

	SunRays = {
		Intensity = { Adj = 0.05, Min = 0, Max = 1 },
		Spread = { Adj = 0.05, Min = 0, Max = 1 },
	},

	Keys = {
		Toggle = {
			Keyboard = Enum.KeyCode.P,
			Modifier = Enum.KeyCode.LeftShift,
		},

		Pan = {
			Mouse = Enum.KeyCode.MouseDelta,
			Trackpad = Enum.KeyCode.TrackpadPan,
			Gamepad = Enum.KeyCode.Thumbstick2,
		},

		MovementMove = {
			Keyboard = { Up = Enum.KeyCode.W, Down = Enum.KeyCode.S, Left = Enum.KeyCode.A, Right = Enum.KeyCode.D },
			Gamepad = Enum.KeyCode.Thumbstick1,
		},

		MovementElevate = {
			Keyboard = { Up = Enum.KeyCode.E, Down = Enum.KeyCode.Q },
			Gamepad = { Up = Enum.KeyCode.ButtonR2, Down = Enum.KeyCode.ButtonL2 },
		},

		ModeSelect = {
			Toggle = { Keyboard = Enum.KeyCode.Up, Gamepad = Enum.KeyCode.DPadUp },
			Next = { Keyboard = Enum.KeyCode.Down, Gamepad = Enum.KeyCode.DPadDown },
			Axis = {
				Up = { Keyboard = Enum.KeyCode.Right, Gamepad = Enum.KeyCode.DPadRight },
				Down = { Keyboard = Enum.KeyCode.Left, Gamepad = Enum.KeyCode.DPadLeft },
			},
		},

		Fov = {
			Mouse = Enum.KeyCode.MouseWheel,
			TrackpadPinch = Enum.KeyCode.TrackpadPinch,
			Gamepad = { Up = Enum.KeyCode.ButtonX, Down = Enum.KeyCode.ButtonY },
		},

		Tilt = {
			Keyboard = { Up = Enum.KeyCode.C, Down = Enum.KeyCode.Z },
			Gamepad = { Up = Enum.KeyCode.ButtonR1, Down = Enum.KeyCode.ButtonL1 },
		},

		Shift = {
			KeyboardPrimary = Enum.KeyCode.LeftShift,
			KeyboardSecondary = Enum.KeyCode.RightShift,
		},
	},
}

state.Actions = {
	Toggle = {
		name = "FreecamToggleAction",
		type = Enum.InputActionType.Bool,
		bindings = {
			{ keyCode = state.Keys.Toggle.Keyboard, primaryModifier = state.Keys.Toggle.Modifier },
		},
	},
	Pan = {
		name = "PanAction",
		type = Enum.InputActionType.Direction2D,
		bindings = {
			{ keyCode = state.Keys.Pan.Mouse, vector2Scale = state.Pan.MouseScale },
			{ keyCode = state.Keys.Pan.Trackpad, vector2Scale = state.Pan.TrackpadScale },
			{
				keyCode = state.Keys.Pan.Gamepad,
				responseCurve = state.Thumbstick.Curvature,
				vector2Scale = state.Pan.GamepadScale,
			},
		},
	},
	MovementMove = {
		name = "MovementMoveAction",
		type = Enum.InputActionType.Direction2D,
		bindings = {
			{
				up = state.Keys.MovementMove.Keyboard.Up, down = state.Keys.MovementMove.Keyboard.Down,
				left = state.Keys.MovementMove.Keyboard.Left, right = state.Keys.MovementMove.Keyboard.Right,
			}, { keyCode = state.Keys.MovementMove.Gamepad, responseCurve = state.Thumbstick.Curvature },
		},
	},
	MovementElevate = {
		name = "MovementElevateAction",
		type = Enum.InputActionType.Direction1D,
		bindings = {
			{ up = state.Keys.MovementElevate.Keyboard.Up, down = state.Keys.MovementElevate.Keyboard.Down },
			{ up = state.Keys.MovementElevate.Gamepad.Up, down = state.Keys.MovementElevate.Gamepad.Down },
		},
	},
	Fov = {
		name = "FovAction",
		type = Enum.InputActionType.Direction1D,
		bindings = {
			{ keyCode = state.Keys.Fov.Mouse, scale = state.Fov.WheelScale },
			{ keyCode = state.Keys.Fov.TrackpadPinch, scale = state.Fov.PinchScale },
			{ up = state.Keys.Fov.Gamepad.Up, down = state.Keys.Fov.Gamepad.Down, scale = state.Fov.GamepadScale },
		},
	},
	Tilt = {
		name = "TiltAction",
		type = Enum.InputActionType.Direction1D,
		bindings = {
			{ up = state.Keys.Tilt.Keyboard.Up, down = state.Keys.Tilt.Keyboard.Down },
			{ up = state.Keys.Tilt.Gamepad.Up, down = state.Keys.Tilt.Gamepad.Down },
		},
	},
	Shift = {
		name = "ShiftAction",
		type = Enum.InputActionType.Bool,
		bindings = {
			{ keyCode = state.Keys.Shift.KeyboardPrimary },
			{ keyCode = state.Keys.Shift.KeyboardSecondary },
		},
	},
	ModeToggle = {
		name = "ModeToggleAction",
		type = Enum.InputActionType.Bool,
		bindings = {
			{ keyCode = state.Keys.ModeSelect.Toggle.Keyboard },
			{ keyCode = state.Keys.ModeSelect.Toggle.Gamepad },
		},
	},
	ModeNext = {
		name = "ModeNextAction",
		type = Enum.InputActionType.Bool,
		bindings = {
			{ keyCode = state.Keys.ModeSelect.Next.Keyboard },
			{ keyCode = state.Keys.ModeSelect.Next.Gamepad },
		},
	},
	ModeAxis = {
		name = "ModeAxisAction",
		type = Enum.InputActionType.Direction1D,
		bindings = {
			{ up = state.Keys.ModeSelect.Axis.Up.Keyboard, down = state.Keys.ModeSelect.Axis.Down.Keyboard },
			{ up = state.Keys.ModeSelect.Axis.Up.Gamepad, down = state.Keys.ModeSelect.Axis.Down.Gamepad },
		},
	},
}

local localPlayer = Players.LocalPlayer
if not localPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local freecam

local currentCamera = Workspace.CurrentCamera
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local currentCamera2 = Workspace.CurrentCamera
	if currentCamera2 then
		currentCamera = currentCamera2
	end
end)

local v2
local v3
local v4
local v5
local v6
local v7

local dict = {
	DepthOfField = {
		Enabled = false,
		FarIntensity = 0.75,
		NearIntensity = 0.75,
		FocusDistance = 0.05,
		InFocusRadius = 10,
	},
	Bloom = { Enabled = false, Intensity = 0.4, Size = 24, Threshold = 0.95 },
	Blur = { Enabled = false, Size = 24 },
	ColorCorrection = { Enabled = false, Brightness = 0, Contrast = 0, Saturation = 0, TintColor = Color3.new(1, 1, 1) },
	SunRays = { Enabled = false, Intensity = 0.25, Spread = 1 },
	ColorGrading = { Enabled = false, TonemapperPreset = Enum.TonemapperPreset.Default },
}

local currentFreecamCustomGui
local v8
local functions

local success2, result2 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserShowGuiHideToggles")
end)
local v9 = success2 and result2

local success3, result3 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserPlayerScriptsRefactor4")
end)
local v10 = success3 and result3

local success4, result4 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserPlayerScriptsRefactor5")
end)
local v11 = success4 and result4

local success5, result5 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamIASRefactor2")
end)
local v12 = success5 and result5

local success6, result6 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamIASRefactor3")
end)
local v13 = success6 and result6

local success7, result7 = pcall(function()
	return UserSettings():IsUserFeatureEnabled("UserFreecamIASRefactor4")
end)
local v14 = success7 and result7

local function makeEffectOverride(className, callback)
	local children = {}
	local childAddedConnection, childAddedConnection2

	local function disable()
		for _, child in ipairs(children) do
			if child.Parent then child.Enabled = true end
		end
		if childAddedConnection then
			childAddedConnection:Disconnect()
			childAddedConnection = nil
		end
		if childAddedConnection2 then
			childAddedConnection2:Disconnect()
			childAddedConnection2 = nil
		end
		children = {}
	end

	local function trySuppress(child) -- 4 equivalent calls inferred from this helper
		if child:IsA(className) and child.Enabled and (not callback or not callback(child)) then
			children[#children + 1] = child
			child.Enabled = false
		end
	end

	local function enable()
		children = {}
		for _, child in ipairs(currentCamera:GetChildren()) do
			trySuppress(child) -- inferred equivalent call
		end
		for _, child in ipairs(Lighting:GetChildren()) do
			trySuppress(child) -- inferred equivalent call
		end
		childAddedConnection = currentCamera.ChildAdded:Connect(function(child)
			trySuppress(child) -- inferred equivalent call
		end)
		childAddedConnection2 = Lighting.ChildAdded:Connect(function(child)
			trySuppress(child) -- inferred equivalent call
		end)
	end

	return enable, disable
end

local isEnabled = false
local effectOverride, disable = makeEffectOverride("PostEffect", function(p)
	return p.Name:sub(1, 7) == "Freecam"
end)

local list

local function doToggleMasterEffects()
	isEnabled = not isEnabled
	if isEnabled then
		effectOverride()
	else
		disable()
		for _, item in ipairs(list) do
			local result = item.get()
			if result then result.Enabled = false end
		end
	end
end

local function doToggleDoF()
	if v10 and not isEnabled then return end
	local v = v2
	if v then v.Enabled = not v.Enabled end
end
local function doToggleBloom()
	if v10 and not isEnabled then return end
	local v = v3
	if v then v.Enabled = not v.Enabled end
end
local function doToggleBlur()
	if v10 and not isEnabled then return end
	local v = v4
	if v then v.Enabled = not v.Enabled end
end
local function doToggleColorCorrection()
	if v10 and not isEnabled then return end
	local v = v5
	if v then v.Enabled = not v.Enabled end
end
local function doToggleSunRays()
	if v10 and not isEnabled then return end
	local v = v6
	if v then v.Enabled = not v.Enabled end
end
local function doToggleColorGrading()
	if v10 and not isEnabled then return end
	local v = v7
	if v then v.Enabled = not v.Enabled end
end

list = {
	{
		key = "DepthOfField", class = "DepthOfFieldEffect",
		get = function() return v2 end,
		set = function(value) v2 = value end,
		props = { "FarIntensity", "NearIntensity", "FocusDistance", "InFocusRadius" },
	}, {
		key = "Bloom", class = "BloomEffect",
		get = function() return v3 end,
		set = function(value) v3 = value end,
		props = { "Intensity", "Size", "Threshold" },
	}, {
		key = "Blur", class = "BlurEffect",
		get = function() return v4 end,
		set = function(value) v4 = value end,
		props = { "Size" },
	}, {
		key = "ColorCorrection", class = "ColorCorrectionEffect",
		get = function() return v5 end,
		set = function(value) v5 = value end,
		props = { "Brightness", "Contrast", "Saturation", "TintColor" },
	}, {
		key = "SunRays", class = "SunRaysEffect",
		get = function() return v6 end,
		set = function(value) v6 = value end,
		props = { "Intensity", "Spread" },
	}, {
		key = "ColorGrading", class = "ColorGradingEffect", parent = v11 and Lighting or nil,
		get = function() return v7 end,
		set = function(value) v7 = value end,
		props = { "TonemapperPreset" },
	},
}

local childAddedConnection
local playerAddedConnection
local playerRemovingConnection

local isEnabled2 = false
local z = state.PlayerLock.DefaultZoom
local y = state.PlayerLock.DefaultHeight
local players = {}
local index = 1
local rootPart

local enabled = false
local enabled2 = false

local lastTime = -math.huge
local lastTime2 = -math.huge

local freqs = {
	movement = state.Movement.Stiffness,
	pan = state.Pan.Stiffness,
	fov = state.Fov.Stiffness,
	roll = state.Roll.Stiffness,
}

local action

local class = {}
class.__index = class

function class.new(p, p2)
	local self = setmetatable({}, class)
	self.f = p
	self.p = p2
	self.v = p2 * 0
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
local vector3 = Vector3.new()
local fieldOfView = 0

local object = class.new(freqs.movement, Vector3.new())
local object2 = class.new(freqs.pan, Vector2.new())
local object3 = class.new(freqs.fov, 0)
local object4 = class.new(freqs.roll, 0)

local v15 = {}
local v16 = {}

local v17 = {
	movement = 1,
	pan = 1,
	fov = 1,
	roll = 1,
}

local flag = false
local fn

local stateChanged = false
local modeIndex = 1
local navigationStack = {}
local stateChanged2 = false
local stateChanged3 = false

local function findPlayerLockRootPart(p)
	if not players or #players < 1 then return nil end
	for _ = 1, #players do
		index = (index - 1 + p) % #players + 1
		local player = players[index]
		local character = player and player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.RootPart then return humanoid.RootPart end
		end
		if p == 0 then p = 1 end
	end
	isEnabled2 = false
	return nil
end

local list2 = {
	{ name = "Custom", color = nil },
	{ name = "White", color = Color3.new(1, 1, 1) },
	{ name = "Warm", color = Color3.fromRGB(255, 230, 200) },
	{ name = "Cool", color = Color3.fromRGB(200, 220, 255) },
	{ name = "Red", color = Color3.new(1, 0, 0) },
	{ name = "Green", color = Color3.new(0, 1, 0) },
	{ name = "Blue", color = Color3.new(0, 0, 1) },
	{ name = "Yellow", color = Color3.new(1, 1, 0) },
	{ name = "Cyan", color = Color3.new(0, 1, 1) },
	{ name = "Magenta", color = Color3.new(1, 0, 1) },
	{ name = "Orange", color = Color3.fromRGB(255, 140, 0) },
	{ name = "Purple", color = Color3.fromRGB(128, 0, 255) },
}

local index2 = 1
local tintColor = Color3.new(1, 1, 1)

local function doTogglePlayerLock()
	isEnabled2 = not isEnabled2
	if isEnabled2 then
		z = state.PlayerLock.DefaultZoom
		y = state.PlayerLock.DefaultHeight
		rootPart = findPlayerLockRootPart(0)
	end
end

local function doToggleScreenGuis()
	enabled = not enabled
	if functions then
		for _, v in pairs(functions.getScreenGuis()) do
			if v.Parent and v ~= freecam then
				v.Enabled = enabled
			end
		end
	end
end

local function doToggleLeaderboard()
	enabled2 = not enabled2
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, enabled2)
end

local function makeEffectGroup(name, toggle, callback, options, options2)
	local modes = {
		{
			type = "toggle", name = "Enable",
			toggle = toggle,
			isEnabled = function()
				local result = callback()
				return result and result.Enabled
			end,
		},
	}
	for _, option in ipairs(options or {}) do
		modes[#modes + 1] = {
			type = "axis",
			name = option.name,
			adj = option.adjCfg.Adj, min = option.adjCfg.Min, max = option.adjCfg.Max,
			get = function()
				local result = callback()
				return result and result[option.prop] or 0
			end,
			set = function(value)
				local result = callback()
				if result then result[option.prop] = value end
			end,
		}
	end
	for _, option in ipairs(options2 or {}) do
		modes[#modes + 1] = option
	end
	return { type = "group", name = name, modes = modes }
end

local function makeTintChannel(kind: string)
	if v12 then
		return {
			type = "axis", name = "Tint " .. kind, adj = 64, min = 0, max = 255, format = "%.0f",
			get = function()
				return (v5 and v5.TintColor or tintColor)[kind] * 255
			end,
			set = function(value)
				local tintColor2 = v5 and v5.TintColor or tintColor
				local r, g, b = tintColor2.R, tintColor2.G, tintColor2.B
				if kind == "R" then
					r = value / 255
				elseif kind == "G" then
					g = value / 255
				else
					b = value / 255
				end
				tintColor = Color3.new(r, g, b)
				index2 = 1
				if v5 then v5.TintColor = tintColor end
			end,
		}
	end
	return {
		type = "axis", name = "Tint " .. kind, adj = 0.02, min = 0, max = 1,
		get = function() return tintColor[kind] end,
		set = function(value)
			local r = tintColor.R
			local g = tintColor.G
			local b = tintColor.B
			if kind == "R" then
				r = value
			elseif kind == "G" then
				g = value
			else
				b = value
			end
			tintColor = Color3.new(r, g, b)
			index2 = 1
			if v5 then v5.TintColor = tintColor end
		end,
	}
end

local function buildCustomEffectsGroup()
	local customEffectsGroup = {
		type = "group", name = "Custom Post Processing",

		modes = {
			{
				type = "toggle", name = "Enable",
				toggle = doToggleMasterEffects,
				isEnabled = function() return isEnabled end,
			}, makeEffectGroup("Depth of Field", doToggleDoF, function() return v2 end, {
				{ name = "Far", adjCfg = state.DoF.FarIntensity, prop = "FarIntensity" },
				{ name = "Near", adjCfg = state.DoF.NearIntensity, prop = "NearIntensity" },
				{ name = "Focus Distance", adjCfg = state.DoF.FocusDistance, prop = "FocusDistance" },
				{ name = "Focus Radius", adjCfg = state.DoF.FocusRadius, prop = "InFocusRadius" },
			}),
			makeEffectGroup("Bloom", doToggleBloom, function() return v3 end, {
				{ name = "Intensity", adjCfg = state.Bloom.Intensity, prop = "Intensity" },
				{ name = "Size", adjCfg = state.Bloom.Size, prop = "Size" },
				{ name = "Threshold", adjCfg = state.Bloom.Threshold, prop = "Threshold" },
			}),
			makeEffectGroup("Blur", doToggleBlur, function() return v4 end, {
				{ name = "Size", adjCfg = state.Blur.Size, prop = "Size" },
			}),
			makeEffectGroup(
				"Color Correction",
				doToggleColorCorrection,
				function() return v5 end,
				{
					{ name = "Brightness", adjCfg = state.ColorCorrection.Brightness, prop = "Brightness" },
					{ name = "Contrast", adjCfg = state.ColorCorrection.Contrast, prop = "Contrast" },
					{ name = "Saturation", adjCfg = state.ColorCorrection.Saturation, prop = "Saturation" },
				},
				{
					{
						type = "cycle", name = "Tint",
						items = function() return list2 end,
						getIndex = function() return index2 end,
						setIndex = function(index)
							index2 = index
							if v5 then
								if index == 1 then
									v5.TintColor = tintColor
								else
									local color = list2[index].color
									v5.TintColor = color
									if not v12 then
										tintColor = color
									end
								end
							end
						end,
						displayItem = function(p) return p.name end,
					}, makeTintChannel("R"),
					makeTintChannel("G"),
					makeTintChannel("B"),
				}
			),

			makeEffectGroup("Sun Rays", doToggleSunRays, function() return v6 end, {
				{ name = "Intensity", adjCfg = state.SunRays.Intensity, prop = "Intensity" },
				{ name = "Spread", adjCfg = state.SunRays.Spread, prop = "Spread" },
			}),
			makeEffectGroup(
				"Color Grading",
				doToggleColorGrading,
				function() return v7 end,
				nil,
				{
					{
						type = "cycle", name = "Tonemap",
						items = function()
							return { Enum.TonemapperPreset.Default, Enum.TonemapperPreset.Retro }
						end,
						getIndex = function(): number
							if v7 and v7.TonemapperPreset == Enum.TonemapperPreset.Retro then
								return 2
							end
							return 1
						end,
						setIndex = function(index)
							if v7 then
								local tonemapperPresets = { Enum.TonemapperPreset.Default, Enum.TonemapperPreset.Retro }
								v7.TonemapperPreset = tonemapperPresets[index]
							end
						end,
						displayItem = function(p) return p.Name end,
					},
				}
			),
		},
	}
	if v10 then
		for i = 2, #customEffectsGroup.modes do
			customEffectsGroup.modes[i].disabled = function(): boolean return not isEnabled end
		end
	end
	return customEffectsGroup
end

local function makeSpeedStiffnessGroup(name, data, key, key2, object)
	return {
		type = "group",
		name = name,
		modes = {
			{
				type = "axis", name = "Speed",
				adj = data.AdjSpeed, min = data.MinSpeed, max = data.MaxSpeed,
				get = function() return v17[key] end,
				set = function(value) v17[key] = value end,
			}, {
				type = "axis", name = "Stiffness",
				adj = data.AdjStiffness, min = data.MinStiffness, max = data.MaxStiffness,
				get = function() return freqs[key2] end,
				set = function(freq)
					freqs[key2] = freq
					object:SetFreq(freq)
				end,
			},
		},
	}
end
local modes = {
	buildCustomEffectsGroup(),

	{
		type = "group",
		name = "Player Lock",
		modes = {
			{
				type = "toggle", name = "Enable",
				toggle = doTogglePlayerLock,
				isEnabled = function() return isEnabled2 end,
			}, {
				type = "cycle", name = "Target",
				items = function() return players end,
				getIndex = function() return index end,
				setIndex = function(index3)
					index = index3
					local player = players[index3]
					local character = player and player.Character
					if character then
						local humanoid = character:FindFirstChildOfClass("Humanoid")
						rootPart = humanoid and humanoid.RootPart or nil
					else
						rootPart = nil
					end
				end,
				displayItem = function(p) return p.Name end,
			},
		},
	},
	{
		type = "group",
		name = v13 and "UI Visibility" or "UI",
		modes = {
			{
				type = "toggle", name = "Screen GUIs",
				toggle = doToggleScreenGuis,
				isEnabled = function() return enabled end,
			}, {
				type = "toggle", name = "Leaderboard",
				toggle = doToggleLeaderboard,
				isEnabled = function() return enabled2 end,
			},
		},
	},
	makeSpeedStiffnessGroup("Movement", state.Movement, "movement", "movement", object),
	makeSpeedStiffnessGroup("Field of View", state.Fov, "fov", "fov", object3),
	makeSpeedStiffnessGroup(v13 and "Roll" or "Tilt", state.Roll, "roll", "roll", object4),
	makeSpeedStiffnessGroup(v13 and "Rotation" or "Pan", state.Pan, "pan", "pan", object2),
}
if v13 then
	modes = { modes[4], modes[7], modes[6], modes[5], modes[1], modes[2], modes[3] }
end
local isDisabled
local nextEnabledIndex
if v10 then
	function isDisabled(p)
		return p.disabled and p.disabled()
	end

	function nextEnabledIndex(modes, index, p)
		local len = #modes
		for _ = 1, len do
			index = (index - 1 + p) % len + 1
			if not isDisabled(modes[index]) then
				break
			end
		end
		return index
	end
end

local function currentMode() -- 6 equivalent calls inferred from this helper
	if #navigationStack > 0 then
		local navigation = navigationStack[#navigationStack]
		return navigation.modes[navigation.index]
	end
	return modes[modeIndex]
end

local function createBinding(parent, binding)
	local inputBinding = Instance.new("InputBinding")
	if binding.keyCode then inputBinding.KeyCode = binding.keyCode end
	if binding.up then inputBinding.Up = binding.up end
	if binding.down then inputBinding.Down = binding.down end
	if binding.left then inputBinding.Left = binding.left end
	if binding.right then inputBinding.Right = binding.right end
	if binding.scale then inputBinding.Scale = binding.scale end
	if binding.vector2Scale then inputBinding.Vector2Scale = binding.vector2Scale end
	if binding.responseCurve then inputBinding.ResponseCurve = binding.responseCurve end
	if binding.primaryModifier then inputBinding.PrimaryModifier = binding.primaryModifier end
	inputBinding.Parent = parent
	return inputBinding
end

local function createAction(parent, data)
	local inputAction = Instance.new("InputAction")
	inputAction.Name = data.name
	inputAction.Type = data.type
	inputAction.Parent = parent
	for _, binding in ipairs(data.bindings) do
		createBinding(inputAction, binding)
	end
	return inputAction
end

local function makeDoubleTapHandler(duration, duration2, callback) -- 1 equivalent call inferred from this helper
	local startTime
	local lastTime = 0
	return function(value)
		if math.abs(value) > 0.01 then
			local now = os.clock()
			if startTime ~= nil and now - startTime <= duration then
				if now - lastTime >= duration2 then
					callback()
					lastTime = now
				end
				startTime = nil
			else
				startTime = now
			end
		end
	end, function() startTime = nil end
end

local function createIASContexts()
	local actions = state.Actions

	local parent

	if v14 then
		local freecamInput = Instance.new("Folder")
		freecamInput.Name = "FreecamInput"
		freecamInput.Parent = StarterPlayer
		script.Destroying:Connect(function()
			freecamInput:Destroy()
		end)
		parent = freecamInput
	else
		parent = script
	end

	local freecamToggleContext = Instance.new("InputContext")
	freecamToggleContext.Name = "FreecamToggleContext"
	freecamToggleContext.Priority = 3000
	freecamToggleContext.Sink = false
	freecamToggleContext.Enabled = true
	freecamToggleContext.Parent = parent
	action = createAction(freecamToggleContext, actions.Toggle)

	local freecamInputContext = Instance.new("InputContext")
	freecamInputContext.Name = "FreecamInputContext"
	freecamInputContext.Priority = 2000
	freecamInputContext.Sink = true
	freecamInputContext.Enabled = false
	freecamInputContext.Parent = parent
	v15._sinkContext = freecamInputContext

	v16.Pan = createAction(freecamInputContext, actions.Pan)
	v16.MovementMove = createAction(freecamInputContext, actions.MovementMove)
	v16.MovementElevate = createAction(freecamInputContext, actions.MovementElevate)
	v16.Fov = createAction(freecamInputContext, actions.Fov)
	v16.Shift = createAction(freecamInputContext, actions.Shift)

	local action2 = createAction(freecamInputContext, actions.Tilt)
	v16.Tilt = action2

	local doubleTapHandler, v = makeDoubleTapHandler(state.DoubleTap.Threshold, state.DoubleTap.Debounce, function() -- inferred equivalent call
		vector3 = Vector3.new(vector3.x, vector3.y, 0)
		object4:Reset(0)
		flag = true
	end)

	fn = v
	local doubleTapHandler2 = doubleTapHandler

	action2.StateChanged:Connect(function(oldState: number)
		if flag then
			if math.abs(oldState) < 0.01 then flag = false end
			return
		end
		doubleTapHandler2(oldState)
	end)

	local action3 = createAction(freecamInputContext, actions.ModeToggle)
	action3.StateChanged:Connect(function(oldState: boolean)
		if not oldState then return end
		if v10 then
			if stateChanged then
				if stateChanged3 then
					stateChanged3 = false
				elseif #navigationStack > 0 then
					local navigation = navigationStack[#navigationStack]
					local enabledIndex = nextEnabledIndex(navigation.modes, navigation.index, -1)
					if enabledIndex < navigation.index then
						navigation.index = enabledIndex
					else
						navigationStack[#navigationStack] = nil
					end
				else
					local enabledIndex = nextEnabledIndex(modes, modeIndex, -1)
					if enabledIndex < modeIndex then
						modeIndex = enabledIndex
					else
						stateChanged = false
					end
				end
			else
				stateChanged = true
			end
		elseif stateChanged then
			if stateChanged2 then
				stateChanged2 = false
			elseif #navigationStack > 0 then
				navigationStack[#navigationStack] = nil
			else
				stateChanged = false
			end
		else
			stateChanged = true
		end
	end)

	local action4 = createAction(freecamInputContext, actions.ModeNext)
	action4.StateChanged:Connect(function(oldState: boolean)
		if not oldState then return end
		if v10 then
			if not stateChanged then
				stateChanged = true
			elseif stateChanged3 then
				stateChanged3 = false
			elseif #navigationStack > 0 then
				local navigation = navigationStack[#navigationStack]
				navigation.index = nextEnabledIndex(navigation.modes, navigation.index, 1)
			else
				modeIndex = nextEnabledIndex(modes, modeIndex, 1)
			end
		else
			if not stateChanged then return end
			if stateChanged2 then return end

			if #navigationStack > 0 then
				local navigation = navigationStack[#navigationStack]
				navigation.index = navigation.index % #navigation.modes + 1
			else
				local mode = modes[modeIndex]
				if mode.type == "group" then
					table.insert(navigationStack, { modes = mode.modes, index = 1, groupName = mode.name })
				elseif mode.type == "toggle" then
					mode.toggle()
				elseif mode.type == "cycle" then
					local items = mode.items()
					if #items > 0 then mode.setIndex(mode.getIndex() % #items + 1) end
				elseif mode.type == "action" then
					mode.action()
				elseif mode.type == "axis" then
					stateChanged2 = true
				end
			end
		end
	end)

	local action5 = createAction(freecamInputContext, actions.ModeAxis)
	action5.StateChanged:Connect(function(oldState: number)
		if not stateChanged or oldState == 0 then return end
		if v10 then
			local currentMode2 = currentMode() -- inferred equivalent call
			if stateChanged3 then
				if currentMode2.type == "toggle" then
					currentMode2.toggle()
				elseif currentMode2.type == "cycle" then
					local items = currentMode2.items()
					if #items > 0 then
						if oldState > 0 then
							currentMode2.setIndex(currentMode2.getIndex() % #items + 1)
						else
							currentMode2.setIndex((currentMode2.getIndex() - 2) % #items + 1)
						end
					end
				elseif currentMode2.type == "action" then
					currentMode2.action()
				elseif currentMode2.type then
				end
			elseif oldState > 0 then
				if isDisabled(currentMode2) then return end

				if currentMode2.type == "group" then
					table.insert(navigationStack, {
						modes = currentMode2.modes,
						index = 1,
						groupName = currentMode2.name,
					})
				elseif currentMode2.type == "action" then
					currentMode2.action()
				else
					stateChanged3 = true
				end
			elseif oldState < 0 then
				stateChanged3 = false
				if #navigationStack > 0 then
					navigationStack[#navigationStack] = nil
				else
					stateChanged = false
				end
			end
		else
			if stateChanged2 then return end

			if #navigationStack > 0 then
				local currentMode2 = currentMode() -- inferred equivalent call
				if currentMode2.type == "group" then
					table.insert(navigationStack, {
						modes = currentMode2.modes,
						index = 1,
						groupName = currentMode2.name,
					})
				elseif currentMode2.type == "toggle" then
					currentMode2.toggle()
				elseif currentMode2.type == "cycle" then
					local items = currentMode2.items()
					if #items == 0 then return end
					if oldState > 0 then
						currentMode2.setIndex(currentMode2.getIndex() % #items + 1)
					elseif oldState < 0 then
						currentMode2.setIndex((currentMode2.getIndex() - 2) % #items + 1)
					end
				elseif currentMode2.type == "action" then
					currentMode2.action()
				end
			elseif oldState > 0 then
				modeIndex = modeIndex % #modes + 1
			elseif oldState < 0 then
				modeIndex = (modeIndex - 2) % #modes + 1
			end
		end
	end)
	v16.ModeAxis = action5
end

createIASContexts()

function v15.Movement()
	local movementMoveState = v16.MovementMove:GetState()
	return Vector3.new(movementMoveState.X, v16.MovementElevate:GetState(), movementMoveState.Y)
		* (v17.movement * (v16.Shift:GetState() and state.Movement.ShiftMul or 1))
end

function v15.Pan()
	local state = v16.Pan:GetState()
	return Vector2.new(state.Y, -state.X) * v17.pan
end

function v15.Fov()
	return v16.Fov:GetState() * v17.fov
end

function v15.Roll()
	return (flag and 0 or v16.Tilt:GetState()) * v17.roll
end

function v15.ModeControl(x)
	if not stateChanged then return end
	if v10 then
		if not stateChanged3 then return end
	elseif #navigationStack == 0 and not stateChanged2 then
		return
	end
	local currentMode2 = currentMode() -- inferred equivalent call
	if currentMode2.type ~= "axis" then return end
	local product = v16.ModeAxis:GetState() * currentMode2.adj * x
	if product ~= 0 then
		currentMode2.set(clamp(currentMode2.get() + product, currentMode2.min, currentMode2.max))
	end
end

function v15.StartCapture()
	v15._sinkContext.Enabled = true
end

function v15.StopCapture()
	v15._sinkContext.Enabled = false
	flag = false
	if fn then fn() end
	stateChanged = false
	if v10 then
		table.clear(navigationStack)
		stateChanged3 = false
	else
		navigationStack = {}
	end
	stateChanged2 = false
end

function v15.getModeActive()
	return stateChanged
end

function v15.getModeName()
	return currentMode().name -- inferred equivalent call
end

function v15.getModeBreadcrumb(): string
	if #navigationStack == 0 then return "" end
	local groupNames = {}
	for _, navigation in ipairs(navigationStack) do
		table.insert(groupNames, navigation.groupName)
	end
	return table.concat(groupNames, " › ")
end
function v15.getModeDisplay()
	local currentMode2 = currentMode() -- inferred equivalent call
	if currentMode2.type == "group" then
		return ""
	elseif currentMode2.type == "axis" then
		return string.format(v12 and currentMode2.format or "%.2f", currentMode2.get())
	elseif currentMode2.type == "toggle" then
		return currentMode2.isEnabled() and "ON" or "OFF"
	elseif currentMode2.type == "cycle" then
		local items = currentMode2.items()
		if #items == 0 then return "None" end
		local item = items[currentMode2.getIndex()]
		return item and currentMode2.displayItem(item) or "None"
	elseif currentMode2.type == "action" then
		return "(fire)"
	end
	return ""
end

function v15.getModeHint()
	local mode = modes[modeIndex]

	local function lrVerb(kind: string): string? -- 2 equivalent calls inferred from this helper
		if kind == "axis" then
			return "Hold to adjust"
		elseif kind == "toggle" then
			return "Tap to flip"
		elseif kind == "cycle" then
			return "Tap to cycle"
		elseif kind == "action" then
			return "Tap to fire"
		elseif kind == "group" then
			return "Enter"
		end

		return nil
	end

	if #navigationStack > 0 then
		local navigation = navigationStack[#navigationStack]
		local index = navigation.index % #navigation.modes + 1
		local name = navigation.modes[index].name
		local nav = "[↑] Back  [↓] " .. name
		local lrVerb2 = lrVerb(currentMode().type) -- inferred equivalent call
		return { nav = nav, action = lrVerb2 and "[←][→] " .. lrVerb2 or "" }
	end
	if stateChanged2 then
		local lrVerb2 = lrVerb(mode.type) -- inferred equivalent call
		return { nav = "[↑] Back", action = lrVerb2 and "[←][→] " .. lrVerb2 or "" }
	end

	local kind = mode.type

	local text = kind == "group" and "Enter"
		or kind == "toggle" and "Flip"
		or kind == "cycle" and "Cycle"
		or kind == "action" and "Fire"
		or kind == "axis" and "Adjust"
		or "Select"

	local name = modes[(modeIndex - 2) % #modes + 1].name
	local name2 = modes[modeIndex % #modes + 1].name
	return {
		nav = "[↑] Close  [↓] " .. text,
		action = "[←] " .. name .. "  [→] " .. name2,
	}
end

function v15.getTintColorName()
	if index2 >= 1 and index2 <= #list2 then
		return list2[index2].name
	end
	return "Custom"
end
function v15.getActiveGroupName()
	if not stateChanged or #navigationStack == 0 then return nil end
	return navigationStack[1].groupName
end

if v10 then
	v15._navigationStack = navigationStack
	v15._modes = modes
	function v15._getModeIndex()
		return modeIndex
	end
	function v15._isMonitorItemSelected()
		return stateChanged3
	end
end

local list3 = {
	{
		get = function() return v3 end, key = "bloom", group = "Custom Post Processing",
		fmt = function(data): string
			return string.format(
				"Intensity: %.2f  Size: %.1f\nThreshold: %.2f",
				data.Intensity,
				data.Size,
				data.Threshold
			)
		end,
	}, {
		get = function() return v4 end, key = "blur", group = "Custom Post Processing",
		fmt = function(p): string return string.format("Size: %.1f", p.Size) end,
	}, {
		get = function() return v5 end, key = "cc", group = "Custom Post Processing",
		fmt = function(data): string
			return string.format(
				"Brightness: %.2f  Contrast: %.2f\nSaturation: %.2f  Tint: %s",
				data.Brightness,
				data.Contrast,
				data.Saturation,
				v15.getTintColorName()
			)
		end,
	}, {
		get = function() return v6 end, key = "sunrays", group = "Custom Post Processing",
		fmt = function(p): string
			return string.format(
				"Intensity: %.2f  Spread: %.2f",
				p.Intensity,
				p.Spread
			)
		end,
	}, {
		get = function() return v7 end, key = "colorgrading", group = "Custom Post Processing",
		fmt = function(p): string
			return string.format("Color Grading: %s", p.TonemapperPreset.Name)
		end,
	}, {
		get = function() return v2 end, key = "dof", group = "Custom Post Processing",
		fmt = function(data): string
			return string.format(
				"Far: %.2f  Near: %.2f\nDistance: %.1f  Radius: %.1f",
				data.FarIntensity,
				data.NearIntensity,
				data.FocusDistance,
				data.InFocusRadius
			)
		end,
	},
}
local function setBubble(p, text) -- 3 equivalent calls inferred from this helper
	p.bubble.Visible = text ~= ""
	if text ~= "" then p.label.Text = text end
end

local v18, fn2, fn3
if v10 then
	local list4 = {}
	local count = 12

	fn2 = function(parent)
		local freecamMonitorPanel = Instance.new("Frame")
		freecamMonitorPanel.Name = "FreecamMonitorPanel"
		freecamMonitorPanel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		freecamMonitorPanel.BackgroundTransparency = 0.2
		freecamMonitorPanel.BorderSizePixel = 0
		freecamMonitorPanel.Size = UDim2.new(0, 240, 0, 0)
		freecamMonitorPanel.AutomaticSize = Enum.AutomaticSize.Y
		freecamMonitorPanel.AnchorPoint = Vector2.new(1, 1)
		freecamMonitorPanel.Position = UDim2.new(1, -16, 1, -16)
		freecamMonitorPanel.Visible = false

		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 8)
		uiCorner.Parent = freecamMonitorPanel

		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingTop = UDim.new(0, 8)
		uiPadding.PaddingBottom = UDim.new(0, 8)
		uiPadding.PaddingLeft = UDim.new(0, 12)
		uiPadding.PaddingRight = UDim.new(0, 12)
		uiPadding.Parent = freecamMonitorPanel

		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.FillDirection = Enum.FillDirection.Vertical
		uiListLayout.Padding = UDim.new(0, 1)
		uiListLayout.Parent = freecamMonitorPanel

		local breadcrumb = Instance.new("TextLabel")
		breadcrumb.Name = "Breadcrumb"
		breadcrumb.BackgroundTransparency = 1
		breadcrumb.TextColor3 = Color3.fromRGB(150, 150, 150)
		breadcrumb.Font = Enum.Font.GothamMedium
		breadcrumb.TextSize = 11
		breadcrumb.TextXAlignment = Enum.TextXAlignment.Left
		breadcrumb.Size = UDim2.new(1, 0, 0, 16)
		breadcrumb.LayoutOrder = 0
		breadcrumb.Visible = false
		breadcrumb.Parent = freecamMonitorPanel

		list4 = {}
		for i = 1, count do
			local frame = Instance.new("Frame")
			frame.Name = "Row" .. i
			frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			frame.BackgroundTransparency = 1
			frame.BorderSizePixel = 0
			frame.Size = UDim2.new(1, 0, 0, 22)
			frame.LayoutOrder = i
			frame.Visible = false

			local uiCorner2 = Instance.new("UICorner")
			uiCorner2.CornerRadius = UDim.new(0, 4)
			uiCorner2.Parent = frame

			local uiPadding2 = Instance.new("UIPadding")
			uiPadding2.PaddingLeft = UDim.new(0, 6)
			uiPadding2.PaddingRight = UDim.new(0, 6)
			uiPadding2.Parent = frame

			local name = Instance.new("TextLabel")
			name.Name = "Name"
			name.BackgroundTransparency = 1
			name.TextColor3 = Color3.new(1, 1, 1)
			name.Font = Enum.Font.GothamMedium
			name.TextSize = 14
			name.TextXAlignment = Enum.TextXAlignment.Left
			name.Size = UDim2.new(0.55, 0, 1, 0)
			name.Position = UDim2.new(0, 0, 0, 0)
			name.Parent = frame

			local value = Instance.new("TextLabel")
			value.Name = "Value"
			value.BackgroundTransparency = 1
			value.TextColor3 = Color3.fromRGB(180, 180, 180)
			value.Font = Enum.Font.GothamMedium
			value.TextSize = 14
			value.TextXAlignment = Enum.TextXAlignment.Right
			value.Size = UDim2.new(0.45, 0, 1, 0)
			value.Position = UDim2.new(0.55, 0, 0, 0)
			value.Parent = frame

			frame.Parent = freecamMonitorPanel
			list4[i] = { frame = frame, nameLabel = name, valueLabel = value }
		end

		local hint = Instance.new("TextLabel")
		hint.Name = "Hint"
		hint.BackgroundTransparency = 1
		hint.TextColor3 = Color3.fromRGB(120, 120, 120)
		hint.Font = Enum.Font.Gotham
		hint.TextSize = 12
		hint.TextXAlignment = Enum.TextXAlignment.Left
		hint.Size = UDim2.new(1, 0, 0, 20)
		hint.LayoutOrder = count + 1
		hint.Parent = freecamMonitorPanel

		freecamMonitorPanel.Parent = parent
		v18 = { panel = freecamMonitorPanel, breadcrumb = breadcrumb, hint = hint }
	end

	local function fn4(mode)
		if mode.type == "group" then
			return "›"
		elseif mode.type == "toggle" then
			return mode.isEnabled() and "On" or "Off"
		elseif mode.type == "axis" then
			return string.format(v12 and mode.format or "%.2f", mode.get())
		elseif mode.type == "cycle" then
			local items = mode.items()
			if #items == 0 then return "--" end
			local item = items[mode.getIndex()]
			return item and mode.displayItem(item) or "--"
		elseif mode.type == "action" then
			return ""
		end
		return ""
	end

	local function fn5(mode, flag, monitorItemSelected): Color3
		if mode.type == "toggle" then
			if mode.isEnabled() then
				return Color3.fromRGB(0, 176, 111)
			end
			return Color3.fromRGB(150, 150, 150)
		end

		if flag and monitorItemSelected then
			return Color3.new(1, 1, 1)
		end
		return Color3.fromRGB(180, 180, 180)
	end

	fn3 = function()
		if not v18 then return end
		local panel = v18.panel
		if not v15.getModeActive() then
			panel.Visible = false
			return
		end
		panel.Visible = true
		local modes, index

		if #v15._navigationStack > 0 then
			local navigation = v15._navigationStack[#v15._navigationStack]
			modes = navigation.modes
			index = navigation.index
		else
			modes = v15._modes
			index = v15._getModeIndex()
		end

		local modeBreadcrumb = v15.getModeBreadcrumb()
		v18.breadcrumb.Text = modeBreadcrumb
		v18.breadcrumb.Visible = modeBreadcrumb ~= ""

		local monitorItemSelected = v15._isMonitorItemSelected()
		local min = math.min(#modes, count)
		for i = 1, count do
			local item = list4[i]
			if i <= min then
				local mode = modes[i]
				local flag = i == index
				local disabled = mode.disabled and mode.disabled()
				item.frame.Visible = true

				if flag and not disabled then
					item.nameLabel.Text = "> " .. mode.name
					item.nameLabel.TextColor3 = Color3.new(1, 1, 1)
					item.nameLabel.Font = Enum.Font.GothamMedium
					item.frame.BackgroundTransparency = if monitorItemSelected then 0.88 else 1
				elseif disabled then
					item.nameLabel.Text = "  " .. mode.name
					item.nameLabel.TextColor3 = Color3.fromRGB(80, 80, 80)
					item.nameLabel.Font = Enum.Font.GothamMedium
					item.frame.BackgroundTransparency = 1
				else
					item.nameLabel.Text = "  " .. mode.name
					item.nameLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
					item.nameLabel.Font = Enum.Font.GothamMedium
					item.frame.BackgroundTransparency = 1
				end

				item.valueLabel.Text = fn4(mode)
				item.valueLabel.TextColor3 = disabled and Color3.fromRGB(60, 60, 60)
					or fn5(mode, flag, monitorItemSelected)
			else
				item.frame.Visible = false
			end
		end

		if monitorItemSelected then
			if v13 then
				v18.hint.Text = "↑↓ Exit selection   ←→ Adjust"
			else
				v18.hint.Text = "←→ Adjust   ↑↓ Exit selection"
			end
		else
			v18.hint.Text = "↑↓ Navigate   → Select   ← Back"
		end
	end
end

local function StepFreecam(p2)
	v15.ModeControl(p2)

	local result = object:Update(p2, v15.Movement())
	local result8 = object2:Update(p2, v15.Pan())
	local result9 = object3:Update(p2, v15.Fov())
	local result10 = object4:Update(p2, v15.Roll())

	local v = sqrt(0.7002075382097097 / tan(rad(fieldOfView / 2)))

	local previousFieldOfView = fieldOfView
	fieldOfView = clamp(fieldOfView + result9 * state.Fov.Gain * (p2 / v), 1, 120)
	if math.abs(fieldOfView - previousFieldOfView) > 0.01 then
		lastTime = os.clock()
	end

	if
		result.Magnitude > 0.05
		or result8.Magnitude > 0.0005
		or math.abs(result10) > 0.0005
		or math.abs(result9) > 0.0005
	then
		lastTime2 = os.clock()
	end
	local vector = result8 * state.Pan.Gain * (p2 / v)
	vector3 += Vector3.new(vector.X, vector.Y, result10 * state.Roll.Gain * (p2 / v))
	local function wrapAngle(p: number) -- 3 equivalent calls inferred from this helper
		p %= 2 * math.pi
		return p > math.pi and p - 2 * math.pi or p
	end
	vector3 = Vector3.new(wrapAngle(vector3.x), wrapAngle(vector3.y), wrapAngle(vector3.z)) -- inferred equivalent call
	local vector3_2 = Vector3.new(result.X, result.Y, -result.Z)
	local cframe = CFrame.new(p)
		* CFrame.fromOrientation(vector3.x, vector3.y, vector3.z)
		* CFrame.new(vector3_2 * state.Movement.Gain * p2)

	if isEnabled2 and rootPart and rootPart.Parent then
		local playerLock = state.PlayerLock
		local product = -result.Z * state.Movement.Gain.Z * p2
		local product2 = result.Y * state.Movement.Gain.Y * p2
		z = clamp(z + product, playerLock.MinZoom, playerLock.MaxZoom)
		y = clamp(y + product2, -playerLock.HeightRange, playerLock.HeightRange)
		local cframe2 = CFrame.new(rootPart.Position + Vector3.new(0, y, 0))
		local cframe3 = CFrame.fromOrientation(vector3.x, vector3.y, vector3.z)
		cframe = cframe2 * cframe3 * CFrame.new(0, 0, z)
	end

	if v10 then
		fn3()
	elseif currentFreecamCustomGui and currentFreecamCustomGui.Parent and v8 and freecam and freecam.Parent then
		local mode = v8.mode
		if v15.getModeActive() then
			if os.clock() - lastTime2 < 2 then
				local texts = {}
				texts[#texts + 1] = string.format(
					"X: %.0f  Y: %.0f  Z: %.0f",
					p.X,
					p.Y,
					p.Z
				)
				texts[#texts + 1] = string.format(
					"Pitch: %.1f°  Yaw: %.1f°  Roll: %.1f°",
					math.deg(vector3.X),
					math.deg(vector3.Y),
					math.deg(vector3.Z)
				)
				if os.clock() - lastTime < 2 then
					texts[#texts + 1] = string.format("Field of View: %.1f", fieldOfView)
				end
				if p2 > 0 then
					local ratio = (cframe.p - p).Magnitude / p2
					if ratio > 0.5 then
						texts[#texts + 1] = string.format("Speed: %.1f", ratio)
					end
				end
				setBubble(v8.status, table.concat(texts, "\n")) -- inferred equivalent call
			else
				v8.status.bubble.Visible = false
			end

			if isEnabled2 and #players > 0 and v15.getActiveGroupName() ~= "Player Lock" then
				setBubble(v8.lock, string.format("Lock: %s", players[index].Name)) -- inferred equivalent call
			else
				v8.lock.bubble.Visible = false
			end

			local activeGroupName = v15.getActiveGroupName()
			for _, item in ipairs(list3) do
				local result11 = item.get()
				if result11 and result11.Enabled and activeGroupName ~= item.group then
					setBubble(v8[item.key], item.fmt(result11)) -- inferred equivalent call
				else
					v8[item.key].bubble.Visible = false
				end
			end

			mode.bubble.Visible = true
			local modeBreadcrumb = v15.getModeBreadcrumb()
			mode.breadcrumb.Text = modeBreadcrumb
			mode.breadcrumb.Visible = modeBreadcrumb ~= ""
			local modeName = v15.getModeName()
			local modeDisplay = v15.getModeDisplay()
			mode.title.Text = modeDisplay ~= "" and modeName .. ": " .. modeDisplay or modeName
			local modeHint = v15.getModeHint()
			mode.nav.Text = modeHint.nav
			mode.nav.Visible = modeHint.nav ~= ""
			mode.action.Text = modeHint.action
			mode.action.Visible = modeHint.action ~= ""

			currentFreecamCustomGui.Visible = true
		else
			currentFreecamCustomGui.Visible = false
		end
	end

	p = cframe.p
	currentCamera.CFrame = cframe
	currentCamera.Focus = cframe
	currentCamera.FieldOfView = fieldOfView
end

functions = {}

local Default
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
		childAddedConnection = playerGui.ChildAdded:Connect(function(screenGui)
			if screenGui:IsA("ScreenGui") and screenGui.Enabled then
				screenGuis[#screenGuis + 1] = screenGui
				screenGui.Enabled = enabled
			end
		end)
	end

	currentCameraFieldOfView = currentCamera.FieldOfView
	currentCamera.FieldOfView = 70

	cameraType = currentCamera.CameraType
	currentCamera.CameraType = Enum.CameraType.Custom

	cframe = currentCamera.CFrame
	focus = currentCamera.Focus

	MouseIconEnabled = UserInputService.MouseIconEnabled
	UserInputService.MouseIconEnabled = false

	Default = Enum.MouseBehavior.Default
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
		if v.Parent and v ~= freecam then v.Enabled = true end
	end
	if childAddedConnection then
		childAddedConnection:Disconnect()
		childAddedConnection = nil
	end
	screenGuis = {}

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
	UserInputService.MouseBehavior = Default
	Default = nil
end

function functions.getScreenGuis()
	return screenGuis
end

local function removePlayerFromList(player)
	for index3, player2 in ipairs(players) do
		if player2 == player then
			table.remove(players, index3)
			if index == index3 and isEnabled2 then
				isEnabled2 = false
				index = 1
			end
			if index3 < index then index -= 1 end
			if not (index > #players or index < 1) then
				break
			end
			index = 1
			return
		end
	end
end

local function initializePlayerList()
	players = Players:GetPlayers()
	for i, player in ipairs(players) do
		if player == localPlayer then
			index = i
			break
		end
	end

	playerAddedConnection = Players.PlayerAdded:Connect(function(player)
		table.insert(players, player)
	end)
	playerRemovingConnection = Players.PlayerRemoving:Connect(removePlayerFromList)
end

local function StartFreecam()
	initializePlayerList()

	local cframe = currentCamera.CFrame
	vector3 = Vector3.new(cframe:toEulerAnglesYXZ())
	p = cframe.p
	fieldOfView = currentCamera.FieldOfView

	object:Reset(Vector3.new())
	object2:Reset(Vector2.new())
	object3:Reset(0)
	object4:Reset(0)

	freecam = localPlayer:WaitForChild("PlayerGui"):WaitForChild("Freecam")
	if v10 then
		if not v18 then
			fn2(freecam)
		end
	elseif not currentFreecamCustomGui or not currentFreecamCustomGui.Parent then
		local freecamCustomGui = Instance.new("Frame")
		freecamCustomGui.Name = "FreecamCustomGui"
		freecamCustomGui.BackgroundTransparency = 1
		freecamCustomGui.AutomaticSize = Enum.AutomaticSize.XY
		freecamCustomGui.AnchorPoint = Vector2.new(1, 1)
		freecamCustomGui.Position = UDim2.new(1, -16, 1, -16)
		freecamCustomGui.Size = UDim2.new(0, 0, 0, 0)
		freecamCustomGui.Visible = false

		local uiListLayout = Instance.new("UIListLayout")
		uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout.FillDirection = Enum.FillDirection.Vertical
		uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		uiListLayout.Padding = UDim.new(0, 6)
		uiListLayout.Parent = freecamCustomGui

		local function makeBubble(name, layoutOrder)
			local frame = Instance.new("Frame")
			frame.Name = name
			frame.BackgroundColor3 = Color3.fromRGB(31, 31, 31)
			frame.BackgroundTransparency = 0.4
			frame.BorderSizePixel = 0
			frame.AutomaticSize = Enum.AutomaticSize.XY
			frame.Size = UDim2.new(0, 0, 0, 0)
			frame.LayoutOrder = layoutOrder
			frame.Visible = false
			local uiCorner = Instance.new("UICorner")
			uiCorner.CornerRadius = UDim.new(0, 8)
			uiCorner.Parent = frame
			local uiPadding = Instance.new("UIPadding")
			uiPadding.PaddingTop = UDim.new(0, 8)
			uiPadding.PaddingBottom = UDim.new(0, 8)
			uiPadding.PaddingLeft = UDim.new(0, 12)
			uiPadding.PaddingRight = UDim.new(0, 12)
			uiPadding.Parent = frame
			local label = Instance.new("TextLabel")
			label.Name = "Label"
			label.BackgroundTransparency = 1
			label.TextColor3 = Color3.new(1, 1, 1)
			label.Font = Enum.Font.GothamMedium
			label.TextSize = 14
			label.TextXAlignment = Enum.TextXAlignment.Left
			label.AutomaticSize = Enum.AutomaticSize.XY
			label.Size = UDim2.new(0, 0, 0, 0)
			label.Parent = frame
			frame.Parent = freecamCustomGui
			return frame, label
		end

		local bubble, label = makeBubble("BloomBubble", 1)
		local bubble2, label2 = makeBubble("BlurBubble", 2)
		local bubble3, label3 = makeBubble("CCBubble", 3)
		local bubble4, label4 = makeBubble("SunRaysBubble", 4)
		local bubble5, label5 = makeBubble("ColorGradingBubble", 5)
		local bubble6, label6 = makeBubble("DofBubble", 6)
		local bubble7, label7 = makeBubble("LockBubble", 7)
		local bubble8, label8 = makeBubble("StatusBubble", 8)

		local modeBubble = Instance.new("Frame")
		modeBubble.Name = "ModeBubble"
		modeBubble.BackgroundColor3 = Color3.fromRGB(31, 31, 31)
		modeBubble.BackgroundTransparency = 0.4
		modeBubble.BorderSizePixel = 0
		modeBubble.AutomaticSize = Enum.AutomaticSize.XY
		modeBubble.Size = UDim2.new(0, 0, 0, 0)
		modeBubble.LayoutOrder = 9
		modeBubble.Visible = false
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 8)
		uiCorner.Parent = modeBubble
		local uiPadding = Instance.new("UIPadding")
		uiPadding.PaddingTop = UDim.new(0, 8)
		uiPadding.PaddingBottom = UDim.new(0, 8)
		uiPadding.PaddingLeft = UDim.new(0, 12)
		uiPadding.PaddingRight = UDim.new(0, 12)
		uiPadding.Parent = modeBubble
		local uiListLayout2 = Instance.new("UIListLayout")
		uiListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
		uiListLayout2.FillDirection = Enum.FillDirection.Vertical
		uiListLayout2.Padding = UDim.new(0, 2)
		uiListLayout2.Parent = modeBubble
		local function makeModeLabel(name, layoutOrder, font, textSize, textColor)
			local textLabel = Instance.new("TextLabel")
			textLabel.Name = name
			textLabel.BackgroundTransparency = 1
			textLabel.TextColor3 = textColor
			textLabel.Font = font
			textLabel.TextSize = textSize
			textLabel.TextXAlignment = Enum.TextXAlignment.Left
			textLabel.AutomaticSize = Enum.AutomaticSize.XY
			textLabel.Size = UDim2.new(0, 0, 0, 0)
			textLabel.LayoutOrder = layoutOrder
			textLabel.Parent = modeBubble
			return textLabel
		end
		local modeLabel = makeModeLabel("Breadcrumb", 1, Enum.Font.Gotham, 11, Color3.fromRGB(100, 100, 100))
		local modeLabel2 = makeModeLabel("Title", 2, Enum.Font.GothamBold, 14, Color3.new(1, 1, 1))
		local modeLabel3 = makeModeLabel("NavHint", 3, Enum.Font.Gotham, 12, Color3.fromRGB(120, 120, 120))
		local modeLabel4 = makeModeLabel("ActionHint", 4, Enum.Font.GothamMedium, 12, Color3.fromRGB(200, 200, 200))
		modeBubble.Parent = freecamCustomGui

		currentFreecamCustomGui = freecamCustomGui
		v8 = {
			bloom = { bubble = bubble, label = label },
			blur = { bubble = bubble2, label = label2 },
			cc = { bubble = bubble3, label = label3 },
			sunrays = { bubble = bubble4, label = label4 },
			colorgrading = { bubble = bubble5, label = label5 },
			dof = { bubble = bubble6, label = label6 },
			lock = { bubble = bubble7, label = label7 },
			status = { bubble = bubble8, label = label8 },
			mode = {
				bubble = modeBubble, breadcrumb = modeLabel,
				title = modeLabel2, nav = modeLabel3, action = modeLabel4,
			},
		}
		freecamCustomGui.Parent = freecam
	end

	functions.Push()
	freecam.Enabled = true

	local function makeEffect(className, name) -- 1 equivalent call inferred from this helper
		local instance = Instance.new(className)
		instance.Name = name
		instance.Parent = currentCamera
		return instance
	end
	for _, item in ipairs(list) do
		local entry = dict[item.key]
		local effect = makeEffect(item.class, "Freecam" .. item.key) -- inferred equivalent call
		if v11 and item.parent then
			effect.Parent = item.parent
		end
		for _, key in ipairs(item.props) do
			effect[key] = entry[key]
		end
		effect.Enabled = entry.Enabled
		item.set(effect)
	end

	RunService:BindToRenderStep("Freecam", Enum.RenderPriority.Camera.Value, StepFreecam)
	v15.StartCapture()
end

local function StopFreecam()
	if playerAddedConnection then
		playerAddedConnection:Disconnect()
		playerAddedConnection = nil
	end
	if playerRemovingConnection then
		playerRemovingConnection:Disconnect()
		playerRemovingConnection = nil
	end
	isEnabled2 = false
	index = 1
	players = {}

	disable()
	isEnabled = false
	for _, item in ipairs(list) do
		local instance = item.get()
		if instance then
			local entry = dict[item.key]
			entry.Enabled = instance.Enabled
			for _, key in ipairs(item.props) do
				entry[key] = instance[key]
			end
			instance:Destroy()
			item.set(nil)
		end
	end

	if v10 and v18 then v18.panel.Visible = false end
	if freecam and freecam.Parent then freecam.Enabled = false end
	enabled = false
	enabled2 = false

	v15.StopCapture()
	RunService:UnbindFromRenderStep("Freecam")
	functions.Pop()
end

local flag2 = false

local function ToggleFreecam() -- 1 equivalent call inferred from this helper
	if flag2 then
		StopFreecam()
	else
		StartFreecam()
	end
	flag2 = not flag2
	if v9 then
		script:SetAttribute(state.AttributeName, flag2)
	end
end

action.StateChanged:Connect(function(oldState: boolean)
	if oldState then
		ToggleFreecam() -- inferred equivalent call
	end
end)

if v9 then
	script:SetAttribute(state.AttributeName, flag2)
	script:GetAttributeChangedSignal(state.AttributeName):Connect(function()
		local attribute = script:GetAttribute(state.AttributeName)
		if typeof(attribute) ~= "boolean" then
			script:SetAttribute(state.AttributeName, flag2)
			return
		end
		if attribute ~= flag2 then
			if attribute then
				StartFreecam()
				flag2 = true
				return
			end
			StopFreecam()
			flag2 = false
		end
	end)
end

return {}