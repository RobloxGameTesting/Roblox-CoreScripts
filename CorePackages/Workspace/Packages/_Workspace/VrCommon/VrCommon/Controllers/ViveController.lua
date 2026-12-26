local VRService = game:GetService("VRService")
local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local Create = require(parent.AppCommonLib).Create

local v = {
	Body = {
		size = Vector3.new(0.391, 0.277, 0.731),
		meshId = "rbxassetid://433286977",
		textureId = "rbxassetid://433287000",
		offset = CFrame.new(0, -0.115, 0.213),
	},
	RightGrip = {
		meshId = "rbxassetid://433290663",
		textureId = "rbxassetid://433290688",
		offset = CFrame.new(0.057, -0.047, 0.29),
		moveOffset = CFrame.new(-0.005, 0, 0),
	},
	LeftGrip = {
		meshId = "rbxassetid://433289821",
		textureId = "rbxassetid://433289832",
		offset = CFrame.new(-0.057, -0.047, 0.29),
		moveOffset = CFrame.new(0.005, 0, 0),
	},
	SystemButton = {
		meshId = "rbxassetid://433291265",
		textureId = "rbxassetid://433291278",
		offset = CFrame.new(0, 0.005, 0.294),
		moveOffset = CFrame.new(-Vector3.new(0, 0.000997421, 0.00007177444)),
	},
	MenuButton = {
		meshId = "rbxassetid://433288124",
		textureId = "rbxassetid://433288134",
		offset = CFrame.new(0, 0.016, 0.068),
		moveOffset = CFrame.new(Vector3.new(-0, -0.0009998778, 0.00001563049)),
	},
	Trackpad = {
		meshId = "rbxassetid://433288821",
		textureId = "rbxassetid://433288836",
		offset = CFrame.new(0, 0, 0.163),
		moveOffset = CFrame.new(-Vector3.new(0, 0.0009935069, 0.00011377229)),
	},
	Trigger = {
		meshId = "rbxassetid://433288767",
		textureId = "rbxassetid://433288775",
		offset = CFrame.new(0, -0.093, 0.163),
	},
	LED = {
		meshId = "rbxassetid://433293218",
		textureId = "rbxassetid://433293231",
		offset = CFrame.new(0, 0.007, 0.32),
	},
	ButtonA = {
		meshId = "rbxassetid://922444331",
		textureId = "rbxasset://textures/ui/VR/ButtonA.png",
		offset = CFrame.new(-0, 0.0115499999, 0.197307006) * CFrame.Angles(0, math.pi, 0),
		moveOffset = CFrame.new(0, -0.005, 0),
	},
	ButtonB = {
		meshId = "rbxassetid://922454202",
		textureId = "rbxasset://textures/ui/VR/ButtonB.png",
		offset = CFrame.new(0.0391042456, 0.0154935224, 0.161779419) * CFrame.Angles(0, math.pi, 0),
		moveOffset = CFrame.new(0, -0.005, 0),
	},
	ButtonX = {
		meshId = "rbxassetid://922453111",
		textureId = "rbxasset://textures/ui/VR/ButtonX.png",
		offset = CFrame.new(-0.0390719995, 0.0154770007, 0.161733001) * CFrame.Angles(0, math.pi, 0),
		moveOffset = CFrame.new(0, -0.005, 0),
	},
	ButtonY = {
		meshId = "rbxassetid://922455502",
		textureId = "rbxasset://textures/ui/VR/ButtonY.png",
		offset = CFrame.new(0, 0.0197229274, 0.126810834) * CFrame.Angles(0, math.pi, 0),
		moveOffset = CFrame.new(0, -0.005, 0),
	},
}

local keys = {
	[Enum.KeyCode.ButtonL1] = "LeftGrip",
	[Enum.KeyCode.ButtonL2] = "Trigger",
	[Enum.KeyCode.ButtonL3] = "Trackpad",
	[Enum.KeyCode.ButtonR1] = "RightGrip",
	[Enum.KeyCode.ButtonR2] = "Trigger",
	[Enum.KeyCode.ButtonR3] = "Trackpad",
	[Enum.KeyCode.Thumbstick1] = "Trackpad",
	[Enum.KeyCode.Thumbstick2] = "Trackpad",
	[Enum.KeyCode.ButtonSelect] = "MenuButton",
	[Enum.KeyCode.ButtonStart] = "MenuButton",
	[Enum.KeyCode.ButtonA] = "ButtonA",
	[Enum.KeyCode.ButtonB] = "ButtonB",
	[Enum.KeyCode.ButtonX] = "ButtonX",
	[Enum.KeyCode.ButtonY] = "ButtonY",
}

