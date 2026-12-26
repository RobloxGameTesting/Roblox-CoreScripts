local VrCommon = script:FindFirstAncestor("VrCommon")
local parent = VrCommon.Parent

local VRService = game:GetService("VRService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local CoreGui = game:GetService("CoreGui")
local VRUtil = require(VrCommon.VRUtil)
local Create = require(parent.AppCommonLib).Create

local name = "Panel3DRenderStep-" .. game:GetService("HttpService"):GenerateGUID()

local vector2 = Vector2.new(0, 0)

local cframe = CFrame.new(0, -0.5, -5.5)
local cframe2 = CFrame.new(0, 0, -3)

local cframe3 = CFrame.new(0, 0, -0.1) * CFrame.Angles(0, math.pi, 0)

local lastObject
local modalPanel
local lookAtDistance = math.huge
local v
local currentVector2 = vector2
local valuesByKey = {}
local imageLabel = Create("ImageLabel")({
	Image = "rbxasset://textures/Cursors/Gamepad/Pointer.png",
	ImageColor3 = Color3.new(0, 1, 0),
	BackgroundTransparency = 1,
	ZIndex = 1_000_000_000,
})
local folder = Create("Folder")({
	Name = "VRCorePanelParts",
	Archivable = false,
})
local folder2 = Create("Folder")({
	Name = "VRCoreEffectParts",
	Archivable = false,
})
pcall(function()
	GuiService.CoreGuiFolder = folder
	GuiService.CoreEffectFolder = folder2
end)

local Panel3D = {}
Panel3D.Type = {
	None = 0,
	Standard = 1,
	Fixed = 2,
	HorizontalFollow = 3,
	FixedToHead = 4,
	NewStandard = 5,
	WristView = 6,
	PositionLocked = 7,
	UIManagerManaged = 8,
}

Panel3D.OnPanelClosed = Create("BindableEvent")({ Name = "OnPanelClosed" })

function Panel3D.GetHeadLookXZ(flag)
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local lookVector = userCFrame.lookVector
	local ry = math.atan2(-lookVector.Z, lookVector.X) - math.pi / 2
	local cframe = CFrame.Angles(0, ry, 0)

	if flag then
		cframe += userCFrame.p
	end
	return cframe
end

function Panel3D.FindContainerOf(descendant)
	for _, value in pairs(valuesByKey) do
		if value.gui and value.gui:IsAncestorOf(descendant) then
			return value
		end
		for _, subpanel in pairs(value.subpanels) do
			if subpanel.gui and subpanel.gui:IsAncestorOf(descendant) then
				return value
			end
		end
	end
	return nil
end

function Panel3D.SetModalPanel(object)
	if lastObject == object then
		return
	end
	if lastObject then
		lastObject:OnModalChanged(false)
	end
	if object then
		object:OnModalChanged(true)
	end
	modalPanel = lastObject
	lastObject = object
end

function Panel3D.RaycastOntoPanel(part, gui, guiObject, p)
	local size = part.Size
	local z = size.Z
	local x = size.X
	local y = size.Y

	local renderCFrame = part:GetRenderCFrame()
	local lookVector = renderCFrame.lookVector
	local sum = renderCFrame.p + lookVector * z * 0.5

	local rayPlaneIntersection = VRUtil.RayPlaneIntersection(p, lookVector, sum)
	if rayPlaneIntersection then
		local x2 = gui.AbsoluteSize.X
		local y2 = gui.AbsoluteSize.Y

		local vector = renderCFrame:pointToObjectSpace(rayPlaneIntersection) * Vector3.new(-1, 1, 1)
			+ Vector3.new(x / 2, -y / 2, 0)

		local vector2 = Vector2.new(
			vector.X / x * x2,
			vector.Y / y * -y2
		)

		local x3, y3 = vector2.X, vector2.Y
		local x4 = guiObject.AbsolutePosition.X
		local y4 = guiObject.AbsolutePosition.Y
		local x5 = guiObject.AbsoluteSize.X
		local y5 = guiObject.AbsoluteSize.Y
		local flag = false

		if gui.Enabled and x3 >= x4 and x3 <= x4 + x5 and y3 >= y4 and y3 <= y4 + y5 then
			flag = true
		end

		return rayPlaneIntersection, vector, vector2, flag
	end
	return nil, nil, nil, false
end

local class = {}
class.__index = class
function class.new(name)
	local self = {
		name = name,
		part = false,
		gui = false,

		width = 1,
		height = 1,

		isVisible = false,
		isEnabled = false,
		panelType = Panel3D.Type.None,
		pixelScale = 1,
		showCursor = true,
		canFade = true,
		shouldFindLookAtGuiElement = false,
		ignoreModal = false,
		needsPositionUpdate = false,
		alwaysUpdatePosition = false,

		linkedTo = false,
		subpanels = {},

		transparency = 0,
		forceShowUntilLookedAt = false,
		forceShowUntilTick = 0,
		isLookedAt = false,
		isWristHeldUp = false,
		isOffscreen = true,
		lookAtPixel = Vector2.new(-1, -1),
		cursorPos = Vector2.new(-1, -1),
		lookAtDistance = math.huge,
		lookAtGuiElement = false,
		isClosest = true,

		localCF = CFrame.new(),
		originCF = CFrame.new(),
		angleFromHorizon = false,
		angleFromForward = false,
		distance = 0,

		lerpTime = 0,
		lerpInitialCF = nil,
		lerpScaleSize = Vector2.new(0, 0),
		lerpInitialSize = Vector2.new(0, 0),

		FollowView = true,
		LastFollowCF = nil,
		LastCameraPos = Vector3.zero,

		wristTargetPosition = Vector3.new(),
	}
	if valuesByKey[name] then
		error("A panel by the name of " .. name .. " already exists.")
	end
	valuesByKey[name] = self

	return setmetatable(self, class)
end

function class:GetPart()
	if not self.part then
		self.part = Create("Part")({
			Name = self.name,
			Parent = folder,
			Transparency = 1,
			CanCollide = false,
			CanTouch = false,
			Anchored = true,
			Size = Vector3.new(1, 1, 0.2),
		})
	end

	return self.part
end

function class:GetGUI()
	if not self.gui then
		local part = self:GetPart()
		self.gui = Create("SurfaceGui")({
			Parent = CoreGui,
			Name = self.name,
			Archivable = false,
			Adornee = part,
			Active = true,
			ToolPunchThroughDistance = 1000,
			CanvasSize = self.CanvasSize or Vector2.new(1000, 1000),
			Enabled = self.isEnabled,
			AlwaysOnTop = true,
		})
	end
	return self.gui
end

function class:FindHoveredGuiElement(guiObjects)
	local x = self.lookAtPixel.X
	local y = self.lookAtPixel.Y
	for k, guiObject in pairs(guiObjects) do
		local absolutePosition = guiObject.AbsolutePosition
		local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize
		if x >= absolutePosition.X and x <= position.X and y >= absolutePosition.Y and y <= position.Y then
			return guiObject, k
		end
	end
end

function class:SetPartCFrame(partCFrame)
	self:GetPart().CFrame = partCFrame * cframe3
end

function class:SetEnabled(isEnabled)
	if self.isEnabled == isEnabled then
		return
	end

	self.isEnabled = isEnabled
	if isEnabled then
		self:GetPart().Parent = folder
		self:GetGUI().Enabled = true
		for _, subpanel in pairs(self.subpanels) do
			subpanel:SetEnabled(subpanel:GetEnabled())
		end
	else
		self:GetPart().Parent = nil
		self:GetGUI().Enabled = false
		for _, subpanel in pairs(self.subpanels) do
			subpanel:SetEnabled(subpanel:GetEnabled())
		end
	end

	self:OnEnabled(isEnabled)
end

function class:StartLerp(p)
	if self.panelType == Panel3D.Type.UIManagerManaged then
		return
	end

	self.lerpInitialCF = self:GetPart().CFrame * CFrame.new(0, -1.5, 0)
	self.lerpTime = 1
	self.lerpInitialSize = Vector2.new(self.width, self.height)
	self.lerpScaleSize = p and p or Vector2.new(0, 0)
end

function class:EvaluatePositioning(p, p2, p3, p4)
	if self.panelType == Panel3D.Type.UIManagerManaged then
		return
	elseif self.panelType == Panel3D.Type.Fixed then
		local v = self.localCF - self.localCF.p
		v += self.localCF.p * workspace.CurrentCamera.HeadScale
		self:SetPartCFrame(p * v)
	elseif self.panelType == Panel3D.Type.HorizontalFollow then
		local lookVector = p3.lookVector
		local cframe4 = CFrame.new(p3.p, p3.p + lookVector * Vector3.new(1, 0, 1))
		local cframe5 = cframe4
			* self.angleFromForward
			* self.angleFromHorizon
			* CFrame.new(0, 0, workspace.CurrentCamera.HeadScale * -self.distance)
		self:SetPartCFrame(p * cframe5)
	elseif self.panelType == Panel3D.Type.FixedToHead then
		local v = self.localCF - self.localCF.p
		v += self.localCF.p * workspace.CurrentCamera.HeadScale
		self:SetPartCFrame(p2 * v)
	elseif self.panelType == Panel3D.Type.Standard then
		if self.needsPositionUpdate or self.alwaysUpdatePosition then
			self.needsPositionUpdate = false
			local headLookXZ = Panel3D.GetHeadLookXZ(true)
			local position = cframe.Position * workspace.CurrentCamera.HeadScale
			self.originCF = headLookXZ * CFrame.new(position)
		end

		self:SetPartCFrame(p * self.originCF * self.localCF)
	elseif self.panelType == Panel3D.Type.NewStandard then
		if self.needsPositionUpdate or self.alwaysUpdatePosition then
			self.needsPositionUpdate = false
			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			local position = cframe2.Position * workspace.CurrentCamera.HeadScale
			self.originCF = userCFrame * CFrame.new(position)
		end

		self:SetPartCFrame(p * self.originCF * self.localCF)
	elseif self.panelType == Panel3D.Type.WristView then
		if VRService:GetUserCFrameEnabled(Enum.UserCFrame.LeftHand) then
			if self.needsPositionUpdate or self.alwaysUpdatePosition then
				self.needsPositionUpdate = false
				local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.LeftHand)
				local position = userCFrame.Position * workspace.CurrentCamera.HeadScale
				self.originCF = CFrame.new(position)
			end

			local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			local product = p * userCFrame

			local product2 = p * self.originCF
			local position = product2.Position
			if self.distance > 0 then
				position = Vector3.new(position.x, product.Position.y - 0.33, position.z)

				local distance = math.clamp(
					(position - product.Position).Magnitude,
					self.distance - 0.5,
					self.distance + 0.5
				)

				local product3 = (position - product.Position).Unit * distance
				position = product.Position + product3
			end

			local vector3 = Vector3.new(product.Position.x, position.y, product.Position.z)

			local cframe4 = CFrame.new(position, vector3)

			self:GetPart().CFrame = cframe4
		else
			local v = self.localCF - self.localCF.p
			v += self.localCF.p * workspace.CurrentCamera.HeadScale
			self:SetPartCFrame(p * v)
		end
	elseif self.panelType == Panel3D.Type.PositionLocked then
		local userCFrameWorldSpace = VRUtil.GetUserCFrameWorldSpace(Enum.UserCFrame.Head)

		if not self.LastFollowCF then
			self.LastFollowCF = userCFrameWorldSpace
		end

		if (self.LastCameraPos - p.Position).Magnitude > 0.1 then
			self.LastFollowCF = userCFrameWorldSpace
		end
		self.LastCameraPos = p.Position

		if self.LastFollowCF.LookVector:Dot(userCFrameWorldSpace.LookVector) < 0.85 then
			self.FollowView = true
		elseif self.LastFollowCF.LookVector:Dot(userCFrameWorldSpace.LookVector) > 0.99 then
			self.FollowView = false
		end

		if self.FollowView then
			self.LastFollowCF = self.LastFollowCF:Lerp(userCFrameWorldSpace, 0.1)
		end

		local position = userCFrameWorldSpace.Position
		local vector = position
			+ self.LastFollowCF.LookVector * (self.distance * workspace.CurrentCamera.HeadScale + 0.1)
		vector = Vector3.new(
			vector.X,
			userCFrameWorldSpace.Position.Y - 0.5 * workspace.CurrentCamera.HeadScale,
			vector.Z
		)

		local vector3 = Vector3.new(userCFrameWorldSpace.Position.x, vector.y, userCFrameWorldSpace.Position.z)

		local cframe4 = CFrame.new(vector, vector3)

		self:GetPart().CFrame = cframe4
	end

	if self.lerpInitialCF and self.lerpTime > 0 then
		local cframe4 = self:GetPart().CFrame

		self.lerpTime -= p4 * 4
		local alpha = math.clamp(1 - self.lerpTime, 0, 1)
		cframe4 = self.lerpInitialCF:Lerp(cframe4, alpha)

		self:GetPart().CFrame = cframe4

		if self.lerpScaleSize.x > 0 or self.lerpScaleSize.y > 0 then
			local lerped = self.lerpInitialSize:Lerp(self.lerpScaleSize, alpha)
			self:ResizeStuds(lerped.x, lerped.y, self.pixelsPerStud)
		end
	end
