local VRService = game:GetService("VRService")
local RunService = game:GetService("RunService")
local CorePackages = game:GetService("CorePackages")
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local parent = script.Parent
local Constants = require(parent.Constants)
local Utils = require(parent.Utils)
local PanelType = Constants.PanelType
local SpatialUIType = Constants.SpatialUIType
local createCompatPanel = require(script.Parent.createCompatPanel)
local createUIGroupDragBar = require(script.Parent.createUIGroupDragBar)
local DragBar = require(parent.DragBar)
local Players = game:GetService("Players")
local defineFastInt = game:DefineFastInt("FIntUIResetDelayInSec", 3)

local cframe = CFrame.Angles(math.rad(-18), math.rad(10), 0)

local cframe2 = CFrame.new(-0.46666666666666673, -0.8, -32 / 15)

local vector2 = Vector2.new(2.666666666666667, 1.866666666666667)

local cframe3 = cframe2 * cframe

local function getZAxisStablizedCFrame(cframe: CFrame): CFrame -- 2 equivalent calls inferred from this helper
	local rx, ry = cframe:ToOrientation()
	return CFrame.new(cframe.Position) * CFrame.fromOrientation(rx, ry, 0)
end

local function getCameraOffsetFromHeadRotationWithZAxisStabl(cframe): CFrame -- 3 equivalent calls inferred from this helper
	local currentCameraCFrame = workspace.CurrentCamera.CFrame
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local cframe4 = currentCameraCFrame * userCFrame
	local worldCFrame = cframe4:ToWorldSpace(cframe)

	return currentCameraCFrame:ToObjectSpace(getZAxisStablizedCFrame(worldCFrame)) -- inferred equivalent call
end

local function getPanelPart(uiElement) -- 3 equivalent calls inferred from this helper
	if uiElement.uiType == SpatialUIType.SpatialUI or uiElement.uiType == SpatialUIType.SpatialUIRoact then
		local panelObject = uiElement.panelObject
		return panelObject.Adornee
	elseif uiElement.uiType == SpatialUIType.SpatialUIPartOnly then
		return uiElement.panelObject
	end
	return nil
end

local function panelExistsInSpace(uiElement): boolean -- 3 equivalent calls inferred from this helper
	return uiElement ~= nil and uiElement.panelObject ~= nil and uiElement.uiType ~= SpatialUIType.ScreenUI
end

local UIManager = {}

local uiManager

UIManager.__index = UIManager

function UIManager:removeRoactPanel(key)
	self.uiElements[key] = nil
end

function UIManager:registerRoactPanel(key, uiElement)
	self.uiElements[key] = uiElement

	self:rescaleUIForCurrentHeadScale()
	self:updateUIGroupsForCurHeadCFrame()
end

function UIManager:createUI(p)
	local compatPanel = createCompatPanel(p)
	if compatPanel == nil then
		return nil
	end
	self.uiElements[p.panelType] = compatPanel
	self:updatePanelForCurHeadCFrame(p.panelType)
	return {
		type = compatPanel.uiType,
		panelObject = compatPanel.panelObject,
	}
end

function UIManager:updateUIGroupForCurHeadCFrame(uiGroup, flag: boolean?)
	local uiGroup2 = self.uiGroups[uiGroup]

	local cameraOffset = getCameraOffsetFromHeadRotationWithZAxisStabl(uiGroup2.positionProps.uiGroupHeadRotation) -- inferred equivalent call
	uiGroup2.positionProps.uiGroupCameraOffSet = cameraOffset
	local v = flag or false
	if uiGroup2.draggable and uiGroup2.dragBar and not v then
		local dragBar = uiGroup2.dragBar

		dragBar:setCFrame(
			workspace.CurrentCamera.CFrame * cameraOffset:ToWorldSpace(uiGroup2.dragBarOffset)
		)
	end
	self:updatePanelsInUIGroupForCurHeadCFrame(uiGroup)
end

function UIManager:updateUIGroupsForCurHeadCFrame()
	for k, _ in pairs(self.uiGroups) do
		self:updateUIGroupForCurHeadCFrame(k)
	end
end

