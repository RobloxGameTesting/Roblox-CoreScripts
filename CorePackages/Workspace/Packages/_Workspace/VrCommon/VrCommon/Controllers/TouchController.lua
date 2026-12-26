local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local Create = require(parent.AppCommonLib).Create

local FIntVRTouchControllerTransparency = require(VrCommon.Flags.FIntVRTouchControllerTransparency)

local byUserCFrame = {
	[Enum.UserCFrame.RightHand] = {
		Body = {
			meshId = "rbxassetid://12954883737",
			textureId = "rbxassetid://12954905146",
			offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0),
		},
		Grip = {
			meshId = "rbxassetid://12954884971",
			textureId = "rbxassetid://12954905146",
			offset = CFrame.new(0.015, -0.078, 0.005) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(-0.01, 0.005, 0) * CFrame.Angles(0, 0, math.rad(-7)),
		},
		Stick = {
			meshId = "rbxassetid://12954884012",
			textureId = "rbxassetid://12954905146",
			offset = CFrame.new(0.056, 0.027, -0.074) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.001, 0),
		},
		Trigger = {
			meshId = "rbxassetid://12954885295",
			textureId = "rbxassetid://12954905146",
			offset = CFrame.new(0.014, -0.049, -0.131) * CFrame.Angles(0, math.pi, 0),
		},
		MenuButton = {
			meshId = "rbxassetid://12954884231",
			textureId = "rbxassetid://12954905146",
			offset = CFrame.new(0.07, 0.017, -0.017) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.001, 0),
		},
		ButtonA = {
			meshId = "rbxassetid://12954884749",
			textureId = "rbxassetid://12954905146",
			offset = CFrame.new(0.011, 0.014, -0.026) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.005, 0),
		},
		ButtonB = {
			meshId = "rbxassetid://12954884464",
			textureId = "rbxassetid://12954905146",
			offset = CFrame.new(-0.013, 0.015, -0.07) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.005, 0),
		},
	},
	[Enum.UserCFrame.LeftHand] = {
		Body = {
			meshId = "rbxassetid://12954878407",
			textureId = "rbxassetid://12954905425",
			offset = CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi, 0),
		},
		Grip = {
			meshId = "rbxassetid://12954878772",
			textureId = "rbxassetid://12954905425",
			offset = CFrame.new(-0.015, -0.078, 0.005) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0.0125, 0.005, 0.001),
		},
		Stick = {
			meshId = "rbxassetid://12954879211",
			textureId = "rbxassetid://12954905425",
			offset = CFrame.new(-0.056, 0.027, -0.074) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.001, 0),
		},
		Trigger = {
			meshId = "rbxassetid://12954878599",
			textureId = "rbxassetid://12954905425",
			offset = CFrame.new(-0.014, -0.049, -0.131) * CFrame.Angles(0, math.pi, 0),
		},
		MenuButton = {
			meshId = "rbxassetid://12954879390",
			textureId = "rbxassetid://12954905425",
			offset = CFrame.new(-0.07, 0.017, -0.017) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.001, 0),
		},
		ButtonX = {
			meshId = "rbxassetid://12954879064",
			textureId = "rbxassetid://12954905425",
			offset = CFrame.new(-0.011, 0.013, -0.026) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.005, 0),
		},
		ButtonY = {
			meshId = "rbxassetid://12954878913",
			textureId = "rbxassetid://12954905425",
			offset = CFrame.new(0.013, 0.015, -0.07) * CFrame.Angles(0, math.pi, 0),
			moveOffset = CFrame.new(0, -0.005, 0),
		},
	},
}

local keys = {
	[Enum.KeyCode.ButtonL1] = "Grip",
	[Enum.KeyCode.ButtonL2] = "Trigger",
	[Enum.KeyCode.ButtonL3] = "Stick",
	[Enum.KeyCode.ButtonR1] = "Grip",
	[Enum.KeyCode.ButtonR2] = "Trigger",
	[Enum.KeyCode.ButtonR3] = "Stick",
	[Enum.KeyCode.Thumbstick1] = "Stick",
	[Enum.KeyCode.Thumbstick2] = "Stick",
	[Enum.KeyCode.ButtonSelect] = "MenuButton",
	[Enum.KeyCode.ButtonStart] = "MenuButton",
	[Enum.KeyCode.ButtonA] = "ButtonA",
	[Enum.KeyCode.ButtonB] = "ButtonB",
	[Enum.KeyCode.ButtonX] = "ButtonX",
	[Enum.KeyCode.ButtonY] = "ButtonY",
}

local Granite = Enum.Material.Granite

local TouchController = {}
TouchController.__index = TouchController