end

function class:SetLookedAt(lookedAt)
	if not self.isLookedAt and lookedAt then
		self.isLookedAt = true
		self:OnMouseEnter(self.lookAtPixel.X, self.lookAtPixel.Y)
		if self.forceShowUntilLookedAt then
			self.forceShowUntilLookedAt = false
		end
	elseif self.isLookedAt and not lookedAt then
		self.isLookedAt = false
		self:OnMouseLeave(self.lookAtPixel.X, self.lookAtPixel.Y)
	end
end

function class:EvaluateGaze(p, p2, _, _, p3)
	self.isClosest = false
	self.lookAtPixel = vector2
	self.lookAtDistance = math.huge

	local foundSubpanel
	local depthOffset = 0
	for _, subpanel in pairs(self.subpanels) do
		if not subpanel.part or not subpanel.guiElement then
			continue
		end

		local raycastOntoPanel, _, vector2_2, v2 = Panel3D.RaycastOntoPanel(
			subpanel.part,
			subpanel.gui,
			subpanel.guiElement,
			p3
		)
		if raycastOntoPanel then
			subpanel.lookAtPixel = vector2_2
			subpanel.cursorPos = vector2_2

			if v2 and depthOffset < subpanel.depthOffset then
				foundSubpanel = subpanel
				depthOffset = subpanel.depthOffset
			end
		end
	end

	if foundSubpanel and foundSubpanel.depthOffset > 0 then
		currentVector2 = foundSubpanel.cursorPos
		v = foundSubpanel

		for _, subpanel in pairs(self.subpanels) do
			if subpanel ~= foundSubpanel then
				subpanel:SetLookedAt(false)
			end
		end
		foundSubpanel:SetLookedAt(true)
	end

	if self.panelType == Panel3D.Type.WristView then
		self.isWristHeldUp = false
		local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.LeftHand)
		local position = userCFrame.Position * workspace.CurrentCamera.HeadScale
		local cframe = p * CFrame.new(position)

		if self.distance == 0 then
			local vrServiceUserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
			local product = p * vrServiceUserCFrame
			local position2 = cframe.Position
			position2 = Vector3.new(position2.x, product.Position.y - 0.33, position2.z)

			local distance = math.clamp((position2 - product.Position).Magnitude, 0.5, 1)
			local product2 = (position2 - product.Position).Unit * distance
			local position3 = product.Position + product2

			local distance2 = (position3 - cframe.Position).Magnitude
			self.isWristHeldUp = distance2 < 0.25
		else
			local vrServiceUserCFrame = VRService:GetUserCFrame(Enum.UserCFrame.RightHand)
			local offset = userCFrame.Position - vrServiceUserCFrame.Position
			local dot = vrServiceUserCFrame.LookVector:Dot(offset)
			local position2 = vrServiceUserCFrame.Position + vrServiceUserCFrame.LookVector * dot
			local distance = (userCFrame.Position - position2).Magnitude
			if distance < 0.5 then
				self.isWristHeldUp = true
			end
		end
	end

	local gui = self:GetGUI()

	local raycastOntoPanel, _, vector2_2, lookedAt = Panel3D.RaycastOntoPanel(self:GetPart(), gui, gui, p3)

	if raycastOntoPanel then
		self.isOffscreen = false

		self.lookAtPixel = vector2_2
		self.cursorPos = vector2_2

		self:SetLookedAt(lookedAt)

		self.lookAtDistance = (raycastOntoPanel - p2.p).magnitude
		if self.isLookedAt and self.lookAtDistance < lookAtDistance and self.showCursor then
			lookAtDistance = self.lookAtDistance
			v = self
			if not foundSubpanel then
				currentVector2 = self.cursorPos
			end
		end
	else
		self.isOffscreen = true

		if self.lookedAt then
			self.lookedAt = false
			self:OnMouseLeave(self.lookAtPixel.X, self.lookAtPixel.Y)
		end
	end
