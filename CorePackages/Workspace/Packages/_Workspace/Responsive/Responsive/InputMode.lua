local UserInputService = game:GetService("UserInputService")

local Responsive = script:FindFirstAncestor("Responsive")
local parent = Responsive.Parent

local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppResponsiveEnginePreferredInput = SharedFlags.FFlagLuaAppResponsiveEnginePreferredInput
local FFlagLuaSupportMicroGamepadPreferredInput = SharedFlags.FFlagLuaSupportMicroGamepadPreferredInput

local enum = {
	Pointer = "Pointer",
	Touch = "Touch",
	Directional = "Directional",
}

local lasts = {
	[Enum.UserInputType.MouseButton1] = enum.Pointer,
	[Enum.UserInputType.MouseButton2] = enum.Pointer,
	[Enum.UserInputType.MouseButton3] = enum.Pointer,
	[Enum.UserInputType.MouseWheel] = enum.Pointer,
	[Enum.UserInputType.MouseMovement] = enum.Pointer,
	[Enum.UserInputType.Keyboard] = enum.Pointer,
	[Enum.UserInputType.TextInput] = enum.Pointer,
	[Enum.UserInputType.Gamepad1] = enum.Directional,
	[Enum.UserInputType.Gamepad2] = enum.Directional,
	[Enum.UserInputType.Gamepad3] = enum.Directional,
	[Enum.UserInputType.Gamepad4] = enum.Directional,
	[Enum.UserInputType.Gamepad5] = enum.Directional,
	[Enum.UserInputType.Gamepad6] = enum.Directional,
	[Enum.UserInputType.Gamepad7] = enum.Directional,
	[Enum.UserInputType.Gamepad8] = enum.Directional,
	[Enum.UserInputType.Touch] = enum.Touch,
	[Enum.UserInputType.None] = enum.Pointer,
}

local signal = Signal.new()
local state = {
	preferred = nil,
	last = nil,
}

local platformSet = {
	[Enum.Platform.XBoxOne] = true,
	[Enum.Platform.XBox360] = true,
	[Enum.Platform.WiiU] = true,
	[Enum.Platform.PS3] = true,
	[Enum.Platform.PS4] = true,
	[Enum.Platform.PS5] = true,
	[Enum.Platform.Ouya] = true,
	[Enum.Platform.AndroidTV] = true,
}

local platformSet2 = {
	[Enum.Platform.IOS] = true,
	[Enum.Platform.Android] = true,
}

local v = if FFlagLuaAppResponsiveEnginePreferredInput
	then {
		[Enum.PreferredInput.Gamepad] = enum.Directional,
		[Enum.PreferredInput.Touch] = enum.Touch,
		[Enum.PreferredInput.KeyboardAndMouse] = enum.Pointer,
	}
	else nil

if FFlagLuaAppResponsiveEnginePreferredInput and FFlagLuaSupportMicroGamepadPreferredInput then
	v[Enum.PreferredInput.MicroGamepad] = enum.Directional
end

function getPreferredInput()
	if FFlagLuaAppResponsiveEnginePreferredInput then
		return v[UserInputService.PreferredInput or Enum.PreferredInput.KeyboardAndMouse] or enum.Pointer
	end
	local platform = UserInputService:GetPlatform()
	local spatial = AppCommonLib.isSpatial()
	local v2 = platformSet[platform] or false
	local v3 = platformSet2[platform] or false

	if spatial then
		return enum.Pointer
	elseif v2 then
		return enum.Directional
	elseif v3 then
		return enum.Touch
	end
	return enum.Pointer
end

function updatePreferredInput()
	local preferredInput = getPreferredInput()
	if preferredInput ~= state.preferred then
		state.preferred = preferredInput
		if state.last == nil then
			state.last = state.preferred
		end
		signal:fire()
	end
end

function updateLastInput()
	local last = lasts[UserInputService:GetLastInputType()]
	if last and last ~= state.last then
		state.last = last
		signal:fire()
	end
end

function init()
	if FFlagLuaAppResponsiveEnginePreferredInput then
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updatePreferredInput)
	end
	UserInputService.GamepadConnected:Connect(updatePreferredInput)
	UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(updatePreferredInput)
	UserInputService:GetPropertyChangedSignal("MouseEnabled"):Connect(updatePreferredInput)
	UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(updatePreferredInput)
	UserInputService:GetPropertyChangedSignal("GamepadEnabled"):Connect(updatePreferredInput)
	AppCommonLib.connectToIsSpatialChanged(updatePreferredInput)
	UserInputService.LastInputTypeChanged:Connect(updateLastInput)
	updateLastInput()
	updatePreferredInput()
end

init()

return {
	Enum = enum,
	preferredInputRules = {
		{ Key = enum.Directional, preferredInput = enum.Directional },
		{ Key = enum.Pointer, preferredInput = enum.Pointer },
		{ Key = enum.Touch, preferredInput = enum.Touch },
	},

	lastInputRules = {
		{ Key = enum.Directional, lastInput = enum.Directional },
		{ Key = enum.Pointer, lastInput = enum.Pointer },
		{ Key = enum.Touch, lastInput = enum.Touch },
	},

	connect = function(self)
		return signal:connect(self)
	end,
	preferred = function()
		return state.preferred
	end,
	last = function()
		return state.last
	end,
}