function UIManager:updatePanelForCurHeadCFrame(key)
	local uiElement = self.uiElements[key]
	if
		panelExistsInSpace(uiElement) -- inferred equivalent call
		and uiElement.panelPositionProps
		and uiElement.panelPositionProps.cameraFixedPanelProp
	then
		local panelPositionProps = uiElement.panelPositionProps
		local cameraFixedPanelProp = panelPositionProps.cameraFixedPanelProp

		local cameraOffset = getCameraOffsetFromHeadRotationWithZAxisStabl(self.uiGroups[panelPositionProps.uiGroup].positionProps.uiGroupHeadRotation) -- inferred equivalent call
		local panelPart = getPanelPart(uiElement) -- inferred equivalent call

		if panelPart == nil then
			return
		end

		panelPart.CFrame = workspace.CurrentCamera.CFrame * cameraOffset
		panelPart.CFrame = panelPart.CFrame:ToWorldSpace(cameraFixedPanelProp.uiGroupElementOffset)
	end
end

function UIManager:updatePanelsInUIGroupForCurHeadCFrame(uiGroup)
	for k, uiElement in pairs(self.uiElements) do
		if uiElement.panelPositionProps and uiElement.panelPositionProps.uiGroup == uiGroup then
			self:updatePanelForCurHeadCFrame(k)
		end
	end
end

function UIManager:updatePanelsForCurHeadCFrame()
	for k, _ in pairs(self.uiElements) do
		self:updatePanelForCurHeadCFrame(k)
	end
end

function UIManager:dragUiGroupStart(mainUIGroup)
	if self.uiGroups[mainUIGroup].draggable == false then
		return
	end
	local dragBar = self.uiGroups[mainUIGroup].dragBar
	local worldCFrame = workspace.CurrentCamera.CFrame:ToWorldSpace(
		self.uiGroups[mainUIGroup].positionProps.uiGroupCameraOffSet
	)
	local localCFrame = dragBar:getCFrame():ToObjectSpace(worldCFrame)
	dragBar:startDrag(localCFrame)
end

function UIManager:dragUiGroupEnd(mainUIGroup)
	if self.uiGroups[mainUIGroup].draggable == false then
		return
	end
	local dragBar = self.uiGroups[mainUIGroup].dragBar
	dragBar:dragEnd()
end

function UIManager:dragUiGroupStep(mainUIGroup)
	if self.uiGroups[mainUIGroup].draggable == false then
		return
	end
	local dragBar = self.uiGroups[mainUIGroup].dragBar

	local cframe = workspace.CurrentCamera.CFrame
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local cframe4 = cframe * userCFrame

	local dragBarCFrame = dragBar:getCFrame()

	local vector3 = Vector3.new(cframe4.Position.X, cframe4.Position.Y - 0.6666666666666667, cframe4.Position.Z)
	local rx, ry = (CFrame.lookAt(dragBarCFrame.Position, vector3) * CFrame.Angles(0, math.pi, 0)):ToEulerAnglesXYZ()
	local _, _, rz = dragBarCFrame:ToEulerAnglesXYZ()
	dragBar:setCFrame(
		getZAxisStablizedCFrame(CFrame.new(dragBarCFrame.Position) * CFrame.Angles(rx, ry, rz)) -- inferred equivalent call
	)

	local worldCFrame = dragBar:getCFrame():ToWorldSpace(dragBar.uiGroupOffSet)
	self.uiGroups[mainUIGroup].positionProps.uiGroupHeadRotation = cframe4:ToObjectSpace(worldCFrame)
	self:updateUIGroupForCurHeadCFrame(mainUIGroup, true)
end

function UIManager:setUpUiGroups()
	local uiGroupDragBar = createUIGroupDragBar({
		name = "MainUIGroup",
		dragFunction = function(_, _, _, _, _)
			self:dragUiGroupStep(Constants.SpatialUIGroupType.MainUIGroup)
		end,
		dragStartFunction = function(_, _, _, _, _, _, _)
			self:dragUiGroupStart(Constants.SpatialUIGroupType.MainUIGroup)
		end,
		dragEndFunction = function(_)
			self:dragUiGroupEnd(Constants.SpatialUIGroupType.MainUIGroup)
		end,
	})
	local uiGroup = {
		positionProps = {
			uiGroupHeadRotation = cframe3,
			uiGroupCameraOffSet = getCameraOffsetFromHeadRotationWithZAxisStabl(cframe3), -- inferred equivalent call
			defaultGroupHeadRotation = cframe3,
		},
		uiContainerSize = vector2,
		draggable = true,
		dragBar = uiGroupDragBar,
		dragBarOffset = CFrame.new(
			0,
			Constants.ROACT_PANEL_UIGROUP_ELEMENT_OFFSET_MAP[PanelType.BottomBar].Y - 0.075 - 1 / 15,
			0
		),
		headScale = 1,
	}
	self.uiGroups[Constants.SpatialUIGroupType.MainUIGroup] = uiGroup
