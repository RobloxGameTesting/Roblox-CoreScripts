local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local CoreGui = game:GetService("CoreGui")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local VRService = game:GetService("VRService")
local Create = require(parent.AppCommonLib).Create
local VRUtil = require(VrCommon.VRUtil)

require(VrCommon.Panel3D)

local defineFastFlag = game:DefineFastFlag("EnableUserInputCFrameLogging", false)
local renderCaptureAlwaysOnTopGui = game:GetEngineFeature("RenderCaptureAlwaysOnTopGui")

local localPlayer = Players.LocalPlayer
while not localPlayer do
	Players.Changed:wait()
	localPlayer = Players.LocalPlayer
end

local function fromLinearRGB(data): Color3 -- 3 equivalent calls inferred from this helper
	return Color3.new(data.r ^ 2.2, data.g ^ 2.2, data.b ^ 2.2)
end

local function addPartsToGame(...)
	local args = { ... }
	local coreEffectFolder = GuiService.CoreEffectFolder

	if coreEffectFolder then
		for _, arg in pairs(args) do
			arg.Parent = coreEffectFolder
			arg.CanTouch = false
			arg.CanCollide = false
			arg.CanQuery = false
		end
	else
		coroutine.wrap(function()
			while GuiService.Changed:wait() ~= "CoreEffectFolder" and GuiService.CoreEffectFolder == nil do
			end

			for _, arg in pairs(args) do
				arg.Parent = coreEffectFolder
				arg.CanTouch = false
				arg.CanCollide = false
				arg.CanQuery = false
			end
		end)()
	end
end
local function removePartsFromGame(...)
	local args = { ... }
	for _, arg in pairs(args) do
		arg.Parent = nil
	end
end

local function getLocalHumanoid()
	local character = localPlayer.Character
	if not character then
		return
	end

	for _, humanoid in pairs(character:GetChildren()) do
		if humanoid:IsA("Humanoid") then
			return humanoid
		end
	end
end

local function applyExpCurve(value: number, exp) -- 2 equivalent calls inferred from this helper
	local v = value ^ exp
	if v ~= v then
		v = math.abs(value) ^ exp
	end
	return v
end

local mode = {
	Disabled = 0,
	Pointer = 1,
	Navigation = 2,
	Hidden = 3,
	DualPointer = 4,
}

local _ = {
	Right = 0,
	Left = 1,
}

local v = {
	MODE_ENABLED = true,

	ARC_COLOR_GOOD = fromLinearRGB(Color3.fromRGB(0, 162, 255)), -- inferred equivalent call
	ARC_COLOR_BAD = fromLinearRGB(Color3.fromRGB(253, 68, 72)), -- inferred equivalent call
	ARC_THICKNESS = 0.0125,
	PLOP_GOOD = "rbxasset://textures/ui/VR/VRPointerDiscBlue.png",
	PLOP_BAD = "rbxasset://textures/ui/VR/VRPointerDiscRed.png",

	PLOP_BALL_COLOR_GOOD = BrickColor.new("Bright green"),
	PLOP_BALL_COLOR_BAD = BrickColor.new("Bright red"),
	PLOP_BALL_SIZE = 0.5,
	PLOP_SIZE = 2,
	PLOP_PULSE_MIN_SIZE = 0,
	PLOP_PULSE_MAX_SIZE = 2,
	MAX_VALID_DISTANCE = 100,
	BUTTON_DOWN_THRESHOLD = 0.95,
	BUTTON_UP_THRESHOLD = 0.5,
	MIN_VELOCITY = 10,
	RANGE_T_EXP = 2,
	G = 10,
	PULSE_DURATION = 0.8,
	PULSE_PERIOD = 1,
	PULSE_EXP = 2,
	PULSE_SIZE_0 = 0.25,
	PULSE_SIZE_1 = 2,
	BALL_WAVE_PERIOD = 2,
	BALL_WAVE_AMPLITUDE = 0.5,
	BALL_WAVE_START = 0.25,
	BALL_WAVE_EXP = 0.8,
	FLOOR_OFFSET = 4.5,
	FADE_OUT_DURATION = 0.125,
	FADE_IN_DURATION = 0.125,
	TRANSITION_DURATION = 0.25,
}

