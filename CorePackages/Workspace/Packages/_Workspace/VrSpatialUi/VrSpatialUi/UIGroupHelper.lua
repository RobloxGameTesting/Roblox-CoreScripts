local VrSpatialUi = script:FindFirstAncestor("VrSpatialUi")
local parent = VrSpatialUi.Parent
local AppCommonLib = require(parent.AppCommonLib)
local Observable = require(parent.Observable)

local Constants = require(VrSpatialUi.Constants)
local createUIGroupDragBar = require(VrSpatialUi.createUIGroupDragBar)
local DragBar = require(VrSpatialUi.DragBar)
local UIGroupState = require(VrSpatialUi.UIGroupState)
local PanelManagedAnimatable = require(VrSpatialUi.PanelManagedAnimatable)

local FFlagEnableSpatialUIBottomBarFixPlaceFilter = require(VrSpatialUi.Flags.FFlagEnableSpatialUIBottomBarFixPlaceFilter)

local InExperienceUIVRIXP = require(parent.SharedExperimentDefinition).InExperienceUIVRIXP

local degrees = game:DefineFastInt("SpatialUIRepositionDeviationAngle", 10)
local defineFastFlag = game:DefineFastFlag("SpatialUIEnableCameraCacheFix", false)
local v = math.rad(degrees)

function getUIGroupTypeForPanel(dict, key)
	local v = if key then dict[key] else nil
	if v == nil then
		return nil
	end
	local panelPositionProps = v.panelPositionProps
	if panelPositionProps then
		return panelPositionProps.uiGroup
	end
	return nil
end

function getDragBarSafely(uiGroup)
	if uiGroup and uiGroup.dragBar and uiGroup.draggable then
		return uiGroup.dragBar
	end
	return nil
end

function isTempPanel(p): boolean
	return p == Constants.PanelType.ToolTipsContainer
end

function visitAllPanels(node, callback)
	for k, item in pairs(node) do
		callback(k, item)
	end
end

function visitDraggablePanels(node, name, callback)
	visitAllPanels(node, function(p, p2)
		local panelPositionProps = p2.panelPositionProps
		if
			panelPositionProps
			and not isTempPanel(p)
			and panelPositionProps.cameraFixedPanelProp
			and panelPositionProps.uiGroup == name
		then
			callback(p, panelPositionProps.cameraFixedPanelProp)
		end
	end)
end

function connect(event, callback)
	local connection = event:connect(callback)
	return {
		value = event,
		connection = connection,
	}
end

function disconnect(uiGroupVisibility)
	if uiGroupVisibility.connection then
		uiGroupVisibility.connection:disconnect()
		uiGroupVisibility.connection = nil
	end
end

function setPanelParent(p, parent)
	local enabled = parent ~= nil

	if p.uiType == Constants.SpatialUIType.SpatialUI or p.uiType == Constants.SpatialUIType.SpatialUIRoact then
		local panelObject = p.panelObject
		panelObject.Enabled = enabled

		local adornee = panelObject.Adornee
		adornee.CanCollide = false
		adornee.CanTouch = false
		adornee.Anchored = true
		adornee.Parent = parent
	elseif p.uiType == Constants.SpatialUIType.SpatialUIPartOnly then
		local panelObject = p.panelObject
		panelObject.Parent = parent
	end
end

function setPanelEnabledWithoutReparent(p, enabled: boolean)
	if p.uiType == Constants.SpatialUIType.SpatialUI or p.uiType == Constants.SpatialUIType.SpatialUIRoact then
		local panelObject = p.panelObject
		panelObject.Enabled = enabled

		local adornee = panelObject.Adornee
		adornee.CanCollide = false
		adornee.CanTouch = false
		adornee.Anchored = true
	end
end

function setPanelVisibleState(p, p2, enabled: boolean)
	if FFlagEnableSpatialUIBottomBarFixPlaceFilter and p2 == Constants.PanelType.BottomBar then
		setPanelEnabledWithoutReparent(p, enabled)
	else
		setPanelParent(p, if enabled then workspace else nil)
	end
end

local UIGroupHelper = {}

UIGroupHelper.__index = UIGroupHelper

function UIGroupHelper:setTopBarVisible(value, p)
	self.topBarVisibleValue = connect(value, p)
end

function UIGroupHelper:isTopBarVisible()
	return self.topBarVisibleValue.value:get()
end

function UIGroupHelper:prepareGuiToggleAnimationState(_)
	self:setUIGroupState(UIGroupState.GuiToggleAnimation)
