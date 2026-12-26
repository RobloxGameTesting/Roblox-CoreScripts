local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local parent = script.Parent
local parent2 = parent.Parent

local AppCommonLib = require(parent2.AppCommonLib)

local Signal = AppCommonLib.Signal

local set = {
	[Enum.Platform.XBoxOne] = true,
	[Enum.Platform.XBox360] = true,
	[Enum.Platform.WiiU] = true,
	[Enum.Platform.PS3] = true,
	[Enum.Platform.PS4] = true,
	[Enum.Platform.PS5] = true,
	[Enum.Platform.Ouya] = true,
	[Enum.Platform.AndroidTV] = true,
}

local done = false
local signal = Signal.new()
local fullscreenTestGui
local deviceTestGui
local v = {
	left = 0,
	top = 0,
	right = 0,
	bottom = 0,
}

function diffInsets(hardwareSafeAreaInsets, p): boolean
	return hardwareSafeAreaInsets.top ~= p.top
		or hardwareSafeAreaInsets.bottom ~= p.bottom
		or hardwareSafeAreaInsets.left ~= p.left
		or hardwareSafeAreaInsets.right ~= p.right
end

local thread
function handleSizeChange()
	local hardwareSafeAreaInsets = getHardwareSafeAreaInsets()
	if diffInsets(hardwareSafeAreaInsets, v) then
		v = hardwareSafeAreaInsets
		if thread then
			task.cancel(thread)
		end
		thread = task.defer(function()
			thread = nil
			signal:fire(hardwareSafeAreaInsets)
		end)
	end
end

function init()
	if done then
		return
	end

	if not fullscreenTestGui then
		fullscreenTestGui = Instance.new("ScreenGui")
		fullscreenTestGui.Name = "_FullscreenTestGui"
		fullscreenTestGui.Parent = CoreGui
		fullscreenTestGui.ScreenInsets = Enum.ScreenInsets.None
		fullscreenTestGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(handleSizeChange)
		fullscreenTestGui:GetPropertyChangedSignal("AbsolutePosition"):Connect(handleSizeChange)
	end

	if not deviceTestGui then
		deviceTestGui = Instance.new("ScreenGui")
		deviceTestGui.Name = "_DeviceTestGui"
		deviceTestGui.Parent = CoreGui
		deviceTestGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		deviceTestGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(handleSizeChange)
		deviceTestGui:GetPropertyChangedSignal("AbsolutePosition"):Connect(handleSizeChange)
	end

	handleSizeChange()
	done = true
end

function getHardwareSafeAreaInsets()
	local absolutePosition = fullscreenTestGui.AbsolutePosition
	local absoluteSize = fullscreenTestGui.AbsoluteSize
	local absolutePosition2 = deviceTestGui.AbsolutePosition

	local offset = absolutePosition2 - absolutePosition
	local offset2 = absolutePosition + fullscreenTestGui.AbsoluteSize - (absolutePosition2 + deviceTestGui.AbsoluteSize)

	if set[UserInputService:GetPlatform()] then
		local scaledAbsoluteSize = absoluteSize * 0.05
		offset += scaledAbsoluteSize
		offset2 += scaledAbsoluteSize
	end

	return {
		left = math.round(offset.X),
		top = math.round(offset.Y),
		right = math.round(offset2.X),
		bottom = math.round(offset2.Y),
	}
end

local HardwareSafeAreaInsets = {}

function HardwareSafeAreaInsets:connect(p)
	init()
	return signal:connect(p)
end
function HardwareSafeAreaInsets.deviceInsets()
	init()
	return v
end
HardwareSafeAreaInsets.diffInsets = diffInsets
function HardwareSafeAreaInsets.hasExtraPlatformInset(): boolean
	return false
end
function HardwareSafeAreaInsets.fullscreenGui()
	init()
	return fullscreenTestGui
end

return HardwareSafeAreaInsets