local v2 = {
	MODE_ENABLED = true,

	ARC_COLOR_GOOD = v.ARC_COLOR_GOOD,
	ARC_COLOR_BAD = v.ARC_COLOR_BAD,
	ARC_COLOR_HIT = fromLinearRGB(Color3.fromRGB(0, 255, 162)), -- inferred equivalent call
	ARC_THICKNESS = 0.01,
	MAX_DISTANCE = 50,
	G = 0,
	SWITCH_AIM_THRESHOLD = math.rad(15),
	TRANSITION_DURATION = 0.075,
}

local vector2 = Vector2.new(0, 0)
local vector2_2 = Vector2.new(1, 1)

local LaserPointer = {}
LaserPointer.__index = LaserPointer
LaserPointer.Mode = mode

function LaserPointer.new(_)
	local self = setmetatable({}, LaserPointer)

	self.laserMaxDistance = VRService.LaserDistance
	self.laserHand = 0

	self.inputUserCFrame = Enum.UserCFrame.RightHand
	self.equippedTool = false

	self.lastLaserModeHit = tick()

	self.guiMenuIsOpen = false
	self.externalForcePointer = false
	self.forceDotActive = true

	self.navHitPoint = Vector3.zero
	self.navHitNormal = Vector3.yAxis
	self.navHitPart = nil

	self.navigationIsValid = false
	self.lastNavigationValidityChangeTime = tick()
	self.plopBallBounceStart = tick()

	self.buttonPressStart = 0
	self.showPlopBallOnPointer = false

	self.parabola = Create("ParabolaAdornment")({
		Name = "LaserPointerParabola",
		Parent = CoreGui,
		A = -1,
		B = 2,
		C = 0,
		Color3 = nil,
		Thickness = v.ARC_THICKNESS,
		Visible = false,
	})

	self.originPart = Create("Part")({
		Name = "LaserPointerOrigin",
		Anchored = true,
		CanCollide = false,
		TopSurface = Enum.SurfaceType.SmoothNoOutlines,
		BottomSurface = Enum.SurfaceType.SmoothNoOutlines,
		Material = Enum.Material.SmoothPlastic,
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
	})
	self.parabola.Adornee = self.originPart

	self.parabolaOffhand = Create("ParabolaAdornment")({
		Name = "LaserPointerparabolaOffhand",
		Parent = CoreGui,
		A = 0,
		B = 1e-6,
		C = 0,
		Color3 = Color3.new(1, 1, 1),
		Transparency = 0.5,
		Thickness = v.ARC_THICKNESS,
		Visible = false,
	})

	self.originPartOffhand = Create("Part")({
		Name = "LaserPointerOriginOffhand",
		Anchored = true,
		CanCollide = false,
		TopSurface = Enum.SurfaceType.SmoothNoOutlines,
		BottomSurface = Enum.SurfaceType.SmoothNoOutlines,
		Material = Enum.Material.SmoothPlastic,
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
	})
	self.parabolaOffhand.Adornee = self.originPartOffhand

	self.plopPart = Create("Part")({
		Name = "LaserPointerTeleportPlop",
		Anchored = true,
		CanCollide = false,
		Size = Vector3.new(0.2, 0.2, 0.2),
		Transparency = 1,
	})
	self.plopBall = Create("Part")({
		Name = "LaserPointerTeleportPlopBall",
		Anchored = true,
		CanCollide = false,
		TopSurface = Enum.SurfaceType.SmoothNoOutlines,
		BottomSurface = Enum.SurfaceType.SmoothNoOutlines,
		Material = Enum.Material.Neon,
		BrickColor = v.PLOP_BALL_COLOR_GOOD,
		Shape = Enum.PartType.Ball,
		Size = Vector3.one * v.PLOP_BALL_SIZE,
	})
	self.plopAdorn = Create("ImageHandleAdornment")({
		Name = "LaserPointerTeleportPlopAdorn",
		Parent = self.plopPart,
		Adornee = self.plopPart,
		Size = vector2_2 * v.PLOP_SIZE,
		Image = v.PLOP_GOOD,
	})
	self.plopAdornPulse = Create("ImageHandleAdornment")({
		Name = "LaserPointerTeleportPlopAdornPulse",
		Parent = self.plopPart,
		Adornee = self.plopPart,
		Size = vector2,
		Image = v.PLOP_GOOD,
		Transparency = 0.5,
	})

	self.cursorPart = Create("Part")({
		Name = "Cursor",
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		Anchored = true,
		Transparency = 1,
	})
	self.cursorSurfaceGui = Create("SurfaceGui")({
		Name = "CursorSurfaceGui",
		Active = false,
		AlwaysOnTop = true,
		Enabled = false,
		ZOffset = 10,
		Adornee = if renderCaptureAlwaysOnTopGui then self.cursorPart else nil,
		Parent = if renderCaptureAlwaysOnTopGui then CoreGui else self.cursorPart,
	})
	self.cursorImage = Create("ImageLabel")({
		Image = "rbxasset://textures/Cursors/Gamepad/Pointer.png",
		ImageColor3 = Color3.new(0, 1, 0),
		BackgroundTransparency = 1,
		Parent = self.cursorSurfaceGui,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(1, 0, 1, 0),
	})

	self.connections = {}
	table.insert(
		self.connections,
		VRService:GetPropertyChangedSignal("LaserPointer"):Connect(function()
			self:onModeChanged()
		end)
	)

	self:onModeChanged()

	GuiService.MenuOpened:connect(function()
		self.guiMenuIsOpen = true
	end)
	GuiService.MenuClosed:connect(function()
		self.guiMenuIsOpen = false
	end)

	self.inputUserCFrame = VRService.GuiInputUserCFrame
	VRService.Changed:connect(function(kind)
		if kind == "GuiInputUserCFrame" then
			self.inputUserCFrame = VRService.GuiInputUserCFrame
		elseif kind == "PointerHitCFrame" or kind == "DidPointerHit" then
			self:cursorInputsChanged()
		elseif kind == "VRSessionState" and VRService.VRSessionState == Enum.VRSessionState.Focused then
			self:updateInputUserCFrame()
		end
	end)

	VRService.LaserPointerTriggered:connect(function(input)
		if game:GetEngineFeature("ImprovedTriggerFire") and input.UserInputState ~= Enum.UserInputState.End then
			return
		end

		if
			(
				input.KeyCode == Enum.KeyCode.ButtonR1
				or input.KeyCode == Enum.KeyCode.ButtonR2
				or input.KeyCode == Enum.KeyCode.ButtonR3
				or input.KeyCode == Enum.KeyCode.ButtonA
				or input.KeyCode == Enum.KeyCode.ButtonB
			)
			and self.laserHand ~= 0
		then
			self.laserHand = 0
			self:updateInputUserCFrame()
		elseif
			(
				input.KeyCode == Enum.KeyCode.ButtonL1
				or input.KeyCode == Enum.KeyCode.ButtonL2
				or input.KeyCode == Enum.KeyCode.ButtonL3
				or input.KeyCode == Enum.KeyCode.ButtonX
				or input.KeyCode == Enum.KeyCode.ButtonY
			)
			and self.laserHand ~= 1
		then
			self.laserHand = 1
			self:updateInputUserCFrame()
		end
	end)

	VRService.UserCFrameEnabled:Connect(function(_, _)
		self:updateInputUserCFrame()
	end)

	self:updateInputUserCFrame()

	return self
