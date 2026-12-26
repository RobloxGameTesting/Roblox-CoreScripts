local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Flags = require(Foundation.Utility.Flags)
local PopoverAlign = require(Foundation.Enums.PopoverAlign)
local PopoverSide = require(Foundation.Enums.PopoverSide)
local React = require(parent.React)
local getHardwareSafeAreaInsets = require(Foundation.Components.Sheet.getHardwareSafeAreaInsets)
local positioning = require(script.Parent.positioning)

local Types = require(Foundation.Components.Types)

local function useConnectSignals(instance, propertyNames, ref)
	local ref2 = React.useRef({})

	React.useLayoutEffect(function()
		if instance ~= nil then
			for _, propertyName in propertyNames do
				local propertyChangedSignal
				if typeof(instance) == "Instance" then
					propertyChangedSignal = instance:GetPropertyChangedSignal(propertyName)
				else
					propertyChangedSignal = instance:GetPropertyChangedSignal(propertyName)
				end
				ref2.current[propertyName] = propertyChangedSignal:Connect(if type(ref) == "table" then function()
					ref.current()
				end else ref)
			end
		end

		return function()
			for _, connection in ref2.current do
				connection:Disconnect()
			end
		end
	end, { instance, ref })
end

local function getAnchorVisibilityBounds(screenGui, rect: Rect): Rect
	local screenGui2
	if screenGui:IsA("ScreenGui") then
		screenGui2 = screenGui
	else
		screenGui2 = screenGui:FindFirstAncestorWhichIsA("ScreenGui")
	end
	if not screenGui2 or screenGui2.ScreenInsets ~= Enum.ScreenInsets.DeviceSafeInsets then
		return rect
	end

	local absolutePosition = screenGui2.AbsolutePosition
	local position = absolutePosition + screenGui2.AbsoluteSize
	local function getEdgeMargin(p: number, p2: number, p3: number): number -- 4 equivalent calls inferred from this helper
		return if math.abs(p - p2) < 1 then p3 else 0
	end
	local hardwareSafeAreaInsets = getHardwareSafeAreaInsets()
	return Rect.new(
		rect.Min - Vector2.new(
			getEdgeMargin(rect.Min.X, absolutePosition.X, hardwareSafeAreaInsets.left), -- inferred equivalent call
			getEdgeMargin(rect.Min.Y, absolutePosition.Y, hardwareSafeAreaInsets.top) -- inferred equivalent call
		),
		rect.Max + Vector2.new(
			getEdgeMargin(rect.Max.X, position.X, hardwareSafeAreaInsets.right), -- inferred equivalent call
			getEdgeMargin(rect.Max.Y, position.Y, hardwareSafeAreaInsets.bottom) -- inferred equivalent call
		)
	)
end