end

function class:EvaluateTransparency()
	if self.panelType == Panel3D.Type.UIManagerManaged then
		self.transparency = 1
		return
	end

	if self.forceShowUntilLookedAt or not self.canFade or self.forceShowUntilTick > tick() then
		self.transparency = 0
		return
	end

	if self.isLookedAt then
		self.transparency = 0
		return
	end

	if self.isOffscreen then
		self.transparency = 1
		return
	end

	self.transparency = self:CalculateTransparency()
end

function class:Update(p, p2, p3, p4, p5, p6)
	if (self.forceShowUntilLookedAt or self.forceShowUntilTick > tick()) and not self.part then
		self:GetPart()
		self:GetGUI()
	end
	if not self.part then
		return
	end

	local flag = lastObject == self
	if not flag and self.linkedTo and self.linkedTo == lastObject then
		flag = true
	end
	if lastObject and not flag then
		self:SetEnabled(false)
		return
	end

	self:PreUpdate(p, p2, p3, p4, p6)
	if self.isVisible then
		self:EvaluatePositioning(p, p2, p3, p6)
		for _, subpanel in pairs(self.subpanels) do
			subpanel:Update()
		end

		self:EvaluateGaze(p, p2, p3, p4, p5)

		self:EvaluateTransparency(p, p2)
	elseif self.alwaysUpdatePosition then
		self:EvaluatePositioning(p, p2, p3, p6)
	end