function TouchController.new(userCFrame)
	local self = setmetatable({}, TouchController)
	self.userCFrame = userCFrame

	self.model = Create("Model")({
		Name = "TouchController",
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

	for name, v in pairs(byUserCFrame[userCFrame]) do
		local vector3 = Vector3.new(0.032, 0.032, 0.032)
		if v.scale then
			vector3 *= v.scale
		end

		local part = Create("Part")({
			Parent = self.model,
			Name = name,
			Anchored = true,
			Material = Granite,
			Size = v.size or Vector3.new(0.05, 0.05, 0.05),
			CFrame = self.origin.CFrame * v.offset,
			CanCollide = false,
			CanQuery = false,
			CanTouch = false,
			Transparency = FIntVRTouchControllerTransparency / 100,
		})
		Create("SpecialMesh")({
			Parent = part,
			Name = "Mesh",
			MeshId = v.meshId,
			TextureId = v.textureId,
			Scale = vector3,
		})
		Create("Weld")({
			Parent = part,
			Name = "Weld",
			Part0 = self.origin,
			Part1 = part,
			C0 = v.offset,
		})

		self.parts[name] = part
	end

	self.model.PrimaryPart = self.origin

	return self
end

function TouchController:setCFrame(cframe)
	if self.userCFrame == Enum.UserCFrame.RightHand then
		self.model:SetPrimaryPartCFrame(cframe * CFrame.Angles(math.rad(20), 0, 0) * CFrame.new(-0.03, 0.08, -0.06))
	else
		self.model:SetPrimaryPartCFrame(cframe * CFrame.Angles(math.rad(20), 0, 0) * CFrame.new(0.03, 0.08, -0.06))
	end
end

function TouchController:setCFrameAndScale(p, scale)
	local sign = if self.userCFrame == Enum.UserCFrame.RightHand then 1 else -1
	self.model:SetPrimaryPartCFrame(
		p * CFrame.Angles(math.rad(20), 0, 0) * CFrame.new(-0.03 * scale * sign, 0.08 * scale, -0.06 * scale)
	)
	if self.scale ~= scale then
		self.scale = scale
		for k, v in pairs(byUserCFrame[self.userCFrame]) do
			local part = self.parts[k]
			if part then
				local vector3 = Vector3.new(0.032, 0.032, 0.032)
				if v.scale then
					vector3 *= v.scale
				end

				local mesh = part:FindFirstChild("Mesh")
				local weld = part:FindFirstChild("Weld")

				local offset = v.offset
				local cframe = CFrame.new(offset.p * self.scale) * (offset - offset.p)
				part.CFrame = self.origin.CFrame * cframe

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

function TouchController:setButtonState(key, flag)
	local entry = byUserCFrame[self.userCFrame][key]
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

function TouchController:setTriggerState(z)
	local offset = byUserCFrame[self.userCFrame].Trigger.offset
	offset = CFrame.new(offset.p * self.scale) * (offset - offset.p)

	local trigger = self.parts.Trigger
	local weld = trigger:FindFirstChild("Weld")
	if weld then
		local position = Vector3.new(0, 0.05, 0.025) * self.scale

		local rx = z * math.rad(20) + 0
		local cframe = offset * CFrame.new(position) * CFrame.Angles(rx, 0, 0) * CFrame.new(-position)
		trigger.CFrame = self.origin.CFrame * cframe
		weld.C0 = cframe
	end
end

function TouchController:setStickState(position)
	local offset = byUserCFrame[self.userCFrame].Stick.offset
	offset = CFrame.new(offset.p * self.scale) * (offset - offset.p)

	local stick = self.parts.Stick
	local weld = stick:FindFirstChild("Weld")
	if weld then
		local position2 = Vector3.new(-0.0008, -0.0269, 0.0013) * self.scale

		local rz = position.X * math.rad(20) + 0
		local rx = position.Y * math.rad(20) + 0
		local cframe = offset * CFrame.new(position2) * CFrame.Angles(rx, 0, rz) * CFrame.new(-position2)
		stick.CFrame = self.origin.CFrame * cframe
		weld.C0 = cframe
	end
end

function TouchController:onInputPositionChanged(input)
	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonR2
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonL2
	then
		self:setTriggerState(input.Position.Z)
		return
	end

	if
		self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.Thumbstick2
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.Thumbstick1
	then
		self:setStickState(input.Position)
	end
end

function TouchController:onButtonInputChanged(input, p)
	if
		self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonL1
		or self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonR1
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonL3
		or self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonR3
		or self.userCFrame == Enum.UserCFrame.LeftHand and input.KeyCode == Enum.KeyCode.ButtonSelect
		or self.userCFrame == Enum.UserCFrame.RightHand and input.KeyCode == Enum.KeyCode.ButtonStart
		or input.KeyCode == Enum.KeyCode.ButtonA
		or input.KeyCode == Enum.KeyCode.ButtonB
		or input.KeyCode == Enum.KeyCode.ButtonX
		or input.KeyCode == Enum.KeyCode.ButtonY
	then
		local key = keys[input.KeyCode]
		self:setButtonState(key, p)
	end
end

function TouchController:onInputBegan(input)
	self:onButtonInputChanged(input, true)
end

function TouchController:onInputChanged(input)
	self:onInputPositionChanged(input)
end

function TouchController:onInputEnded(input)
	self:onInputPositionChanged(input)
	self:onButtonInputChanged(input, false)
end

function TouchController:onTouchpadModeChanged(_, _) end

function TouchController:destroy()
	self.model:Destroy()
end

function TouchController:getButtonPart(key)
	local key2 = keys[key]
	if key2 then
		return self.parts[key2]
	end
	return nil
end

return TouchController