end

function UIGroupHelper:setUIGroupState(uiGroupState)
	self.uiGroupState = uiGroupState
end

function UIGroupHelper:animateBottomBarOnHeadMoveIfNeeded(_, vector: Vector2, vector_2: Vector2)
	if self.uiGroupState ~= UIGroupState.GuiToggleAnimation or self.currentBottomBarAnimatable == nil then
		return
	end
	local x, y = vector.X, vector.Y
	local x2, y2 = vector_2.X, vector_2.Y
	local difference = math.abs(x - x2)
	local difference2 = math.abs(y - y2)
	if difference > v or difference2 > v then
		self.currentBottomBarAnimatable:animateHideIfNeeded(false)
	else
		self.currentBottomBarAnimatable:animateShowIfNeeded()
	end
end

function UIGroupHelper:isGroupVisibleForPanel(p, items)
	local uiGroupType = getUIGroupTypeForPanel(items, p)

	local uiGroupVisibility = if uiGroupType then self.uiGroupVisibilityMap[uiGroupType] else nil

	if uiGroupVisibility then
		return uiGroupVisibility.value:get()
	end
	return true
end

function UIGroupHelper:applyGroupPanelsEnabled(uiGroupType, items, flag: boolean?)
	local uiGroupVisibility = self.uiGroupVisibilityMap[uiGroupType]
	local v = not uiGroupVisibility or uiGroupVisibility.value:get()
	local enabled = self:isTopBarVisible() and v
	if flag and enabled then
		return
	end
	visitAllPanels(items, function(p, p2)
		if not isTempPanel(p) and getUIGroupTypeForPanel(items, p) == uiGroupType then
			setPanelVisibleState(p2, p, enabled)
		end
	end)
end

function UIGroupHelper:updateAllElements(items, p)
	local topBarVisible = self:isTopBarVisible()
	if topBarVisible then
		self:setUIGroupState(UIGroupState.Default)
		if self.currentBottomBarAnimatable then
			self.currentBottomBarAnimatable:reset()
			self.currentBottomBarAnimatable = nil
		end
	end
	self:updateAllDragBar(items, p)
	visitAllPanels(items, function(p, p2)
		local isBottomBar = p == Constants.PanelType.BottomBar
		if topBarVisible then
			if not self:isGroupVisibleForPanel(p, items) then
				setPanelVisibleState(p2, p, false)
			elseif FFlagEnableSpatialUIBottomBarFixPlaceFilter and isBottomBar then
				setPanelEnabledWithoutReparent(p2, true)
			else
				setPanelParent(p2, workspace)
			end
		elseif
			isBottomBar
			and (self.uiGroupState == UIGroupState.GuiToggleAnimation or p2.keepVisibleWhenTopBarHidden)
		then
			if not self.currentBottomBarAnimatable then
				local v = p2.keepVisibleWhenTopBarHidden and self.uiGroupState ~= UIGroupState.GuiToggleAnimation
				self.currentBottomBarAnimatable = PanelManagedAnimatable.create(
					p2.panelObject,
					self.bottomBarVisibility,
					v
				)
				if self.currentBottomBarAnimatable then
					self.currentBottomBarAnimatable:hideAndBlockAnimationUntilLookBackAgain()
				end
			end
			if p2.keepVisibleWhenTopBarHidden then
				if FFlagEnableSpatialUIBottomBarFixPlaceFilter then
					setPanelEnabledWithoutReparent(p2, true)
				else
					setPanelParent(p2, workspace)
				end
			end
		elseif FFlagEnableSpatialUIBottomBarFixPlaceFilter and isBottomBar then
			setPanelEnabledWithoutReparent(p2, false)
		else
			setPanelParent(p2, nil)
		end
	end)
end

function UIGroupHelper:connectPanelVisibility(p, value, items, p2)
	if isTempPanel(p) then
		return
	end
	self:disconnectPanelVisibility(p, items, p2)
	local uiGroupType = getUIGroupTypeForPanel(items, p)
	if not uiGroupType then
		return
	end
	self.uiGroupVisibilityMap[uiGroupType] = connect(value, function()
		self:updateDragBar(p, items, p2)
		self:applyGroupPanelsEnabled(uiGroupType, items)
	end)
	self:updateDragBar(p, items, p2)
	self:applyGroupPanelsEnabled(uiGroupType, items, true)
end

