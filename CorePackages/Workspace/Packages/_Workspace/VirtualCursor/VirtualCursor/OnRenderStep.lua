local parent = script.Parent

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local GamepadService = game:GetService("GamepadService")
local CoreGui = game:GetService("CoreGui")

local playerGui

local Input = require(parent.Input)
local Interface = require(parent.Interface)
local Properties = require(parent.Properties)
local isCircleContainedInGuiObject = require(parent.isCircleContainedInGuiObject)
local isSelectableGuiObject = require(parent.isSelectableGuiObject)
local RotatePointAroundObject = require(parent.RotatePointAroundObject)

local v = 1

local flag = false

local sin = math.sin
local cos = math.cos

local max = math.max
local min = math.min
local sign = math.sign
local abs = math.abs

local scrollingFrameSet = {}

local foundScrollingFrame
local foundScrollingFrame2
local minValue = math.huge

local function contains(vector, vector_2, vector_3): boolean
	return vector.x >= vector_2.x and vector.y >= vector_2.y and vector.x <= vector_3.x and vector.y <= vector_3.y
end

local function handleScrollingFrame(scrollingFrame, vector, p): boolean
	if not scrollingFrame:IsA("ScrollingFrame") then
		return false
	end
	if not scrollingFrame.ScrollingEnabled then
		return false
	end

	if scrollingFrameSet[scrollingFrame] then
		return false
	end
	scrollingFrameSet[scrollingFrame] = true

	local thumbstick2Vector = Input:GetThumbstick2Vector()
	local product = Properties.ScrollingSpeed * p
	local scrollingRadius = Properties.ScrollingRadius
	local absoluteCanvasSize = scrollingFrame.AbsoluteCanvasSize
	local absoluteSize = scrollingFrame.AbsoluteSize
	local scrollingDirection = scrollingFrame.ScrollingDirection
	local isScrollingDirectionXY = absoluteCanvasSize.X > absoluteSize.X
		and (scrollingDirection == Enum.ScrollingDirection.XY or scrollingDirection == Enum.ScrollingDirection.X)
	local isScrollingDirectionXY2 = absoluteCanvasSize.Y > absoluteSize.Y
		and (scrollingDirection == Enum.ScrollingDirection.XY or scrollingDirection == Enum.ScrollingDirection.Y)

	local absoluteSize2 = scrollingFrame.AbsoluteSize
	local absolutePosition = scrollingFrame.AbsolutePosition
	local angle = scrollingFrame.Rotation / 180 * math.pi

	if abs(thumbstick2Vector.x) > Properties.ThumbstickDeadzone and isScrollingDirectionXY then
		scrollingFrame.CanvasPosition += Vector2.new(thumbstick2Vector.x * product, 0)
	end

	if abs(thumbstick2Vector.y) > Properties.ThumbstickDeadzone and isScrollingDirectionXY2 then
		scrollingFrame.CanvasPosition += Vector2.new(0, thumbstick2Vector.y * product)
	end

	local vector2 = Vector2.new(cos(angle), sin(angle))

	local vector2_2 = Vector2.new(-sin(angle), cos(angle))
	local vector_2 = Vector2.new(vector.X, vector.Y) - absolutePosition

	local x = vector_2:Dot(vector2) - absoluteSize2.X / 2
	local y = vector_2:Dot(vector2_2) - absoluteSize2.Y / 2
	local vector_3 = Vector2.new(abs(x), abs(y)) - absoluteSize2 / 2
	local magnitude = Vector2.new(max(vector_3.x, 0), max(vector_3.y, 0)).Magnitude
	local clamped = min(max(vector_3.x, vector_3.y), 0)

	if abs(clamped + magnitude) < scrollingRadius then
		if abs(vector_3.x) < abs(vector_3.y) and isScrollingDirectionXY then
			scrollingFrame.CanvasPosition += Vector2.new(sign(x) * product, 0)
			Interface:SetArrow(sign(x), 0)
			return true
		elseif abs(vector_3.x) >= abs(vector_3.y) and isScrollingDirectionXY2 then
			scrollingFrame.CanvasPosition += Vector2.new(0, sign(y) * product)
			Interface:SetArrow(0, sign(y))
			return true
		end
	end

	return false
end