end

function LaserPointer.hasAnyHandController()
	return VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand)
		or VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand)
end

function LaserPointer.getModeName(p)
	for k, v in pairs(mode) do
		if p == v then
			return k
		end
	end

	return "unknown"
end

function LaserPointer:updateInputUserCFrame()
	local guiInputUserCFrame
	if defineFastFlag then
		guiInputUserCFrame = VRService.GuiInputUserCFrame
	end
	if VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand) and self.laserHand == 0 then
		VRService.GuiInputUserCFrame = Enum.UserCFrame.RightHand
	elseif VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand) and self.laserHand == 1 then
		VRService.GuiInputUserCFrame = Enum.UserCFrame.LeftHand
	elseif VRService:GetUserCFrameEnabled(Enum.UserCFrame.RightHand) then
		VRService.GuiInputUserCFrame = Enum.UserCFrame.RightHand
	elseif VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand) then
		VRService.GuiInputUserCFrame = Enum.UserCFrame.LeftHand
	else
		VRService.GuiInputUserCFrame = Enum.UserCFrame.Head
	end
	if defineFastFlag and guiInputUserCFrame ~= VRService.GuiInputUserCFrame then
		print("Updated GuiInputUserCFrame is: " .. tostring(VRService.GuiInputUserCFrame))
	end