end

function class:PreUpdate(_, _, _, _, _) end

function class:OnUpdate(_) end

function class:OnMouseEnter(_, _) end

function class:OnMouseLeave(_, _) end

function class:OnEnabled(_) end

function class:OnModalChanged(_) end

function class:OnVisibilityChanged(_) end

function class:CalculateTransparency(): number
	if not self.canFade then
		return 0
	end

	local x = self.gui.AbsoluteSize.X
	local y = self.gui.AbsoluteSize.Y
	local x2 = self.lookAtPixel.X
	local y2 = self.lookAtPixel.Y

	local v = x2 < 0 and -x2 or x2 - x
	local v2 = y2 < 0 and -y2 or y2 - y
	if x2 > 0 and x2 < x then
		v = 0
	end
	if y2 > 0 and y2 < y then
		v2 = 0
	end
	local length = math.sqrt(v ^ 2 + v2 ^ 2)

	return math.max(0, math.min(1, (length - 10) / 20))
end

function class:ResizeStuds(width, height, value: number?)
	if self.panelType == Panel3D.Type.UIManagerManaged then
		return
	end
	value = value or 64

	self.width = width
	self.height = height

	self.pixelScale = value / 64

	local part = self:GetPart()
	part.Size = Vector3.new(
		self.width * workspace.CurrentCamera.HeadScale,
		self.height * workspace.CurrentCamera.HeadScale,
		0.2
	)

	local gui = self:GetGUI()
	gui.CanvasSize = Vector2.new(value * self.width, value * self.height)

	for _, subpanel in pairs(self.subpanels) do
		if subpanel.part then
			subpanel.part.Size = part.Size
		end
		if subpanel.gui then
			subpanel.gui.CanvasSize = gui.CanvasSize
		end
	end
