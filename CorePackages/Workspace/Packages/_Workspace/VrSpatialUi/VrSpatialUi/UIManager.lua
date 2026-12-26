local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local parent = VrSpatialUi.Parent
local Observable = require(parent.Observable)
local VRService = game:GetService("VRService")
local RunService = game:GetService("RunService")
local isInExperienceUIVREnabled = require(parent.SharedExperimentDefinition).isInExperienceUIVREnabled
local InExperienceUIVRIXP = require(parent.SharedExperimentDefinition).InExperienceUIVRIXP
local VRHub
if not isInExperienceUIVREnabled then
	VRHub = require(parent.VrCommon).VRHub
end
local Constants = require(VrSpatialUi.Constants)
local Utils = require(VrSpatialUi.Utils)
local PanelType = Constants.PanelType
local SpatialUIType = Constants.SpatialUIType
local createCompatPanel = require(script.Parent.createCompatPanel)
local createUIGroupDragBar = require(script.Parent.createUIGroupDragBar)
local DragBar = require(VrSpatialUi.DragBar)
local UIGroupHelper
local StableCameraCache
if isInExperienceUIVREnabled then
	UIGroupHelper = require(VrSpatialUi.UIGroupHelper)
	StableCameraCache = require(VrSpatialUi.StableCameraCache)
end
local Players = game:GetService("Players")
local defineFastInt = game:DefineFastInt("FIntUIResetDelayInSec", 3)
local defineFastInt2 = game:DefineFastInt("SpatialUIPanelDistance", 64)
local defineFastFlag = game:DefineFastFlag("SpatialUIEnablePanelsRefocusing", false)
local defineFastFlag2 = game:DefineFastFlag("SpatialUIDisableBottomBarFading", false)

local defineFastFlag3 = game:DefineFastFlag("SpatialUIDisableBottomBarInteractionOnAnimating", false)
local defineFastFlag4 = game:DefineFastFlag("VRSpatialUIGuardNilHeadScale", false)

local cframe
if isInExperienceUIVREnabled then
	cframe = CFrame.Angles(0, 0, 0)
else
	cframe = CFrame.Angles(math.rad(-18), math.rad(10), 0)
end

local cframe2
if isInExperienceUIVREnabled then
	cframe2 = CFrame.new(0, 0, math.min(math.max(defineFastInt2, 0), 500) / 100 * -1 * (10 / 3))
else
	cframe2 = CFrame.new(-0.46666666666666673, -0.8, -32 / 15)
end

local vector2 = Vector2.new(2.666666666666667, 1.866666666666667)

local cframe3 = cframe2 * cframe

local function getZAxisStablizedCFrame(cframe: CFrame): CFrame -- 2 equivalent calls inferred from this helper
	local rx, ry = cframe:ToOrientation()
	return CFrame.new(cframe.Position) * CFrame.fromOrientation(rx, ry, 0)
end

local function getCameraOffsetFromHeadRotationWithZAxisStabl(cframe, cframe4: CFrame?): CFrame -- 4 equivalent calls inferred from this helper
	local cframe5 = cframe4 or workspace.CurrentCamera.CFrame
	local userCFrame = VRService:GetUserCFrame(Enum.UserCFrame.Head)
	local worldCFrame = (cframe5 * userCFrame):ToWorldSpace(cframe)

	return cframe5:ToObjectSpace(getZAxisStablizedCFrame(worldCFrame)) -- inferred equivalent call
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

function createUIGroup(data, key, upUiGroups: boolean?)
	local uiGroupHelper = data.uiGroupHelper
	local uiGroup = uiGroupHelper:createUIGroup(data, key, vector2, {
		uiGroupHeadRotation = cframe3,
		uiGroupCameraOffSet = getCameraOffsetFromHeadRotationWithZAxisStabl(cframe3), -- inferred equivalent call
		defaultGroupHeadRotation = cframe3,
	}, data.uiElements, upUiGroups)
	data.uiGroups[key] = uiGroup
end

local UIManager = {}

local uiManager

UIManager.__index = UIManager

function UIManager:removeRoactPanel(key)
	if isInExperienceUIVREnabled then
		self:disconnectPanelVisibility(key)
	end
	self.uiElements[key] = nil
end

