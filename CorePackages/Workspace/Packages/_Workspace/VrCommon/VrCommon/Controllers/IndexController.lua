local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local openXrForWin32 = game:GetEngineFeature("OpenXrForWin32")

local Create = require(parent.AppCommonLib).Create

local Granite = Enum.Material.Granite
local scale = if openXrForWin32 then Vector3.new(3.4, 3.4, 3.4) else Vector3.new(3.6, 3.6, 3.6)
local IndexController = {}
IndexController.__index = IndexController

function IndexController.new(userCFrame)
	local self = setmetatable({}, IndexController)
	self.userCFrame = userCFrame

	self.model = Create("Model")({
		Name = "IndexController",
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
		MeshId = userCFrame == Enum.UserCFrame.LeftHand and "rbxassetid://9605099531" or "rbxassetid://9605114549",
		TextureId = userCFrame == Enum.UserCFrame.LeftHand and "rbxassetid://9605099774" or "rbxassetid://9605114771",
		Scale = scale,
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

function IndexController:setCFrame(cframe)
	if openXrForWin32 then
		if self.userCFrame == Enum.UserCFrame.RightHand then
			self.model:SetPrimaryPartCFrame(
				cframe * CFrame.Angles(math.rad(40), math.pi, 0) * CFrame.new(-0.1, 0.08, -0.01)
			)
		else
			self.model:SetPrimaryPartCFrame(
				cframe * CFrame.Angles(math.rad(40), math.pi, 0) * CFrame.new(0.1, 0.08, -0.01)
			)
		end
	elseif self.userCFrame == Enum.UserCFrame.RightHand then
		self.model:SetPrimaryPartCFrame(
			cframe * CFrame.Angles(math.rad(20), math.pi, 0) * CFrame.new(-0.1, -0.03, -0.4)
		)
	else
		self.model:SetPrimaryPartCFrame(
			cframe * CFrame.Angles(math.rad(20), math.pi, 0) * CFrame.new(0.1, -0.03, -0.4)
		)
	end
end

function IndexController:setCFrameAndScale(p, p2)
	local sign = if self.userCFrame == Enum.UserCFrame.RightHand then 1 else -1
	if openXrForWin32 then
		self.model:SetPrimaryPartCFrame(
			p * CFrame.Angles(math.rad(40), math.pi, 0) * CFrame.new(-0.1 * p2 * sign, 0.08 * p2, -0.01 * p2)
		)
	else
		self.model:SetPrimaryPartCFrame(
			p * CFrame.Angles(math.rad(20), math.pi, 0) * CFrame.new(-0.1 * p2 * sign, -0.03 * p2, -0.4 * p2)
		)
	end
	self.mesh.Scale = scale * p2
end

function IndexController:onButtonInputChanged(_, _) end

function IndexController:onInputBegan(input)
	self:onButtonInputChanged(input, true)
end

function IndexController:onInputChanged(_) end

function IndexController:onInputEnded(input)
	self:onButtonInputChanged(input, false)
end

function IndexController:onTouchpadModeChanged(_, _) end

return IndexController