end

function LaserPointer:onModeChanged(_)
	self:updateInputUserCFrame()

	if VRService.LaserPointer == Enum.VRLaserPointerMode.Disabled then
		addPartsToGame(self.originPart, self.cursorPart)
		removePartsFromGame(self.plopPart, self.plopBall, self.originPartOffhand)
		self.forceDotActive = true
		self.parabola.Visible = false
		self.parabolaOffhand.Visible = false
		self:setNavigationActionEnabled(false)
	elseif VRService.LaserPointer == Enum.VRLaserPointerMode.Pointer then
		addPartsToGame(self.originPart, self.cursorPart)
		removePartsFromGame(self.plopPart, self.plopBall, self.originPartOffhand)
		self.parabola.Visible = true
		self.parabolaOffhand.Visible = false
		self:setNavigationActionEnabled(false)
		self.forceDotActive = false
	elseif VRService.LaserPointer == Enum.VRLaserPointerMode.DualPointer then
		addPartsToGame(self.originPart, self.originPartOffhand, self.cursorPart)
		removePartsFromGame(self.plopPart, self.plopBall)
		self.parabola.Visible = true
		self.parabolaOffhand.Visible = true
		self:setNavigationActionEnabled(false)
		self.forceDotActive = false
	end
end

function LaserPointer:setMode(mode2)
	if mode2 == mode.Disabled or mode2 == mode.Hidden then
		VRService.LaserPointer = Enum.VRLaserPointerMode.Disabled
	elseif mode2 == mode.Pointer or mode2 == mode.Navigation then
		VRService.LaserPointer = Enum.VRLaserPointerMode.Pointer
	elseif mode2 == mode.DualPointer then
		VRService.LaserPointer = Enum.VRLaserPointerMode.DualPointer
	end
end

function LaserPointer:setEnableAmbidexterousPointer(_) end

function LaserPointer:calculateLaunchVelocity(p, p2, p3)
	return -(math.sqrt(p / 0.7071067811865476) * p2)
		/ math.sqrt(2 * p3 * 0.7071067811865476 + 2 * p2 * 0.7071067811865476)
end

function LaserPointer:isHeadMounted(): boolean
	return VRService.GuiInputUserCFrame == Enum.UserCFrame.Head
end

function LaserPointer:shouldForcePointer()
	return self.externalForcePointer or self.guiMenuIsOpen
end

function LaserPointer:setForcePointer(externalForcePointer)
	self.externalForcePointer = externalForcePointer
end

