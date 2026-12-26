local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local VideoCaptureService = game:GetService("VideoCaptureService")
local FaceAnimatorService = game:GetService("FaceAnimatorService")

local Roact = require(CorePackages.Packages.Roact)
local ReactUtils = require(CorePackages.Packages.ReactUtils)
local t = require(CorePackages.Packages.t)

local EventConnection = ReactUtils.EventConnection

local Modules = CoreGui.RobloxGui.Modules
local default = require(Modules.VoiceChat.VoiceChatServiceManager).default
local getCamMicPermissions = require(Modules.Settings.getCamMicPermissions)

local FlashingDot = Roact.PureComponent:extend("FlashingDot")

local function lerpNum(a: number, b: number, t: number): number
	return a + (b - a) * t
end

FlashingDot.validateProps = t.strictInterface({})

function FlashingDot:init()
	self:setState({
		Visible = false,
		isUsingMic = false,
		hasMicPermissions = false,
		hasCameraPermissions = false,
	})

	self.prevTime = math.rad(90)
	self.prevSinTime = 1
	self.transparencyBinding, self.updateTransparencyBinding = Roact.createBinding(0)

	function self.checkNewVisibility()
		local isUsingMic = self.state.hasMicPermissions and default.localMuted ~= nil and not default.localMuted

		local active = self.state.hasCameraPermissions
			and FaceAnimatorService.VideoAnimationEnabled
			and VideoCaptureService.Active
		local visible = isUsingMic or active

		if self.state.Visible ~= visible then
			self:setState({
				Visible = visible,
				isUsingMic = isUsingMic,
			})
		end
	end

	function self.animationConnection(x)
		local prevTime = self.prevTime + x
		local prevSinTime = math.sin(prevTime * 3)

		local prevSinTime2 = math.abs(self.prevSinTime)
		self.updateTransparencyBinding(prevSinTime2 * -0.5 + 0.5)
		self.prevTime = prevTime
		self.prevSinTime = prevSinTime
	end
end

function FlashingDot:didMount()
	self.isMounted = true
	local function fn(p)
		if not self.isMounted then
			return
		end

		self:setState({
			hasCameraPermissions = p.hasCameraPermissions,
			hasMicPermissions = p.hasMicPermissions,
		})
	end
	getCamMicPermissions(fn, nil, nil, "FlashingDot.didMount")
	self.checkNewVisibility()
end

function FlashingDot:didUpdate(p, _)
	if
		self.state.hasMicPermissions ~= p.hasMicPermissions
		or self.state.hasCameraPermissions ~= p.hasCameraPermissions
	then
		self.checkNewVisibility()
	end
end

function FlashingDot:render()
	local udim = UDim2.fromOffset(4, 4)

	return Roact.createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -4, 0, 3),
		Size = UDim2.fromOffset(4, 4),
		ZIndex = 2,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Visible = self.state.Visible,
	}, {
		FlashingDot = Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Size = udim,
			Image = "rbxasset://textures/AnimationEditor/FaceCaptureUI/FlashingDot.png",
			ImageTransparency = self.transparencyBinding,
			LayoutOrder = 2,
		}),
		MuteChangedEvent = Roact.createElement(EventConnection, {
			event = default.muteChanged.Event,
			callback = self.checkNewVisibility,
		}),
		CameraChangedEvent = Roact.createElement(EventConnection, {
			event = FaceAnimatorService:GetPropertyChangedSignal("VideoAnimationEnabled"),
			callback = self.checkNewVisibility,
		}),
		AnimationConnection = if self.state.Visible
			then Roact.createElement(EventConnection, {
				event = RunService.RenderStepped,
				callback = self.animationConnection,
			})
			else nil,
	})
end

function FlashingDot:willUnmount()
	self.isMounted = false
end

return FlashingDot