local function findClosestOrOccludingGuiObject(_, list, vector, p)
	for _, scrollingFrame in ipairs(list) do
		if handleScrollingFrame(scrollingFrame, vector, p) then
			flag = true
			return
		end

		local selectableGuiObject = isSelectableGuiObject(scrollingFrame)

		if selectableGuiObject and not foundScrollingFrame then
			foundScrollingFrame = scrollingFrame
		end

		if selectableGuiObject then
			local absolutePosition = scrollingFrame.AbsolutePosition
			local position = scrollingFrame.AbsolutePosition + scrollingFrame.AbsoluteSize

			local v = 0
			local vector_2
			if scrollingFrame.AbsoluteRotation ~= 0 then
				vector_2 = RotatePointAroundObject(vector, scrollingFrame)
			else
				vector_2 = vector
			end

			if
				vector_2.x < absolutePosition.x
				or vector_2.y < absolutePosition.y
				or vector_2.x > position.x
				or vector_2.y > position.y
			then
				local dx
				if vector_2.x < absolutePosition.x then
					dx = absolutePosition.x - vector_2.x
				elseif vector_2.x > position.x then
					dx = vector_2.x - position.x
				else
					dx = 0
				end

				local dy
				if vector_2.y < absolutePosition.y then
					dy = absolutePosition.y - vector_2.y
				elseif vector_2.y > position.y then
					dy = vector_2.y - position.y
				else
					dy = 0
				end

				v = math.sqrt(math.pow(dx, 2) + math.pow(dy, 2))
			end

			if v < minValue then
				foundScrollingFrame = scrollingFrame
				minValue = v
			end
		end

		if
			scrollingFrame.Visible
			and scrollingFrame.Active
			and scrollingFrame.Interactable
			and isCircleContainedInGuiObject(
				vector,
				Properties.CursorRadius * Properties.OcclusionRadiusScale,
				scrollingFrame
			)
		then
			foundScrollingFrame2 = scrollingFrame
			return
		end
	end
end

local function handleScrollingInAncestors(foundScrollingFrame, p, vector, p2)
	local parent = foundScrollingFrame.Parent
	while parent and parent ~= p do
		if handleScrollingFrame(parent, vector, p2) then
			flag = true
			return
		end
		parent = parent.Parent
	end
end

local function processCursorPosition(p, selectionRadius, p2)
	table.clear(scrollingFrameSet)
	foundScrollingFrame = nil
	foundScrollingFrame2 = nil
	minValue = math.huge

	local guiInset = GuiService:GetGuiInset()
	p -= guiInset

	if playerGui == nil then
		playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	end

	local guiObjectsInCircle = if playerGui then playerGui:GetGuiObjectsInCircle(p, selectionRadius) else {}
	local guiObjectsInCircle2 = CoreGui:GetGuiObjectsInCircle(p, selectionRadius)

	flag = false

	local list = {
		{ CoreGui, guiObjectsInCircle2 },
		{ playerGui, guiObjectsInCircle },
	}

	for _, item in ipairs(list) do
		local entry = item[1]
		local list2 = item[2]

		findClosestOrOccludingGuiObject(entry, list2, p, p2)

		if flag then
			return nil
		end

		if foundScrollingFrame then
			handleScrollingInAncestors(foundScrollingFrame, entry, p, p2)
		end

		if flag then
			return nil
		end
		if foundScrollingFrame2 and foundScrollingFrame2 ~= foundScrollingFrame then
			handleScrollingInAncestors(foundScrollingFrame2, entry, p, p2)
		end

		if flag then
			return nil
		end

		if foundScrollingFrame2 then
			return foundScrollingFrame
		end
	end

	return foundScrollingFrame
end

local function getMaxSpeed() -- 1 equivalent call inferred from this helper
	local magnitude = GuiService:GetScreenResolution().Magnitude
	return magnitude * Properties.MaxSpeedRelative
end

return function(state, p)
	local vector = GuiService:GetScreenResolution() + GuiService:GetGuiInset()

	local thumbstickVector = Input:GetThumbstickVector()
	local gamepadCursorPosition = GamepadService:GetGamepadCursorPosition()

	local _ = Vector2.new()

	if state.SelectedObject == nil then
		v = 1
		Interface:SetCursorHighlight(false)
	end

	if flag then
		v = Properties.ScrollingSlowDown
	end
	local product = thumbstickVector * getMaxSpeed() * v -- inferred equivalent call

	if product.Magnitude > 0 then
		local position = gamepadCursorPosition + product * p
		local x = math.clamp(position.x, 0, vector.x)
		local y = math.clamp(position.y, 0, vector.y)
		gamepadCursorPosition = Vector2.new(x, y)
	end

	Interface:SetCursorPosition(gamepadCursorPosition)
	GamepadService:SetGamepadCursorPosition(gamepadCursorPosition)
	state.CursorPosition = gamepadCursorPosition

	local foundScrollingFrame = processCursorPosition(gamepadCursorPosition, Properties.SelectionRadius, p)

	if foundScrollingFrame ~= state.PreviouslySelectedObject then
		state.PreviouslySelectedObject = foundScrollingFrame

		Interface:SetCursorHighlight(foundScrollingFrame ~= nil)
		if foundScrollingFrame then
			if foundScrollingFrame ~= state.SelectedObject then
				state.SelectedObject = foundScrollingFrame
				v = Properties.SpeedAdjustmentTarget
			end
		else
			state.SelectedObject = nil
			v = 1
		end

		if state.SelectedObject == nil then
			GuiService.SelectedObject = nil
			GuiService.SelectedCoreObject = nil
		elseif state.SelectedObject:IsDescendantOf(CoreGui) then
			GuiService.SelectedCoreObject = state.SelectedObject
			GuiService.SelectedObject = nil
		elseif state.SelectedObject:IsDescendantOf(playerGui) then
			GuiService.SelectedObject = state.SelectedObject
			GuiService.SelectedCoreObject = nil
		end
	end
end