function UIManager:registerRoactPanel(key, uiElement, p)
	self.uiElements[key] = uiElement

	if isInExperienceUIVREnabled then
		local result = self.uiGroupHelper:checkAndGetUIGroupTypeForTempPanel(key, self.uiElements)
		if result ~= nil then
			self:rescaleUIForCurrentHeadScale(result, key)
			if InExperienceUIVRIXP:isSpatialUICameraTypeFixEnabled() then
				self:updateUIGroupsForCurCamera(
					key,
					(self.stableCameraCache:getCurrentStableCameraCFrame())
				)
			else
				self:updateUIGroupsForCurCamera(key)
			end
		else
			self:rescaleUIForCurrentHeadScale()
			self:updateUIGroupsForCurHeadCFrame()
		end
	else
		self:rescaleUIForCurrentHeadScale()
		self:updateUIGroupsForCurHeadCFrame()
	end
	if isInExperienceUIVREnabled then
		self:connectPanelVisibility(
			key,
			p or Observable.ObservableValue.new(true)
		)
		if uiElement.keepVisibleWhenTopBarHidden ~= nil then
			self.uiGroupHelper:updateAllElements(self.uiElements, self.uiGroups)
		end
	end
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

function UIManager:getPanelObject(key)
	local uiElement = self.uiElements[key]
	if uiElement then
		return uiElement.panelObject
	end
	return nil
end

function UIManager:getPanelSizeInPixel(x)
	local scaledPartSizeInPixel = self:getScaledPartSizeInPixel(x)
	return scaledPartSizeInPixel * Constants.VR_PANEL_RESOLUTION_MULTIPLIER
end

function UIManager:getScaledPartSizeInPixel(key)
	if key == PanelType.BottomBar then
		return Constants.BOTTOM_BAR_SIZE
	end
	local spatialPanelProps = Constants.COMPAT_PANEL_PROPS_MAP[key].spatialPanelProps
	if not spatialPanelProps then
		return Vector2.new(0, 0)
	end
	local partSize = spatialPanelProps.partSize
	return Vector2.new(partSize.X, partSize.Y)
end

function UIManager:connectTopBarVisibility(p)
	self.uiGroupHelper:setTopBarVisible(p, function()
		self.uiGroupHelper:updateAllElements(self.uiElements, self.uiGroups)
	end)
end

function UIManager:connectPanelVisibility(key, callback)
	self.uiGroupHelper:connectPanelVisibility(key, callback, self.uiElements, self.uiGroups)
end

function UIManager:disconnectPanelVisibility(key)
	self.uiGroupHelper:disconnectPanelVisibility(key, self.uiElements, self.uiGroups)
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

function UIManager:setUpUiGroups(upUiGroups: boolean?)
	if isInExperienceUIVREnabled then
		createUIGroup(self, Constants.SpatialUIGroupType.MainUIGroup, upUiGroups)
		createUIGroup(self, Constants.SpatialUIGroupType.MenuUIGroup, upUiGroups)
		createUIGroup(self, Constants.SpatialUIGroupType.ChatUIGroup, upUiGroups)
		createUIGroup(self, Constants.SpatialUIGroupType.ChromeSubMenuUIGroup, upUiGroups)
		self.uiGroupHelper:updateAllDragBar(self.uiElements, self.uiGroups)
		return
	end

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

			if isInExperienceUIVREnabled and not defineFastFlag2 and self.uiGroupHelper then
				self.uiGroupHelper:animateBottomBarOnHeadMoveIfNeeded(
					self.uiElements,
					Vector2.new(rx, ry),
					Vector2.new(rx2, ry2)
				)
			end

			if
				isInExperienceUIVREnabled
				and defineFastFlag
				and (math.abs(ry - ry2) > math.rad(100) or math.abs(rx - rx2) > math.rad(100))
			then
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

function UIManager:prepareGuiToggleAnimationState()
	if self.uiGroupHelper:isTopBarVisible() then
		self.uiGroupHelper:prepareGuiToggleAnimationState(self.uiElements)
	end
end

function UIManager:onShowTopBarChanged()
	if isInExperienceUIVREnabled then
		return
	end
	if not VRService.VREnabled then
		return
	end
	if VRHub and VRHub.ShowTopBar then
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