end

function class:ResizePixels(p, p2, value: number?)
	value = value or 64

	self:ResizeStuds(p / value, p2 / value, value)
end

function class:OnHeadScaleChanged()
	local value = self.pixelScale * 64
	self:ResizeStuds(self.width, self.height, value)
end

function class:SetType(panelType, data)
	self.panelType = panelType

	self.localCF = CFrame.new()

	self.angleFromHorizon = false
	self.angleFromForward = false
	self.distance = 0

	if not data then
		data = {}
	end

	if panelType == Panel3D.Type.None then
		return
	elseif panelType == Panel3D.Type.Standard or panelType == Panel3D.Type.Fixed then
		self.localCF = data.CFrame or CFrame.new()
	elseif panelType == Panel3D.Type.HorizontalFollow then
		self.angleFromHorizon = CFrame.Angles(data.angleFromHorizon or 0, 0, 0)
		self.angleFromForward = CFrame.Angles(0, data.angleFromForward or 0, 0)
		self.distance = data.distance or 5
	elseif panelType == Panel3D.Type.FixedToHead or panelType == Panel3D.Type.NewStandard then
		self.localCF = data.CFrame or CFrame.new()
	elseif panelType == Panel3D.Type.WristView then
		self.localCF = data.CFrame or CFrame.new()
		self.distance = 0
	elseif panelType == Panel3D.Type.PositionLocked then
		self.localCF = data.CFrame or CFrame.new()
	elseif panelType == Panel3D.Type.UIManagerManaged then
		self.part = data.uiManagerPanelPart
	else
		error("Invalid Panel type")
	end
end

function class:IsUIManagerManagedType(): boolean
	return self.panelType == Panel3D.Type.UIManagerManaged
end

function class:IsPositionLockedType(): boolean
	return self.panelType == Panel3D.Type.PositionLocked
end