function LaserPointer:getNavigationOrigin()
	local localHumanoid = getLocalHumanoid()
	if not localHumanoid then
		return
	end

	local torso = localHumanoid.Torso
	if not torso then
		return
	end

	local hipHeight = localHumanoid.HipHeight
	if localHumanoid.RigType == Enum.HumanoidRigType.R6 then
		hipHeight = 2
	end
	local halfY = torso.Size.Y / 2
	return torso.Position + Vector3.new(0, -halfY - hipHeight, 0)
end

function LaserPointer:horzDistanceFromCharacter(p)
	local character = localPlayer.Character
	if not character then
		return math.huge
	end
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return math.huge
	end

	return ((humanoidRootPart:GetRenderCFrame().p - p) * Vector3.new(1, 0, 1)).magnitude
end

function LaserPointer:onNavigateAction(_, userInputState, _)
	if userInputState == Enum.UserInputState.Begin then
		VRService:RequestNavigation(
			CFrame.new(self.navHitPoint, self.navHitPoint + self.navHitNormal) * CFrame.Angles(math.rad(90), 0, 0),
			self.inputUserCFrame
		)
	end
end

function LaserPointer:setNavigationActionEnabled(navigationActionEnabled)
	if navigationActionEnabled then
		ContextActionService:BindCoreAction(
			"LaserPointerNavigate",
			function(...)
				self:onNavigateAction(...)
			end,
			false,
			Enum.KeyCode.ButtonA
		)
	else
		ContextActionService:UnbindCoreAction("LaserPointerNavigate")
	end
end

function LaserPointer:setArcLaunchParams(angle, p, value, p2)
	local v = math.cos(angle) * p
	local product = math.sin(angle) * p

	if v == 0 then
		v = 1e-6
	end

	self.parabola.A = -(0.5 * value) * (1 / v ^ 2)
	self.parabola.B = product / v
	self.parabola.C = 0
	self.parabola.Range = p2 * 1.5
end

function LaserPointer:renderAsParabola(p: Vector3, dt)
	local product = dt * Vector3.new(1, 0, 1)
	self.originPart.CFrame = CFrame.new(p, p + product) * CFrame.Angles(0, math.rad(90), 0)
end

function LaserPointer:renderAsLaser(p: Vector3, p2: Vector3)
	self.originPart.CFrame = CFrame.new(p, p2) * CFrame.Angles(0, math.rad(90), 0)
	self.parabola.A = 0
	self.parabola.B = 1e-6
	self.parabola.C = 0
	self.parabola.Range = (p2 - p).magnitude
end

function LaserPointer:renderOffhandLaser(p: Vector3, p2: Vector3)
	self.originPartOffhand.CFrame = CFrame.new(p, p2) * CFrame.Angles(0, math.rad(90), 0)
	self.parabolaOffhand.Range = (p2 - p).magnitude
end

function LaserPointer:canNavigateTo(navHitPart, _, navHitNormal): boolean
	local character = localPlayer.Character
	if not character then
		return false
	end
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		return false
	end

	if not navHitPart then
		return false
	end

	if navHitNormal.Y < -1e-6 then
		return false
	end

	return true
end

function LaserPointer:checkHeadMountedMode(instance)
	if self:shouldForcePointer() then
		self:setMode(mode.Pointer)
		return
	end

	local coreGuiFolder = GuiService.CoreGuiFolder
	if instance and instance:IsDescendantOf(coreGuiFolder) then
		self:setMode(mode.Pointer)
	else
		self:setMode(mode.Navigation)
	end
end

