local Package = script.Parent.Parent

local GuiService = game:GetService("GuiService")
local GamepadService = game:GetService("GamepadService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local VirtualCursorModular = script:FindFirstAncestor("VirtualCursorModular")
local parent = VirtualCursorModular.Parent
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableVirtualCursorMoveAssist = SharedFlags.FFlagEnableVirtualCursorMoveAssist
local FIntVirtualCursorMoveAssistLevel = SharedFlags.FIntVirtualCursorMoveAssistLevel
local FIntVirtualCursorMoveAssistHoverSpeed = SharedFlags.FIntVirtualCursorMoveAssistHoverSpeed
local FFlagVirtualCursorInputSink = SharedFlags.FFlagVirtualCursorInputSink
local FIntVirtualCursorMoveAssistSpeedSizeMinScale = SharedFlags.FIntVirtualCursorMoveAssistSpeedSizeMinScale
local FIntVirtualCursorMoveAssistSpeedSizeMaxScale = SharedFlags.FIntVirtualCursorMoveAssistSpeedSizeMaxScale
local FIntVirtualCursorMoveAssistSpeedSmoothingTimeMs = SharedFlags.FIntVirtualCursorMoveAssistSpeedSmoothingTimeMs

local Properties = require(Package.Properties)

local Util = require(Package.Util)
local GetMaxSpeed = Util.GetMaxSpeed
local GetUsesInputSink = Util.GetUsesInputSink
local IsCircleContainedInGuiObject = Util.IsCircleContainedInGuiObject
local IsScreenSpaceGuiObject = Util.IsScreenSpaceGuiObject
local IsSelectableGuiObject = Util.IsSelectableGuiObject
local IsSinkingGuiObject = Util.IsSinkingGuiObject
local GetPointRotatedAroundObject = Util.GetPointRotatedAroundObject

local cos = math.cos
local sin = math.sin
local abs = math.abs
local max = math.max
local min = math.min
local sign = math.sign

local SelectionController = {}
SelectionController.__index = SelectionController

function SelectionController.new(inputController, cursorController, moveAssistController)
	return setmetatable({
		_isScrolling = false,
		_selectedObject = nil,
		_inputController = inputController,
		_cursorController = cursorController,
		_moveAssistController = moveAssistController,
		_selectionRadius = Properties.SelectionRadius,
		_scrolled = {},
		_hoverSlowdown = 1,
	}, SelectionController)
end

function SelectionController:processScrolling(scrollingFrame, vector: Vector2, p: number): boolean
	if not scrollingFrame:IsA("ScrollingFrame") then
		return false
	end

	if not scrollingFrame.ScrollingEnabled then
		return false
	end

	if self._scrolled[scrollingFrame] then
		return false
	end
	self._scrolled[scrollingFrame] = true

	local scrollVector = self._inputController:GetScrollVector()
	local product = Properties.ScrollingSpeed * p
	local scrollingRadius = Properties.ScrollingRadius
	local absoluteCanvasSize = scrollingFrame.AbsoluteCanvasSize
	local absoluteSize = scrollingFrame.AbsoluteSize
	local scrollingDirection = scrollingFrame.ScrollingDirection
	local isScrollingDirectionXY = absoluteCanvasSize.X > absoluteSize.X
		and (scrollingDirection == Enum.ScrollingDirection.XY or scrollingDirection == Enum.ScrollingDirection.X)
	local isScrollingDirectionXY2 = absoluteCanvasSize.Y > absoluteSize.Y
		and (scrollingDirection == Enum.ScrollingDirection.XY or scrollingDirection == Enum.ScrollingDirection.Y)

	local absolutePosition = scrollingFrame.AbsolutePosition
	local angle = scrollingFrame.Rotation / 180 * math.pi

	if abs(scrollVector.x) > Properties.ThumbstickDeadzone and isScrollingDirectionXY then
		scrollingFrame.CanvasPosition += Vector2.new(scrollVector.x * product, 0)
	end

	if abs(scrollVector.y) > Properties.ThumbstickDeadzone and isScrollingDirectionXY2 then
		scrollingFrame.CanvasPosition += Vector2.new(0, scrollVector.y * product)
	end

	local vector2 = Vector2.new(cos(angle), sin(angle))

	local vector2_2 = Vector2.new(-sin(angle), cos(angle))
	local vector_2 = Vector2.new(vector.X, vector.Y) - absolutePosition

	local x = vector_2:Dot(vector2) - absoluteSize.X / 2
	local y = vector_2:Dot(vector2_2) - absoluteSize.Y / 2
	local vector_3 = Vector2.new(abs(x), abs(y)) - absoluteSize / 2
	local magnitude = Vector2.new(max(vector_3.X, 0), max(vector_3.Y, 0)).Magnitude
	local clamped = min(max(vector_3.X, vector_3.Y), 0)

	if abs(clamped + magnitude) < scrollingRadius then
		if abs(vector_3.X) < abs(vector_3.Y) and isScrollingDirectionXY then
			scrollingFrame.CanvasPosition += Vector2.new(sign(x) * product, 0)
			self._cursorController:SetArrow(sign(x), 0)
			return true
		elseif abs(vector_3.X) >= abs(vector_3.Y) and isScrollingDirectionXY2 then
			scrollingFrame.CanvasPosition += Vector2.new(0, sign(y) * product)
			self._cursorController:SetArrow(0, sign(y))
			return true
		end
	end

	return false
end

function SelectionController:getClosestCandidate(
	items,
	gamepadCursorPosition: Vector2,
	_: number,
	p: number,
	data,
	coreGui
)
	local v
	local v2
	local v3 = math.huge

	if data then
		v = data.closestCandidate
		v2 = data.occludingCandidate
		v3 = data.closestDistance
	end

	local isCoreGui = coreGui ~= nil and coreGui:IsA("CoreGui")

	for _, item in items do
		if self:processScrolling(item, gamepadCursorPosition, p) then
			self._isScrolling = true
			break
		end

		local usesInputSink = false
		if FFlagVirtualCursorInputSink and coreGui ~= nil then
			usesInputSink = GetUsesInputSink(item, isCoreGui)
		end

		if IsSelectableGuiObject(item, if FFlagVirtualCursorInputSink then usesInputSink else nil) then
			local absolutePosition = item.AbsolutePosition
			local position = item.AbsolutePosition + item.AbsoluteSize

			local v4 = 0
			local vector
			if item.AbsoluteRotation ~= 0 then
				vector = GetPointRotatedAroundObject(gamepadCursorPosition, item)
			else
				vector = gamepadCursorPosition
			end

			if
				vector.X < absolutePosition.X
				or vector.Y < absolutePosition.Y
				or vector.X > position.X
				or vector.Y > position.Y
			then
				local dx
				if vector.X < absolutePosition.X then
					dx = absolutePosition.X - vector.X
				elseif vector.X > position.X then
					dx = vector.X - position.X
				else
					dx = 0
				end

				local dy
				if vector.Y < absolutePosition.Y then
					dy = absolutePosition.Y - vector.Y
				elseif vector.Y > position.Y then
					dy = vector.Y - position.Y
				else
					dy = 0
				end

				v4 = math.sqrt(math.pow(dx, 2) + math.pow(dy, 2))
			end

			if v4 < v3 or v == nil then
				v = item
				v3 = v4
			end
		end

		if
			IsSinkingGuiObject(item, if FFlagVirtualCursorInputSink then usesInputSink else nil)
			and IsCircleContainedInGuiObject(
				gamepadCursorPosition,
				Properties.CursorRadius * Properties.OcclusionRadiusScale,
				item
			)
		then
			v2 = item
			break
		end
	end

	return v, v2, v3
end

function SelectionController:getSizeAdaptiveHoverSpeed(selectedObject, p: number, p2: number, p3: number): number
	local v = Properties.CursorRadius * 2
	local ratio = min(selectedObject.AbsoluteSize.X, selectedObject.AbsoluteSize.Y) / v
	local difference = p3 - p2
	local clamped = if difference > 0 then math.clamp((ratio - p2) / difference, 0, 1) else 1
	return p + (1 - p) * clamped
end

function SelectionController:processMoving(p: number)
	local vector = GuiService:GetScreenResolution() + GuiService:GetGuiInset()

	local moveVector = self._inputController:GetMoveVector()
	local gamepadCursorPosition = GamepadService:GetGamepadCursorPosition()

	local v = FFlagEnableVirtualCursorMoveAssist and FIntVirtualCursorMoveAssistLevel > 0

	if v and not self._isScrolling and moveVector.Magnitude >= Properties.MoveAssistMinInputMagnitude then
		local cursorScreenGuiOffset = self._cursorController:GetCursorScreenGuiOffset()
		moveVector = self._moveAssistController:applyMoveAssist(moveVector, {
			cursorPosition = gamepadCursorPosition + cursorScreenGuiOffset,
			strengthMultiplier = FIntVirtualCursorMoveAssistLevel / 100,
			candidates = self:getAssistCandidateList(gamepadCursorPosition, Properties.MoveAssistRadius),
		})
	elseif FFlagEnableVirtualCursorMoveAssist then
		self._moveAssistController:clearDebugSnapshot()
	end

	local product = moveVector * GetMaxSpeed()
	local selectedObject = self._selectedObject

	local product2

	if v then
		local v2
		if FIntVirtualCursorMoveAssistHoverSpeed > 0 then
			v2 = FIntVirtualCursorMoveAssistHoverSpeed / 100
		else
			v2 = Properties.SpeedAdjustmentTarget
		end

		local v3 = FIntVirtualCursorMoveAssistSpeedSizeMinScale / 100
		local v4 = FIntVirtualCursorMoveAssistSpeedSizeMaxScale / 100
		if v3 < v4 and selectedObject ~= nil and not self._isScrolling and IsScreenSpaceGuiObject(selectedObject) then
			v2 = self:getSizeAdaptiveHoverSpeed(selectedObject, v2, v3, v4)
		end

		local v5
		if selectedObject == nil then
			v5 = 1
		elseif self._isScrolling then
			v5 = Properties.ScrollingSlowDown
		else
			v5 = v2
		end

		local v6 = FIntVirtualCursorMoveAssistSpeedSmoothingTimeMs / 1000
		if v6 > 0 then
			local remaining = 1 - math.exp(-p / v6)
			self._hoverSlowdown += (v5 - self._hoverSlowdown) * remaining
			product2 = product * self._hoverSlowdown
		else
			product2 = product * v5
		end
	else
		local v2
		if selectedObject == nil then
			v2 = 1
		elseif self._isScrolling then
			v2 = Properties.ScrollingSlowDown
		else
			v2 = Properties.SpeedAdjustmentTarget
		end
		product2 = product * v2
	end

	if product2.Magnitude > 0 then
		local position = gamepadCursorPosition + product2 * p
		gamepadCursorPosition = Vector2.new(
			math.clamp(position.X, 0, vector.X),
			math.clamp(position.Y, 0, vector.Y)
		)
	end

	self._cursorController:SetPosition(gamepadCursorPosition)
	GamepadService:SetGamepadCursorPosition(gamepadCursorPosition)
end

function SelectionController:getCandidates(vector2: Vector2, radius: number)
	local localPlayer = Players.LocalPlayer
	local playerGui = if localPlayer then localPlayer:FindFirstChildOfClass("PlayerGui") else nil
	local guiObjectsInCircle = if playerGui then playerGui:GetGuiObjectsInCircle(vector2, radius) else {}
	local guiObjectsInCircle2 = CoreGui:GetGuiObjectsInCircle(vector2, radius)

	return { { CoreGui, guiObjectsInCircle2 }, { playerGui, guiObjectsInCircle } }
end

function SelectionController:processAncestors(candidate, p, gamepadCursorPosition: Vector2, p2: number)
	local parent = candidate.Parent
	while parent and parent ~= p do
		if self:processScrolling(parent, gamepadCursorPosition, p2) then
			self._isScrolling = true
			return
		end
		parent = parent.Parent
	end
end

function SelectionController:processCandidates(gamepadCursorPosition: Vector2, selectionRadius: number, p: number)
	local guiInset = GuiService:GetGuiInset()
	gamepadCursorPosition -= guiInset
	local candidates = self:getCandidates(gamepadCursorPosition, selectionRadius)

	local closestCandidate
	local occludingCandidate
	local closestDistance = math.huge
	self._scrolled = {}
	self._isScrolling = false

	for _, candidate in ipairs(candidates) do
		local entry = candidate[1]
		local items = candidate[2]

		closestCandidate, occludingCandidate, closestDistance = self:getClosestCandidate(
			items,
			gamepadCursorPosition,
			selectionRadius,
			p,
			{
				closestCandidate = closestCandidate,
				occludingCandidate = occludingCandidate,
				closestDistance = closestDistance,
			},
			if FFlagVirtualCursorInputSink then entry else nil
		)

		if self._isScrolling then
			return nil, math.huge
		elseif closestCandidate then
			self:processAncestors(closestCandidate, entry, gamepadCursorPosition, p)
		end

		if self._isScrolling then
			return nil, math.huge
		elseif occludingCandidate and occludingCandidate ~= closestCandidate then
			self:processAncestors(occludingCandidate, entry, gamepadCursorPosition, p)
		end

		if self._isScrolling then
			return nil, math.huge
		elseif occludingCandidate then
			return closestCandidate, closestDistance
		end
	end

	return closestCandidate, closestDistance
end

function SelectionController:getAssistCandidateList(vector2: Vector2, moveAssistRadius: number)
	local guiInset = GuiService:GetGuiInset()
	vector2 -= guiInset

	local v = {}
	local guiObjects = {}
	for _, candidate in self:getCandidates(vector2, moveAssistRadius) do
		for _, guiObject in candidate[2] do
			if guiObject:IsA("GuiObject") then
				if candidate[1] == CoreGui then
					table.insert(if FFlagVirtualCursorInputSink then v else guiObjects, guiObject)
				else
					table.insert(guiObjects, guiObject)
				end
			end
		end
	end

	if FFlagVirtualCursorInputSink then
		return self:filterAssistCandidates(v, guiObjects)
	end
	return self:DEPRECATED_filterAssistCandidates(guiObjects)
end

function SelectionController:filterAssistCandidates(p, guiObjects)
	local guiObjects2 = {}

	local guiObjects3 = {}
	local product = Properties.CursorRadius * Properties.OcclusionRadiusScale

	local guiObjects4 = { p, guiObjects }

	for _, guiObjects5 in guiObjects4 do
		for _, guiObject in guiObjects5 do
			local usesInputSink = GetUsesInputSink(guiObject, guiObjects5 == p)

			if IsSelectableGuiObject(guiObject, usesInputSink) then
				local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize * 0.5
				local found = false
				for _, guiObject2 in guiObjects3 do
					if guiObject2 ~= guiObject and IsCircleContainedInGuiObject(position, product, guiObject2) then
						found = true
						break
					end
				end
				if not found then
					table.insert(guiObjects2, guiObject)
				end
			end

			if IsSinkingGuiObject(guiObject, usesInputSink) then
				table.insert(guiObjects3, guiObject)
			end
		end
	end

	return guiObjects2
end

function SelectionController:DEPRECATED_filterAssistCandidates(guiObjects)
	local guiObjects2 = {}

	local guiObjects3 = {}
	local product = Properties.CursorRadius * Properties.OcclusionRadiusScale
	for _, guiObject in guiObjects do
		if IsSelectableGuiObject(guiObject) then
			local position = guiObject.AbsolutePosition + guiObject.AbsoluteSize * 0.5
			local found = false
			for _, guiObject2 in guiObjects3 do
				if guiObject2 ~= guiObject and IsCircleContainedInGuiObject(position, product, guiObject2) then
					found = true
					break
				end
			end
			if not found then
				table.insert(guiObjects2, guiObject)
			end
		end

		if IsSinkingGuiObject(guiObject) then
			table.insert(guiObjects3, guiObject)
		end
	end

	return guiObjects2
end

function SelectionController:onRenderStep(dt: number)
	self:processMoving(dt)
	local gamepadCursorPosition = GamepadService:GetGamepadCursorPosition()

	local closestCandidate = self:processCandidates(gamepadCursorPosition, self._selectionRadius, dt)

	if closestCandidate ~= self._selectedObject then
		local localPlayer = Players.LocalPlayer
		local playerGui = if localPlayer then localPlayer:FindFirstChildOfClass("PlayerGui") else nil

		if closestCandidate then
			self._cursorController:SetHighlight(true)

			if closestCandidate:IsDescendantOf(CoreGui) then
				GuiService.SelectedCoreObject = closestCandidate
				GuiService.SelectedObject = nil
			elseif playerGui and closestCandidate:IsDescendantOf(playerGui) then
				GuiService.SelectedObject = closestCandidate
				GuiService.SelectedCoreObject = nil
			end
		else
			self._cursorController:SetHighlight(false)

			GuiService.SelectedObject = nil
			GuiService.SelectedCoreObject = nil
		end

		self._selectedObject = closestCandidate
	end
end

return SelectionController