local Granite = Enum.Material.Granite

local ViveController = {}
ViveController.__index = ViveController

local touchpads = {
	[Enum.UserCFrame.LeftHand] = Enum.VRTouchpad.Left,
	[Enum.UserCFrame.RightHand] = Enum.VRTouchpad.Right,
}

function ViveController.new(userCFrame)
	local self = setmetatable({}, ViveController)
	self.userCFrame = userCFrame
	self.touchpad = touchpads[self.userCFrame]
	self.touchpadMode = VRService:GetTouchpadMode(self.touchpad)
	self.onTouchpadModeChangedConn = VRService.TouchpadModeChanged:connect(function(...)
		self:onTouchpadModeChanged(...)
	end)

	self.model = Create("Model")({
		Name = "ViveController",
		Archivable = false,
	})

	self.origin = Create("Part")({
		Parent = self.model,
		Name = "Origin",
		Anchored = true,
		Transparency = 1,
		Size = Vector3.new(0.05, 0.05, 0.05),
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
	})

	self.scale = 1
	self.parts = {}

	for name, v2 in pairs(v) do
		local vector3 = Vector3.new(0.033, 0.033, 0.033)
		if v2.scale then
			vector3 *= v2.scale
		end

		local part = Create("Part")({
			Parent = self.model,
			Name = name,
			Anchored = true,
			Material = Granite,
			Size = v2.size or Vector3.new(0.05, 0.05, 0.05),
			CFrame = self.origin.CFrame * v2.offset,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
		})
		Create("SpecialMesh")({
			Parent = part,
			Name = "Mesh",
			MeshId = v2.meshId,
			TextureId = v2.textureId,
			Scale = vector3,
		})
		Create("Weld")({
			Parent = part,
			Name = "Weld",
			Part0 = self.origin,
			Part1 = part,
			C0 = v2.offset,
		})

		self.parts[name] = part
	end

	local part = Create("Part")({
		Parent = self.model,
		Name = "TrackpadIndicator",
		Material = Enum.Material.Neon,
		BrickColor = BrickColor.new("Institutional white"),
		Shape = Enum.PartType.Ball,
		Anchored = true,
		Transparency = 1,
		Size = Vector3.new(0.05, 0.05, 0.05),
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
	})
	Create("Weld")({
		Parent = part,
		Name = "Weld",
		Part0 = self.origin,
		Part1 = part,
		C0 = v.Trackpad.offset,
	})
	self.parts.TrackpadIndicator = part
	self.model.PrimaryPart = self.origin

	self:onTouchpadModeChanged(self.touchpad, VRService:GetTouchpadMode(self.touchpad))

	return self
end

function ViveController:setPartVisible(key, flag)
	local part = self.parts[key]
	if part then
		part.Transparency = if flag then 0 else 1
	end
end

function ViveController:setABXYEnabled(abxyEnabled)
	self:setPartVisible("ButtonA", abxyEnabled)
	self:setPartVisible("ButtonB", abxyEnabled)
	self:setPartVisible("ButtonX", abxyEnabled)
	self:setPartVisible("ButtonY", abxyEnabled)
end

function ViveController:setCFrame(primaryPartCFrame)
	self.model:SetPrimaryPartCFrame(primaryPartCFrame)
end

function ViveController:setCFrameAndScale(primaryPartCFrame, scale)
	self.model:SetPrimaryPartCFrame(primaryPartCFrame)
	if self.scale ~= scale then
		self.scale = scale
		for k, v2 in pairs(v) do
			local part = self.parts[k]
			if part then
				local vector3 = Vector3.new(0.033, 0.033, 0.033)
				if v2.scale then
					vector3 *= v2.scale
				end

				local mesh = part:FindFirstChild("Mesh")
				local weld = part:FindFirstChild("Weld")

				local cframe = CFrame.new(v2.offset.p * self.scale) * (v2.offset - v2.offset.p)
				part.CFrame = primaryPartCFrame * cframe

				if mesh then
					mesh.Scale = vector3 * self.scale
				end
				if weld then
					weld.C0 = cframe
				end
			end
		end
	end
end