function class:SetVisible(isVisible, flag)
	if isVisible ~= self.isVisible then
		self:OnVisibilityChanged(isVisible)
		if isVisible then
			self.needsPositionUpdate = true
			if self.panelType == Panel3D.Type.WristView then
				local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
				self.originCF = userCFrame * cframe2
			end
		else
			Panel3D.OnPanelClosed:Fire(self.name)
		end
	end

	self.isVisible = isVisible
	self:SetEnabled(isVisible)
	if isVisible and flag then
		Panel3D.SetModalPanel(self)
	end
	if not isVisible and lastObject == self then
		if flag then
			Panel3D.SetModalPanel(modalPanel)
		else
			Panel3D.SetModalPanel(nil)

			if modalPanel == self then
				modalPanel = nil
			end
		end
	end

	if not isVisible and self.forceShowUntilLookedAt then
		self.forceShowUntilLookedAt = false
	end
end

function class:IsVisible()
	return self.isVisible
end

function class:LinkTo(linkedTo)
	if type(linkedTo) == "string" then
		self.linkedTo = Panel3D.Get(linkedTo)
	else
		self.linkedTo = linkedTo
	end
end

function class:ForceShowUntilLookedAt(p)
	self:GetPart()
	self:GetGUI()

	self:SetVisible(true, p)
	self:RequestPositionUpdate()
	self.forceShowUntilLookedAt = true
end

function class:ForceShowForSeconds(seconds)
	self:GetPart()
	self:GetGUI()

	self:SetVisible(true)
	if self.forceShowUntilTick < tick() then
		self:RequestPositionUpdate()
	end
	self.forceShowUntilTick = tick() + seconds
end

function class:SetCanFade(canFade)
	self.canFade = canFade
end

function class:RequestPositionUpdate()
	self.needsPositionUpdate = true
end

function class:ForcePositionUpdate(alwaysUpdatePosition)
	self.alwaysUpdatePosition = alwaysUpdatePosition
end

function class:GetGuiPositionInPanelSpace(p): Vector3
	local vector2 = Vector2.new(self.part.Size.X, self.part.Size.Y)
	local absoluteSize = self.gui.AbsoluteSize
	local halfAbsoluteSize = absoluteSize / 2

	local ratio = (p - halfAbsoluteSize) / absoluteSize
	local vector = ratio * vector2

	return Vector3.new(vector.X, vector.Y, 0.1)
end

function class:GetCFrameInCameraSpace()
	if self.panelType == Panel3D.Type.Standard or self.panelType == Panel3D.Type.NewStandard then
		return self.originCF * self.localCF
	end
	return self.localCF or CFrame.new()
end

local class2 = {}
class2.__index = class2
function class2.new(parentPanel, guiElement)
	local self = {}
	self.parentPanel = parentPanel
	self.guiElement = guiElement
	self.lastParent = guiElement.Parent
	self.ancestryConn = nil
	self.changedConn = nil

	self.lookAtPixel = Vector2.new(-1, -1)
	self.cursorPos = Vector2.new(-1, -1)
	self.lookedAt = false

	self.isEnabled = true

	self.part = nil
	self.gui = nil
	self.guiSurrogate = nil

	self.depthOffset = 0

	setmetatable(self, class2)

	self:GetGUI()
	self:UpdateSurrogate()
	self:WatchParent(self.lastParent)

	guiElement.Parent = self.guiSurrogate

	local function ancestryCallback(_, parent)
		self:GetGUI().Enabled = self.parentPanel:GetGUI():IsAncestorOf(self.lastParent)
		if self:GetGUI().Enabled then
			self:GetPart().Parent = workspace.CurrentCamera
		else
			self:GetPart().Parent = nil
		end

		if parent == guiElement then
			self.ancestryConn:disconnect()

			self.lastParent = guiElement.Parent
			guiElement.Parent = self.guiSurrogate
			self:WatchParent(self.lastParent)

			self.ancestryConn = guiElement.AncestryChanged:connect(ancestryCallback)
		end
	end
	self.ancestryConn = guiElement.AncestryChanged:connect(ancestryCallback)

	return self
end

function class2:Cleanup()
	self.guiElement.Parent = self.lastParent
	if self.part then
		self.part:Destroy()
		self.part = nil
	end
	spawn(function()
		wait()
		if self.gui then
			self.gui:Destroy()
			self.gui = nil
		end
	end)
	if self.ancestryConn then
		self.ancestryConn:disconnect()
		self.ancestryConn = nil
	end
	if self.changedConn then
		self.changedConn:disconnect()
		self.changedConn = nil
	end
	self.lastParent = nil
	self.parentPanel = nil
	self.guiElement = nil
	self.guiSurrogate = nil
end