function LaserPointer:setNavigationValidState(navigationIsValid)
	if navigationIsValid == self.navigationIsValid then
		return
	end
	self.navigationIsValid = navigationIsValid
	self.lastNavigationValidityChangeTime = tick()

	if navigationIsValid then
		self.plopBallBounceStart = tick()
		self.parabola.Color3 = v.ARC_COLOR_GOOD
		self.plopAdorn.Visible = true
		self.plopAdorn.Image = v.PLOP_GOOD
		self.plopAdornPulse.Visible = true
		self.plopAdornPulse.Image = v.PLOP_GOOD
		self.plopBall.BrickColor = v.PLOP_BALL_COLOR_GOOD
	else
		self.parabola.Color3 = v.ARC_COLOR_BAD
		self.plopAdorn.Visible = false
		self.plopAdorn.Image = v.PLOP_BAD
		self.plopAdornPulse.Visible = false
		self.plopAdornPulse.Image = v.PLOP_BAD
		self.plopBall.BrickColor = v.PLOP_BALL_COLOR_BAD
	end
end

function LaserPointer:updateNavPlop(navHitPoint, navHitNormal)
	local elapsed = tick() - self.plopBallBounceStart

	local cframe = CFrame.new(navHitPoint, navHitPoint + navHitNormal)

	local v3 = 0
	if self.navigationIsValid then
		local result = applyExpCurve(math.sin(elapsed * 2 * math.pi / v.BALL_WAVE_PERIOD), v.BALL_WAVE_EXP) -- inferred equivalent call
		v3 = v.BALL_WAVE_START + result * v.BALL_WAVE_AMPLITUDE
	end

	self.plopPart.CFrame = cframe
	self.plopBall.CFrame = cframe * CFrame.new(0, 0, -v3)

	local remainder = elapsed % v.PULSE_PERIOD
	if remainder > 0 then
		local ratio = remainder / v.PULSE_DURATION
		if ratio < 1 then
			self.plopAdornPulse.Visible = true
			self.plopAdornPulse.Size = vector2_2
				* (v.PULSE_SIZE_0 + applyExpCurve(ratio, v.PULSE_EXP) * (v.PULSE_SIZE_1 - v.PULSE_SIZE_0)) -- inferred equivalent call

			self.plopAdornPulse.Transparency = 0.5 + ratio * 0.5
		else
			self.plopAdornPulse.Visible = false
			self.plopAdornPulse.Size = vector2
			self.pulseStartTime = tick() + v.PULSE_PERIOD
		end
	end
end

function LaserPointer:updateNavigationMode(navHitPoint, navHitNormal, navHitPart)
	self.navHitPoint = navHitPoint
	self.navHitNormal = navHitNormal
	self.navHitPart = navHitPart

	self:updateNavPlop(navHitPoint, navHitNormal)
	self:setNavigationValidState(self:canNavigateTo(self.navHitPart, self.navHitPoint, self.navHitNormal))
end

function LaserPointer:showHitBallOnLaserPointer(input)
	if input then
		if not self.showPlopBallOnPointer then
			self.showPlopBallOnPointer = true
			addPartsToGame(self.plopBall)
		end
	elseif self.showPlopBallOnPointer then
		removePartsFromGame(self.plopBall)
		self.showPlopBallOnPointer = false
	end
end

function LaserPointer:cursorInputsChanged()
	local didPointerHit = VRService.DidPointerHit
	self.cursorSurfaceGui.Enabled = didPointerHit
	if didPointerHit then
		local pointerHitCFrame = VRService.PointerHitCFrame

		local distance = (
			VRUtil.GetUserCFrameWorldSpace(Enum.UserCFrame.Head).Position
			- pointerHitCFrame.Position
		).magnitude

		local v = 1
		local scaledDistance = distance * 0.01
		if scaledDistance < 0.05 then
			v = scaledDistance / 0.05
			scaledDistance = 0.05
		end
		self.cursorPart.Size = Vector3.new(scaledDistance, scaledDistance, scaledDistance)
		local cframe = CFrame.new(0, 0, scaledDistance * 0.5)
		self.cursorPart.CFrame = pointerHitCFrame * cframe
		self.cursorImage.Size = UDim2.new(v, 0, v, 0)
	end
end