end

function UIManager:step()
	if not VRService.VREnabled then
		return
	end

	for k, uiElement in pairs(self.uiElements) do
		if panelExistsInSpace(uiElement) and k == PanelType.RobloxGui then -- inferred equivalent call
			local v
			if uiElement.uiType == SpatialUIType.SpatialUI then
				v = uiElement.panelObject.Adornee
			else
				v = uiElement.panelObject
			end

			local rx, ry = v.CFrame:ToOrientation()
			local currentCamera = workspace.CurrentCamera
			local cframe = currentCamera.CFrame

			local rx2, ry2 = (cframe * VRService:GetUserCFrame(Enum.UserCFrame.Head)):ToOrientation()

			if math.abs(ry - ry2) > math.rad(100) or math.abs(rx - rx2) > math.rad(100) then
				if self.uiGroupsOutOfViewTimeStamp then
					if os.clock() - self.uiGroupsOutOfViewTimeStamp >= defineFastInt then
						self:updateUIGroupsForCurHeadCFrame()
						self.uiGroupsOutOfViewTimeStamp = nil
					end
				else
					self.uiGroupsOutOfViewTimeStamp = os.clock()
				end
			else
				self.uiGroupsOutOfViewTimeStamp = nil
			end
		end
	end
end

function UIManager:onShowTopBarChanged()
	if not VRService.VREnabled then
		return
	end
	if VRHub.ShowTopBar then
		for _, uiGroup in pairs(self.uiGroups) do
			if uiGroup.draggable and uiGroup.dragBar then
				uiGroup.dragBar:show()
			end
		end
		for _, uiElement in pairs(self.uiElements) do
			if uiElement.uiType == SpatialUIType.SpatialUI or uiElement.uiType == SpatialUIType.SpatialUIRoact then
				local panelObject = uiElement.panelObject
				panelObject.Enabled = true
				local adornee = panelObject.Adornee
				adornee.Parent = workspace
			elseif uiElement.uiType == SpatialUIType.SpatialUIPartOnly then
				local panelObject = uiElement.panelObject
				panelObject.Parent = workspace
			end
		end
	else
		for _, uiGroup in pairs(self.uiGroups) do
			if uiGroup.draggable and uiGroup.dragBar then
				uiGroup.dragBar:hide()
			end
		end
		for _, uiElement in pairs(self.uiElements) do
			if uiElement.uiType == SpatialUIType.SpatialUI or uiElement.uiType == SpatialUIType.SpatialUIRoact then
				local panelObject = uiElement.panelObject
				panelObject.Enabled = false
				local adornee = panelObject.Adornee
				adornee.Parent = nil
			elseif uiElement.uiType == SpatialUIType.SpatialUIPartOnly then
				local panelObject = uiElement.panelObject
				panelObject.Parent = nil
			end
		end
	end
end

function UIManager:updateUIGroupsForCurCamera()
	if not VRService.VREnabled then
		return
	end
	for _, uiGroup in pairs(self.uiGroups) do
		if uiGroup.draggable then
			local dragBar = uiGroup.dragBar
			dragBar:setCFrame(
				workspace.CurrentCamera.CFrame * uiGroup.positionProps.uiGroupCameraOffSet:ToWorldSpace(
					uiGroup.dragBarOffset
				)
			)
		end
	end
	for _, uiElement in pairs(self.uiElements) do
		if
			panelExistsInSpace(uiElement) -- inferred equivalent call
			and uiElement.panelPositionProps
			and uiElement.panelPositionProps.cameraFixedPanelProp
		then
			local panelPositionProps = uiElement.panelPositionProps
			local cameraFixedPanelProp = panelPositionProps.cameraFixedPanelProp
			local panelPart = getPanelPart(uiElement) -- inferred equivalent call

			if panelPart == nil then
				return
			end

			panelPart.CFrame = workspace.CurrentCamera.CFrame
				* self.uiGroups[panelPositionProps.uiGroup].positionProps.uiGroupCameraOffSet:ToWorldSpace(
					cameraFixedPanelProp.uiGroupElementOffset
				)
		end
	end