function UIManager:updateUIGroupsForCurCamera(p, cframe: CFrame?)
	if not VRService.VREnabled then
		return
	end
	for _, uiGroup in pairs(self.uiGroups) do
		if p == nil and uiGroup.draggable then
			local dragBar = uiGroup.dragBar
			dragBar:setCFrame(
				(cframe or workspace.CurrentCamera.CFrame) * uiGroup.positionProps.uiGroupCameraOffSet:ToWorldSpace(
					uiGroup.dragBarOffset
				)
			)
		end
	end

	for k, uiElement in pairs(self.uiElements) do
		if
			(p == nil or p == k)
			and panelExistsInSpace(uiElement) -- inferred equivalent call
			and uiElement.panelPositionProps
			and uiElement.panelPositionProps.cameraFixedPanelProp
		then
			local panelPositionProps = uiElement.panelPositionProps
			local cameraFixedPanelProp = panelPositionProps.cameraFixedPanelProp
			local panelPart = getPanelPart(uiElement) -- inferred equivalent call

			if panelPart == nil then
				return
			end
			local v = cframe or workspace.CurrentCamera.CFrame
			if isInExperienceUIVREnabled and not InExperienceUIVRIXP:isSpatialUICameraTypeFixEnabled() then
				v = self.uiGroupHelper:getGroupCameraCFrameIfPossible(k, self.uiElements)
			end

			panelPart.CFrame = v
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

function UIManager:resetDragAndDrop()
	for _, uiGroup in pairs(self.uiGroups) do
		if uiGroup.draggable and uiGroup.dragBar then
			uiGroup.dragBar:hide()
		end
	end
	self:setUpUiGroups(true)
	self:rescaleUIForCurrentHeadScale()
	self:updateUIGroupsForCurCamera()
end

function UIManager:getAdditionalCameraScaleIfNeeded()
	return if VRService.VREnabled then workspace.CurrentCamera.HeadScale else 1
end

function UIManager:rescaleUIForCurrentHeadScale(p, p2)
	local headScale
	if isInExperienceUIVREnabled then
		headScale = self:getAdditionalCameraScaleIfNeeded()
	else
		headScale = workspace.CurrentCamera.HeadScale
	end

	for _, uiGroup in pairs(self.uiGroups) do
		if p ~= nil then
			continue
		end

		local ratio = headScale / (if defineFastFlag4 then uiGroup.headScale or headScale else uiGroup.headScale)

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
		if isInExperienceUIVREnabled then
			uiGroup.lastCameraCFrame = workspace.CurrentCamera.CFrame
		end
	end

	for k, uiElement in pairs(self.uiElements) do
		if p2 ~= nil and p2 ~= k then
			continue
		end

		local ratio = headScale / (if defineFastFlag4 then uiElement.headScale or headScale else uiElement.headScale)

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
		uiGroupHelper = {},
		stableCameraCache = {},
	}
	if isInExperienceUIVREnabled then
		self.uiGroupHelper = UIGroupHelper.new(false)
		self.stableCameraCache = StableCameraCache.new()
	end
	setmetatable(self, UIManager)

	self:setUpUiGroups()
	self:rescaleUIForCurrentHeadScale()
	self:updateUIGroupsForCurCamera()

	RunService:BindToRenderStep("UIManagerRenderStep", Enum.RenderPriority.Last.Value, function()
		self:step()
	end)

	if not isInExperienceUIVREnabled and VRHub then
		VRHub.ShowTopBarChanged.Event:connect(function()
			self:onShowTopBarChanged()
		end)
	end

	local currentCamera = workspace.CurrentCamera
	currentCamera:GetPropertyChangedSignal("CFrame"):Connect(function()
		if isInExperienceUIVREnabled and InExperienceUIVRIXP:isSpatialUICameraTypeFixEnabled() then
			local result = self.stableCameraCache:updateAndCheckCameraMoved()
			if result then
				self:updateUIGroupsForCurCamera(nil, (self.stableCameraCache:getCurrentStableCameraCFrame()))
			end
		else
			self:updateUIGroupsForCurCamera()
		end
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

function UIManager:getBottomBarVisibility()
	if defineFastFlag3 then
		return nil
	end
	return self.uiGroupHelper:getBottomBarVisibility()
end

function UIManager:isBottomBarInteractionOnAnimationSupported()
	if defineFastFlag3 then
		return false
	end
	return (self.uiGroupHelper:getBottomBarVisibility():get())
end

function UIManager.getInstance()
	if uiManager == nil then
		uiManager = UIManager.new()
	end
	return uiManager
end

return UIManager