function LaserPointer:updateCursor_DEPRECATED()
	if VRService.DidPointerHit then
		local pointerHitCFrame = VRService.PointerHitCFrame
		local userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(self.inputUserCFrame)

		if self:isHeadMounted() then
			userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(Enum.UserCFrame.Head)
		end

		local p, lookVector = userCFrameWorldSpace.p, userCFrameWorldSpace.lookVector

		local position = pointerHitCFrame.Position
		local lookVector2 = pointerHitCFrame.lookVector
		local dot = lookVector2:Dot(lookVector)
		if math.abs(dot) > 0.001 then
			local ratio = (position - p):Dot(lookVector2) / dot
			local sum = p + ratio * lookVector
			pointerHitCFrame = pointerHitCFrame.Rotation + sum
		end

		local distance = (workspace.CurrentCamera.CFrame.Position - pointerHitCFrame.Position).magnitude

		local v = 1
		local scaledDistance = distance * 0.01
		if scaledDistance < 0.05 then
			v = scaledDistance / 0.05
			scaledDistance = 0.05
		end
		self.cursorPart.Size = Vector3.new(scaledDistance, scaledDistance, scaledDistance)
		local cframe = CFrame.new(0, 0, scaledDistance * 0.5)
		self.cursorPart.CFrame = pointerHitCFrame * cframe
		self.cursorImage.Size = UDim2.new(v, 0, v, 0)
	end
	self.cursorSurfaceGui.Enabled = VRService.DidPointerHit
end

function LaserPointer:disableComponent()
	removePartsFromGame(
		self.parabola,
		self.parabolaOffhand,
		self.originPart,
		self.originPartOffhand,
		self.plopPart,
		self.plopBall,
		self.cursorPart
	)
	if renderCaptureAlwaysOnTopGui then
		removePartsFromGame(self.cursorSurfaceGui)
	end
	self:setNavigationActionEnabled(false)
	for _, connection in pairs(self.connections) do
		connection:Disconnect()
	end
	self.connections = {}
end

function LaserPointer:update(_)
	if VRService.LaserPointer == Enum.VRLaserPointerMode.Disabled then
		return
	end

	self.parabola.Thickness = v2.ARC_THICKNESS * workspace.CurrentCamera.HeadScale
	self.parabolaOffhand.Thickness = v2.ARC_THICKNESS * workspace.CurrentCamera.HeadScale

	if localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Tool") then
		self.parabola.Color3 = v2.ARC_COLOR_BAD
	else
		self.parabola.Color3 = VRService.DidPointerHit and v2.ARC_COLOR_HIT or v2.ARC_COLOR_GOOD
	end

	local userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(self.inputUserCFrame)
	local p, lookVector = userCFrameWorldSpace.p, userCFrameWorldSpace.lookVector

	local v
	if VRService.DidPointerHit then
		v = p + lookVector * (VRService.PointerHitCFrame.Position - p).magnitude
	else
		v = p + lookVector * self.laserMaxDistance
	end

	if self:isHeadMounted() then
		self.parabola.Visible = false
	else
		self.parabola.Visible = true
		self:renderAsLaser(p, v)
	end

	if VRService.LaserPointer == Enum.VRLaserPointerMode.DualPointer then
		if self:isHeadMounted() then
			self.parabolaOffhand.Visible = false
		else
			self.parabolaOffhand.Visible = true
			local hand
			if self.inputUserCFrame == Enum.UserCFrame.RightHand then
				hand = Enum.UserCFrame.LeftHand
			else
				hand = Enum.UserCFrame.RightHand
			end
			local userCFrameWorldSpace2 = VRUtil.GetUserCFrameWorldSpace(hand)
			local p2, lookVector2 = userCFrameWorldSpace2.p, userCFrameWorldSpace2.lookVector
			local sum = p2 + lookVector2 * 3
			self:renderOffhandLaser(p2, sum)
		end
	end
end

return LaserPointer