end

function UIManager:onMouseTargetChanged(target)
	for _, uiGroup in pairs(self.uiGroups) do
		if uiGroup.draggable then
			if uiGroup.dragBar and uiGroup.dragBar.part == target then
				uiGroup.dragBar:startHover()
			elseif uiGroup.dragBar and uiGroup.dragBar.part ~= target then
				uiGroup.dragBar:hoverEnd()
			end
		end
	end
end

function UIManager:rescaleUIForCurrentHeadScale()
	local headScale = workspace.CurrentCamera.HeadScale

	for _, uiGroup in pairs(self.uiGroups) do
		local ratio = headScale / uiGroup.headScale
		uiGroup.positionProps.uiGroupHeadRotation = Utils.rescaleCFramePosition(
			uiGroup.positionProps.uiGroupHeadRotation,
			ratio
		)
		uiGroup.positionProps.uiGroupCameraOffSet = Utils.rescaleCFramePosition(
			uiGroup.positionProps.uiGroupCameraOffSet,
			ratio
		)
		uiGroup.positionProps.defaultGroupHeadRotation = Utils.rescaleCFramePosition(
			uiGroup.positionProps.defaultGroupHeadRotation,
			ratio
		)
		if uiGroup.draggable then
			uiGroup.dragBarOffset = Utils.rescaleCFramePosition(uiGroup.dragBarOffset, ratio)
			local dragBar = uiGroup.dragBar
			dragBar:rescale(ratio)
		end
		uiGroup.headScale = headScale
	end
	for _, uiElement in pairs(self.uiElements) do
		local ratio = headScale / uiElement.headScale

		if uiElement.uiType ~= SpatialUIType.SpatialUIRoact then
			local panelPart = getPanelPart(uiElement) -- inferred equivalent call
			if panelPart ~= nil then
				panelPart.Size *= ratio
			end
		end
		local panelPositionProps = uiElement.panelPositionProps
		if panelPositionProps and panelPositionProps.cameraFixedPanelProp then
			panelPositionProps.cameraFixedPanelProp.uiGroupElementOffset = Utils.rescaleCFramePosition(
				panelPositionProps.cameraFixedPanelProp.uiGroupElementOffset,
				ratio
			)
		end
		uiElement.headScale = headScale
	end
end

function UIManager.new()
	local self = {
		currentMouseTarget = nil,
		uiGroupsOutOfViewTimeStamp = nil,
		uiElements = {},
		uiGroups = {},
	}

	setmetatable(self, UIManager)

	self:setUpUiGroups()
	self:rescaleUIForCurrentHeadScale()
	self:updateUIGroupsForCurCamera()

	RunService:BindToRenderStep("UIManagerRenderStep", Enum.RenderPriority.Last.Value, function()
		self:step()
	end)

	VRHub.ShowTopBarChanged.Event:connect(function()
		self:onShowTopBarChanged()
	end)

	local currentCamera = workspace.CurrentCamera
	currentCamera:GetPropertyChangedSignal("CFrame"):Connect(function()
		self:updateUIGroupsForCurCamera()
	end)

	currentCamera:GetPropertyChangedSignal("HeadScale"):Connect(function()
		self:rescaleUIForCurrentHeadScale()
		self:updateUIGroupsForCurHeadCFrame()
	end)

	local localPlayer = Players.LocalPlayer
	local mouse = localPlayer:GetMouse()
	if mouse then
		mouse.Move:Connect(function()
			local localPlayer = Players.LocalPlayer
			local mouse = localPlayer:GetMouse()
			if mouse.Target ~= self.currentMouseTarget then
				self:onMouseTargetChanged(mouse.Target)
				self.currentMouseTarget = mouse.Target
			end
		end)
	end

	return self
end

function UIManager.getInstance()
	if uiManager == nil then
		uiManager = UIManager.new()
	end
	return uiManager
end

return UIManager