function UIGroupHelper:disconnectPanelVisibility(p, p2, p3)
	if isTempPanel(p) then
		return
	end
	local uiGroupType = getUIGroupTypeForPanel(p2, p)

	local uiGroupVisibility = if uiGroupType then self.uiGroupVisibilityMap[uiGroupType] else nil

	if uiGroupVisibility then
		disconnect(uiGroupVisibility)
		self.uiGroupVisibilityMap[uiGroupType] = nil
		self:updateDragBar(p, p2, p3)
	end
end

function UIGroupHelper:updateDragBar(p, p2, byUiGroupType)
	local uiGroupType = getUIGroupTypeForPanel(p2, p)
	local v = if uiGroupType then byUiGroupType[uiGroupType] else nil
	if not v or not v.dragBar or not v.draggable or isTempPanel(p) then
		return
	end
	local topBarVisible = self:isTopBarVisible()
	local uiGroupVisibility = self.uiGroupVisibilityMap[uiGroupType]

	local valueValue = if uiGroupVisibility then topBarVisible and uiGroupVisibility.value:get() else false

	if valueValue then
		v.dragBar:show()
	else
		v.dragBar:hide()
	end
end

function UIGroupHelper:updateAllDragBar(items, p)
	for k, _ in pairs(items) do
		self:updateDragBar(k, items, p)
	end
end

function UIGroupHelper:createUIGroup(object, name, uiContainerSize: Vector2, positionProps, items, flag: boolean?)
	local cframe = Constants.UIGROUP_INITITIAL_ROTATION_MAP[name]
	local uiGroup = self.uiGroups[name]
	local dragBarSafely = getDragBarSafely(uiGroup)
	if flag and cframe and dragBarSafely and dragBarSafely:isEverDragged() then
		visitDraggablePanels(items, name, function(_, p)
			uiGroup.dragBarOffset *= cframe
			p.uiGroupElementOffset *= cframe
		end)
	end
	local uiGroup2, uiGroupDragBar
	uiGroupDragBar = createUIGroupDragBar({
		name = name,
		dragFunction = function(_, _, _, _, _)
			object:dragUiGroupStep(name)
		end,
		dragStartFunction = function(_, _, _, _, _, _, _)
			if cframe and uiGroup2 and uiGroupDragBar and not uiGroupDragBar:isEverDragged() then
				uiGroupDragBar:setCFrame(uiGroupDragBar:getCFrame() * cframe:Inverse())
				uiGroup2.dragBarOffset = uiGroup2.dragBarOffset * cframe:Inverse()
				visitDraggablePanels(items, name, function(_, p)
					p.uiGroupElementOffset *= cframe:Inverse()
				end)
			end
			object:dragUiGroupStart(name)
		end,
		dragEndFunction = function(_)
			object:dragUiGroupEnd(name)
		end,
		dragBarPartSize = Constants.DRAG_BAR_SIZE,
	})
	uiGroupDragBar:hide()
	uiGroup2 = {
		positionProps = positionProps,
		uiContainerSize = uiContainerSize,
		draggable = InExperienceUIVRIXP:isDraggingAllowed(),
		dragBar = uiGroupDragBar,
		dragBarOffset = Constants.UIGROUP_DRAGBAR_OFFSET_MAP[name],
		headScale = 1,
	}
	self.uiGroups[name] = uiGroup2
	return uiGroup2
end

function UIGroupHelper:checkAndGetUIGroupTypeForTempPanel(p, p2)
	return if isTempPanel(p) then getUIGroupTypeForPanel(p2, p) else nil
end

function UIGroupHelper:getGroupCameraCFrameIfPossible(p, p2)
	local cframe = workspace.CurrentCamera.CFrame
	if defineFastFlag and isTempPanel(p) then
		local uiGroupType = getUIGroupTypeForPanel(p2, p)
		if uiGroupType ~= nil and self.uiGroups[uiGroupType].lastCameraCFrame then
			cframe = self.uiGroups[uiGroupType].lastCameraCFrame
		end
	end
	return cframe
end

function UIGroupHelper:getBottomBarVisibility()
	return self.bottomBarVisibility
end

function UIGroupHelper.new(flag: boolean)
	local self = {
		uiGroupVisibilityMap = {},
		topBarVisibleValue = { value = Observable.ObservableValue.new(flag) },
		uiGroups = {},
		uiGroupState = UIGroupState.Default,
		bottomBarVisibility = Observable.ObservableValue.new(true),
		currentBottomBarAnimatable = nil,
	}
	setmetatable(self, UIGroupHelper)
	return self
end

return UIGroupHelper