local function useFloating(flag: boolean, guiObject, guiObject2, guiObject3, p, p2, value: number?)
	local state, setState = React.useBinding(Vector2.new())
	local state2, setState2 = React.useBinding(true)
	local state3, setState3 = React.useBinding(UDim2.new())
	local state4, setState4 = React.useBinding(Vector2.new())
	local state5, setState5 = React.useBinding(Vector2.new())
	local state6, setState6 = React.useBinding(Vector2.new(0, 0))
	local ref = React.useRef(function() end)
	local ref2 = React.useRef({})
	local ref3 = React.useRef(false)

	local callback = React.useCallback(function()
		if not (flag and guiObject and guiObject2 and guiObject3) then
			setState2(false)
			return
		end

		local absolutePosition = guiObject.AbsolutePosition
		local absoluteSize = guiObject.AbsoluteSize

		local absoluteSize2 = guiObject2.AbsoluteSize

		local absoluteSize3 = guiObject3.AbsoluteSize
		local absolutePosition2 = guiObject3.AbsolutePosition
		local rect = Rect.new(absolutePosition, absolutePosition + absoluteSize)
		local rect2 = Rect.new(absolutePosition2, absolutePosition2 + absoluteSize3)

		if Flags.FoundationPopoverClampOffscreenAnchor then
			if not positioning.isOnScreen(rect, getAnchorVisibilityBounds(guiObject3, rect2)) then
				setState2(false)
				return
			end
		elseif not positioning.isOnScreen(rect, rect2) then
			setState2(false)
			return
		end

		local current = ref2.current
		local rect3
		for _, guiObject4 in current do
			local rect4 = Rect.new(
				guiObject4.AbsolutePosition,
				guiObject4.AbsolutePosition + guiObject4.AbsoluteSize
			)
			if rect3 == nil then
				rect3 = rect4
			else
				rect3 = Rect.new(
					Vector2.new(math.max(rect3.Min.X, rect4.Min.X), math.max(rect3.Min.Y, rect4.Min.Y)),
					Vector2.new(math.min(rect3.Max.X, rect4.Max.X), math.min(rect3.Max.Y, rect4.Max.Y))
				)
			end
		end
		if rect3 and not positioning.isOnScreen(rect, rect3) then
			setState2(false)
			return
		end
		if Flags.FoundationPopoverClampOffscreenAnchor and not positioning.isOnScreen(rect, rect2) then
			rect = positioning.clampRectToScreen(rect, rect2)
		end

		local v = if type(p) == "table" then p.position else p
		local offset = if type(p) == "table" then p.offset else 0
		local v2 = p2

		local offset2 = 0
		if type(p2) == "table" then
			v2 = p2.position
			offset2 = p2.offset
		end

		local v3 = value or 0

		local popoverBounds = positioning.calculatePopoverBounds(v, offset, offset2, v3, absoluteSize2)

		v = positioning.calculateSide(v, rect, rect2, popoverBounds)

		local positions, v4, v5 = positioning.calculatePositions(
			v,
			offset,
			v2,
			offset2,
			rect,
			rect2,
			v3,
			absoluteSize2
		)

		setState3(UDim2.fromOffset(absoluteSize2.X, absoluteSize2.Y))
		setState4(absoluteSize3)
		setState5(v4 + positions)
		setState(positions)
		setState6(v5)
		setState2(true)

		local _absolutePosition = guiObject2.AbsolutePosition
	end, { flag, guiObject, guiObject2, guiObject3, p, p2, value })

	function ref.current()
		if ref3.current then
			return
		end
		ref3.current = true
		task.defer(function()
			ref3.current = false
			callback()
		end)
	end
	useConnectSignals(guiObject, { "AbsolutePosition", "AbsoluteSize" }, ref)
	useConnectSignals(guiObject2, { "AbsoluteSize" }, ref)
	useConnectSignals(guiObject3, { "AbsoluteSize" }, ref)
	React.useLayoutEffect(function()
		if not flag then
			return
		end
		if typeof(guiObject) ~= "Instance" or not guiObject:IsA("GuiObject") then
			return
		end
		local guiObject4 = guiObject
		local ref4 = ref2
		local connections = {}

		local function rebuild()
			for _, connection in connections do
				connection:Disconnect()
			end
			table.clear(connections)

			local current = {}
			local parent = guiObject4.Parent
			while parent and parent:IsA("GuiObject") do
				if parent.ClipsDescendants then
					table.insert(current, parent)
					table.insert(
						connections,
						parent:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
							ref.current()
						end)
					)

					table.insert(
						connections,
						parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
							ref.current()
						end)
					)
				end

				parent = parent.Parent
			end

			ref4.current = current

			if #current > 0 then
				ref.current()
			end
		end

		rebuild()
		local ancestryChangedConnection = guiObject4.AncestryChanged:Connect(rebuild)

		return function()
			ancestryChangedConnection:Disconnect()
			for _, connection in connections do
				connection:Disconnect()
			end
			ref4.current = {}
		end
	end, { guiObject, flag })

	React.useLayoutEffect(function()
		callback()
	end, { callback })

	return state, state2, state3, state5, state4, state6
end

return useFloating