function class2:OnMouseEnter(_, _) end
function class2:OnMouseLeave(_, _) end

function class2:SetLookedAt(lookedAt)
	if lookedAt and not self.lookedAt then
		self:OnMouseEnter(self.lookAtPixel.X, self.lookAtPixel.Y)
	elseif not lookedAt and self.lookedAt then
		self:OnMouseLeave(self.lookAtPixel.X, self.lookAtPixel.Y)
	end
	self.lookedAt = lookedAt
end

function class2:WatchParent(lastParent)
	if self.changedConn then
		self.changedConn:disconnect()
	end
	self.changedConn = lastParent.Changed:connect(function(kind)
		if kind == "AbsolutePosition" or kind == "AbsoluteSize" or kind == "Parent" then
			self:UpdateSurrogate()
		end
	end)
end

function class2:UpdateSurrogate()
	local lastParent = self.lastParent
	self.guiSurrogate.Position = UDim2.new(0, lastParent.AbsolutePosition.X, 0, lastParent.AbsolutePosition.Y)
	self.guiSurrogate.Size = UDim2.new(0, lastParent.AbsoluteSize.X, 0, lastParent.AbsoluteSize.Y)
end

function class2:GetPart()
	if self.part then
		return self.part
	end

	self.part = self.parentPanel:GetPart():Clone()
	self.part.Parent = folder
	return self.part
end

function class2:GetGUI()
	if self.gui then
		return self.gui
	end

	self.gui = Create("SurfaceGui")({
		Parent = CoreGui,
		Adornee = self:GetPart(),
		Active = true,
		ToolPunchThroughDistance = 1000,
		CanvasSize = self.parentPanel:GetGUI().CanvasSize,
		Enabled = self.parentPanel.isEnabled,
		AlwaysOnTop = true,
	})
	self.guiSurrogate = Create("Frame")({
		Parent = self.gui,
		Active = false,

		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	})

	return self.gui
end

function class2:SetDepthOffset(depthOffset)
	self.depthOffset = depthOffset
end

function class2:Update()
	local part = self:GetPart()
	local parentPanelPart = self.parentPanel:GetPart()

	if part and parentPanelPart then
		part.CFrame = parentPanelPart.CFrame * CFrame.new(0, 0, -self.depthOffset)
	end
end

function class2:SetEnabled(isEnabled)
	self.isEnabled = isEnabled
	if isEnabled and self.parentPanel.isEnabled then
		self:GetPart().Parent = folder
		self:GetGUI().Enabled = true
	else
		self:GetPart().Parent = nil
		self:GetGUI().Enabled = false
	end
end

function class2:GetEnabled()
	return self.isEnabled
end

function class2:GetPixelScale()
	return self.parentPanel:GetPixelScale()
end
function class:GetPixelScale()
	return self.pixelScale
end

function class:AddSubpanel(guiElement)
	local subpanel = class2.new(self, guiElement)
	self.subpanels[guiElement] = subpanel
	return subpanel
end

function class:RemoveSubpanel(key)
	local subpanel = self.subpanels[key]
	if subpanel then
		subpanel:Cleanup()
	end
	self.subpanels[key] = nil
end

function class:SetSubpanelDepth(guiElement, depthOffset)
	local subpanel = self.subpanels[guiElement]

	if depthOffset == 0 then
		if subpanel then
			self:RemoveSubpanel(guiElement)
		end
		return nil
	end

	if not subpanel then
		subpanel = self:AddSubpanel(guiElement)
	end
	subpanel:SetDepthOffset(depthOffset)

	return subpanel
end

function Panel3D.Get(linkedTo)
	local value = valuesByKey[linkedTo]
	if not valuesByKey[linkedTo] then
		valuesByKey[linkedTo] = class.new(linkedTo)
		value = valuesByKey[linkedTo]
	end
	return value
end