function ViveController:setButtonState(key, flag)
	local entry = v[key]
	if not entry then
		return
	end

	local c0 = entry.offset
	local moveOffset = entry.moveOffset

	if c0 and moveOffset then
		c0 = CFrame.new(c0.p * self.scale) * (c0 - c0.p)
		moveOffset = CFrame.new(moveOffset.p * self.scale) * (moveOffset - moveOffset.p)

		local part = self.parts[key]
		if part then
			local mesh = part:FindFirstChild("Mesh")
			local weld = part:FindFirstChild("Weld")
			if weld then
				if flag then
					part.CFrame = self.origin.CFrame * c0 * moveOffset
					weld.C0 = c0 * moveOffset
				else
					part.CFrame = self.origin.CFrame * c0
					weld.C0 = c0
				end
			end
			if mesh then
				if flag then
					mesh.VertexColor = Vector3.new(0.5, 0.5, 0.5)
				else
					mesh.VertexColor = Vector3.one
				end
			end
		end
	end
end

function ViveController:setTriggerState(z)
	local trigger = v.Trigger
	local offset = trigger.offset
	offset = CFrame.new(offset.p * self.scale) * (offset - offset.p)

	local partsTrigger = self.parts.Trigger
	local weld = partsTrigger:FindFirstChild("Weld")
	if weld then
		local vector3 = Vector3.new(0, 0.05 * self.scale, -0.025 * self.scale)
		local rx = z * math.rad(-20) + 0
		local cframe = offset * CFrame.new(vector3) * CFrame.Angles(rx, 0, 0) * CFrame.new(-vector3)
		partsTrigger.CFrame = self.origin.CFrame * cframe
		weld.C0 = cframe
	end
end

function ViveController:setTrackpadState(position)
	local trackpadIndicator = self.parts.TrackpadIndicator
	local weld = trackpadIndicator:FindFirstChild("Weld")
	local offset = v.Trackpad.offset
	offset = CFrame.new(offset.p * self.scale) * (offset - offset.p)

	if weld then
		local position2 = Vector3.new(position.X, 0, -position.Y) * 0.055
		local cframe = CFrame.Angles(math.rad(6.5), 0, 0)
			* CFrame.new(0, 0.002 * self.scale * position.magnitude ^ 3, 0)
		local c0 = offset * CFrame.new(0, 0.01 * self.scale, 0) * cframe:toWorldSpace(CFrame.new(position2))
		trackpadIndicator.CFrame = self.origin.CFrame * c0
		weld.C0 = c0
	end
end

function ViveController:onButtonInputChanged(input, p)
	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonR3
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonL3
	then
		self:setButtonState("Trackpad", p)
		return
	end

	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonR1
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonL1
	then
		self:setButtonState("LeftGrip", p)
		self:setButtonState("RightGrip", p)
		return
	end

	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonStart
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonSelect
	then
		self:setButtonState("MenuButton", p)
		return
	end

	if self.touchpadMode == Enum.VRTouchpadMode.ABXY then
		if input.KeyCode == Enum.KeyCode.ButtonA then
			self:setButtonState("ButtonA", p)
		elseif input.KeyCode == Enum.KeyCode.ButtonB then
			self:setButtonState("ButtonB", p)
		elseif input.KeyCode == Enum.KeyCode.ButtonX then
			self:setButtonState("ButtonX", p)
		elseif input.KeyCode == Enum.KeyCode.ButtonY then
			self:setButtonState("ButtonY", p)
		end
	end
end

function ViveController:onInputBegan(input)
	self:onButtonInputChanged(input, true)

	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.Thumbstick2
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.Thumbstick1
	then
		self:setPartVisible("TrackpadIndicator", true)
	end
end

function ViveController:onInputChanged(input)
	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonR2
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonL2
	then
		self:setTriggerState(input.Position.Z)
	end

	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.Thumbstick2
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.Thumbstick1
	then
		self:setTrackpadState(input.Position)
	end
end

function ViveController:onInputEnded(input)
	self:onButtonInputChanged(input, false)

	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.Thumbstick2
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.Thumbstick1
	then
		self:setPartVisible("TrackpadIndicator", false)
	end
end

function ViveController:onTouchpadModeChanged(touchpad, touchpadMode)
	if touchpad ~= self.touchpad then
		return
	end

	self.touchpadMode = touchpadMode

	if touchpadMode == Enum.VRTouchpadMode.ABXY then
		self:setABXYEnabled(true)
	else
		self:setABXYEnabled(false)
	end
end

function ViveController:destroy()
	if self.onTouchpadModeChangedConn then
		self.onTouchpadModeChangedConn:disconnect()
		self.onTouchpadModeChangedConn = nil
	end
	self.model:Destroy()
end

function ViveController:getButtonPart(key)
	local key2 = keys[key]
	if key2 then
		return self.parts[key2]
	end
	return nil
end

return ViveController