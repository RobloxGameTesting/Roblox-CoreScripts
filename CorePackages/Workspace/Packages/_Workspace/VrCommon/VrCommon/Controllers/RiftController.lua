local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local Create = require(parent.AppCommonLib).Create

local Granite = Enum.Material.Granite

local RiftController = {}
RiftController.__index = RiftController

function RiftController.new(userCFrame)
	local self = setmetatable({}, RiftController)
	self.userCFrame = userCFrame

	self.model = Create("Model")({
		Name = "RiftController",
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

	self.parts = {}

	local part = Create("Part")({
		Parent = self.model,
		Name = "body",
		Anchored = true,
		Material = Granite,
		Size = Vector3.new(0.05, 0.05, 0.05),
		Transparency = 0.25,
		CFrame = self.origin.CFrame,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
	})
	local specialMesh = Create("SpecialMesh")({
		Parent = part,
		Name = "Mesh",
		MeshId = userCFrame == Enum.UserCFrame.LeftHand and "rbxassetid://9597097835" or "rbxassetid://9597101144",
		TextureId = "rbxassetid://9597123835",
		Scale = Vector3.new(0.032, 0.032, 0.032),
	})
	self.mesh = specialMesh
	Create("Weld")({
		Parent = part,
		Name = "Weld",
		Part0 = self.origin,
		Part1 = part,
	})
	self.parts.body = part

	self.model.PrimaryPart = self.origin

	return self
end

function RiftController:setCFrame(cframe)
	self.model:SetPrimaryPartCFrame(cframe * CFrame.Angles(math.rad(20), 0, 0) * CFrame.new(0, -0.03, 0.06))
end

function RiftController:setCFrameAndScale(p, p2)
	self.model:SetPrimaryPartCFrame(
		p * CFrame.Angles(math.rad(20), 0, 0) * CFrame.new(0, -0.03 * p2, 0.06 * p2)
	)
	self.mesh.Scale = Vector3.new(0.032, 0.032, 0.032) * p2
end

function RiftController:onButtonInputChanged(_, _) end

function RiftController:onInputBegan(input)
	self:onButtonInputChanged(input, true)
end

function RiftController:onInputChanged(_) end

function RiftController:onInputEnded(input)
	self:onButtonInputChanged(input, false)
end

function RiftController:onTouchpadModeChanged(_, _) end

return RiftController