local lastTime = tick()
local function onRenderStep()
	if not VRService.VREnabled then
		return
	end

	local now = tick()
	local elapsed = now - lastTime
	lastTime = now

	v = nil
	lookAtDistance = math.huge

	local currentCamera = workspace.CurrentCamera
	local cframe = currentCamera.CFrame
	local renderCFrame = currentCamera:GetRenderCFrame()
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local ray = Ray.new(renderCFrame.p, renderCFrame.lookVector)

	local guiInputUserCFrame = VRService.GuiInputUserCFrame
	local product = cframe * VRService:GetUserCFrame(guiInputUserCFrame)
	local ray2 = Ray.new(product.p, product.lookVector)

	for _, value in pairs(valuesByKey) do
		value:Update(cframe, renderCFrame, userCFrame, ray, ray2, elapsed)
	end

	local set = {}
	for _, value in pairs(valuesByKey) do
		if not set[value] and value.linkedTo and value.isVisible and value.linkedTo.isVisible then
			set[value] = true
			set[value.linkedTo] = true

			local transparency = math.min(value.transparency, value.linkedTo.transparency)
			value.transparency = transparency
			value.linkedTo.transparency = transparency
		end
	end

	for _, value in pairs(valuesByKey) do
		if value.part and value.gui then
			local flag = lastObject == value

			if not flag and value.linkedTo and value.linkedTo == lastObject then
				flag = true
			end

			local isVisible = value.isVisible
			if not flag and lastObject then
				isVisible = false
			end
			if value.transparency >= 1 then
				isVisible = false
			end

			if value.forceShowUntilLookedAt then
				isVisible = true
			end
			if not value.canFade and value.isVisible then
				isVisible = true
			end

			value:SetEnabled(isVisible)
		end

		value:OnUpdate(elapsed)
	end

	if v then
		local x = currentVector2.X
		local y = currentVector2.Y
		local pixelScale = v:GetPixelScale()
		imageLabel.Size = UDim2.new(0, 3 * pixelScale, 0, 3 * pixelScale)
		imageLabel.Position = UDim2.new(0, x - imageLabel.AbsoluteSize.x * 0.5, 0, y - imageLabel.AbsoluteSize.y * 0.5)
	else
		imageLabel.Parent = nil
	end
end

local done = true
local function putFoldersIn(parent) -- 3 equivalent calls inferred from this helper
	folder.Parent = parent
	folder2.Parent = parent
end

local headScaleChangedConnection
local function onHeadScaleChanged() -- 1 equivalent call inferred from this helper
	for _, value in pairs(valuesByKey) do
		value:OnHeadScaleChanged()
	end
end

local cFrameChangedConnection
local function onCameraCFrameChanged()
	local currentCamera = workspace.CurrentCamera
	local cframe = currentCamera.CFrame
	local renderCFrame = currentCamera:GetRenderCFrame()
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local ray = Ray.new(renderCFrame.p, renderCFrame.lookVector)

	local guiInputUserCFrame = VRService.GuiInputUserCFrame
	local product = cframe * VRService:GetUserCFrame(guiInputUserCFrame)
	local ray2 = Ray.new(product.p, product.lookVector)

	for _, value in pairs(valuesByKey) do
		value:Update(cframe, renderCFrame, userCFrame, ray, ray2, 0)
	end
end

local function onCurrentCameraChanged()
	onHeadScaleChanged() -- inferred equivalent call
	if headScaleChangedConnection then
		headScaleChangedConnection:disconnect()
	end
	headScaleChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("HeadScale")
		:Connect(onHeadScaleChanged)

	if cFrameChangedConnection then
		cFrameChangedConnection:disconnect()
	end
	cFrameChangedConnection = workspace.CurrentCamera:GetPropertyChangedSignal("CFrame")
		:Connect(onCameraCFrameChanged)

	if VRService.VREnabled and done then
		putFoldersIn(workspace.CurrentCamera) -- inferred equivalent call
	end
end

local currentCameraChangedConnection
local flag = false
local function onVREnabledChanged()
	if VRService.VREnabled then
		while not done do
			wait()
		end

		if workspace.CurrentCamera then
			onCurrentCameraChanged()
		end
		currentCameraChangedConnection = workspace:GetPropertyChangedSignal("CurrentCamera")
			:Connect(onCurrentCameraChanged)

		putFoldersIn(workspace.CurrentCamera) -- inferred equivalent call

		if not flag then
			RunService:BindToRenderStep(name, Enum.RenderPriority.Last.Value, onRenderStep)
			flag = true
		end
	else
		if currentCameraChangedConnection then
			currentCameraChangedConnection:disconnect()
			currentCameraChangedConnection = nil
		end
		putFoldersIn(nil) -- inferred equivalent call

		if flag then
			RunService:UnbindFromRenderStep(name)
			flag = false
		end
	end
end
VRService:GetPropertyChangedSignal("VREnabled"):connect(onVREnabledChanged)
spawn(onVREnabledChanged)

coroutine.wrap(function()
	while true do
		if workspace.CurrentCamera then
			if
				workspace.CurrentCamera.CameraSubject ~= nil
				or workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable
			then
				break
			end

			workspace.CurrentCamera.Changed:Wait()
		else
			wait()
		end
	end

	done = true
end)()

return Panel3D