local Players = game:GetService("Players")

local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local Signal = require(MomentsCommon.Utils.Signal)

local LocalPlayer = Players.LocalPlayer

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

function getHardwareSafeAreaInsets()
	local absolutePosition = fullscreenTestGui.AbsolutePosition
	local absolutePosition2 = deviceTestGui.AbsolutePosition

	local offset = absolutePosition2 - absolutePosition
	local offset2 = absolutePosition + fullscreenTestGui.AbsoluteSize - (absolutePosition2 + deviceTestGui.AbsoluteSize)

	return {
		left = math.round(offset.X),
		top = math.round(offset.Y),
		right = math.round(offset2.X),
		bottom = math.round(offset2.Y),
	}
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
		fullscreenTestGui.Parent = LocalPlayer.PlayerGui
		fullscreenTestGui.ScreenInsets = Enum.ScreenInsets.None
		fullscreenTestGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(handleSizeChange)
		fullscreenTestGui:GetPropertyChangedSignal("AbsolutePosition"):Connect(handleSizeChange)
	end

	if not deviceTestGui then
		deviceTestGui = Instance.new("ScreenGui")
		deviceTestGui.Name = "_DeviceTestGui"
		deviceTestGui.Parent = LocalPlayer.PlayerGui
		deviceTestGui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		deviceTestGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(handleSizeChange)
		deviceTestGui:GetPropertyChangedSignal("AbsolutePosition"):Connect(handleSizeChange)
	end

	handleSizeChange()
	done = true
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
function HardwareSafeAreaInsets.fullscreenGui()
	init()
	return fullscreenTestGui
end

return HardwareSafeAreaInsets