local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local React = require(parent.React)
local Responsive = require(parent.Responsive)
local TextOverlayPreviewGestureUtils = require(MomentsCommon.Utils.TextOverlayPreviewGestureUtils)

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

local function shapeScale(current: number, p: number): number -- 2 equivalent calls inferred from this helper
	local v = if p >= 1 then (p - 1) ^ 1.5 + 1 else 1 - (1 - p) ^ 1.5
	return math.max(0.3, current * v)
end

local function touchesStartOnOverlay(p, guiObject) -- 2 equivalent calls inferred from this helper
	if guiObject == nil then
		return false
	end
	return TextOverlayPreviewGestureUtils.touchGestureStartsOnOverlay(
		p,
		guiObject.AbsolutePosition,
		guiObject.AbsoluteSize
	)
end

local function useTextOverlayPreviewGestures(data)
	local userInputService = data.userInputService or UserInputService
	local guiService = data.guiService or GuiService
	local deviceInsets = Responsive.useDeviceInsets()

	local ref = useRef(data.scale)
	ref.current = data.scale
	local ref2 = useRef(data.rotation)
	ref2.current = data.rotation
	local ref3 = useRef(data.onScaleChanged)
	ref3.current = data.onScaleChanged
	local ref4 = useRef(data.onRotationChanged)
	ref4.current = data.onRotationChanged

	local ref5 = useRef(1)
	local ref6 = useRef(0)
	local ref7 = useRef(0)
	local ref8 = useRef(0)
	local ref9 = useRef(false)
	local ref10 = useRef(false)

	local callback = useCallback(function()
		local guiInset = guiService:GetGuiInset()
		return guiInset + Vector2.new(deviceInsets.left, deviceInsets.top)
	end, { deviceInsets, guiService })

	local callback2 = useCallback(function()
		local current = if data.containerRef then data.containerRef.current else nil
		if current == nil then
			return nil
		end
		return current.AbsolutePosition + current.AbsoluteSize / 2
	end, { data.containerRef })

	local isTouch = data.enabled and data.selected == true and data.preferredInput == Responsive.Input.Touch
	local isPointer = data.enabled and data.selected == true and data.preferredInput == Responsive.Input.Pointer

	useEffect(function()
		if not isTouch then
			return nil
		end

		local function overlayContainer() -- 2 equivalent calls inferred from this helper
			return if data.containerRef then data.containerRef.current else nil
		end

		local touchPinchConnection = userInputService.TouchPinch:Connect(function(...)
			local v, v2, _, userInputState = ...
			local current = ref3.current
			if userInputState == Enum.UserInputState.Begin then
				ref9.current = false
				if current == nil or not touchesStartOnOverlay(v, overlayContainer()) then -- inferred equivalent call
					return
				end
				ref5.current = ref.current
				ref9.current = true
			elseif userInputState == Enum.UserInputState.Change then
				if #v < 2 then
					ref9.current = false
				elseif ref9.current and current then
					current(shapeScale(ref5.current, v2)) -- inferred equivalent call
				end
			else
				ref9.current = false
			end
		end)

		local touchRotateConnection = userInputService.TouchRotate:Connect(function(...)
			local v, _, _, userInputState = ...
			local current = ref4.current
			local touchLineAngleDegrees = TextOverlayPreviewGestureUtils.getTouchLineAngleDegrees(v)
			if userInputState == Enum.UserInputState.Begin then
				ref10.current = false
				if
					current == nil
					or touchLineAngleDegrees == nil
					or not touchesStartOnOverlay(v, overlayContainer()) -- inferred equivalent call
				then
					return
				end

				ref7.current = ref2.current
				ref8.current = touchLineAngleDegrees
				ref10.current = true
			elseif userInputState == Enum.UserInputState.Change then
				if touchLineAngleDegrees == nil then
					ref10.current = false
				elseif ref10.current and current then
					ref7.current += TextOverlayPreviewGestureUtils.getTouchRotationStepDegrees(
						ref8.current,
						touchLineAngleDegrees
					)
					ref8.current = touchLineAngleDegrees
					current(ref7.current)
				end
			else
				ref10.current = false
			end
		end)

		return function()
			touchPinchConnection:Disconnect()
			touchRotateConnection:Disconnect()
			ref9.current = false
			ref10.current = false
		end
	end, { isTouch, data.containerRef, userInputService })

	local ref11 = useRef(nil)
	local ref12 = useRef(false)
	local ref13 = useRef(1)
	local ref14 = useRef(0)
	local ref15 = useRef(nil)
	local ref16 = useRef(nil)

	local callback3 = useCallback(function()
		ref11.current = nil
		ref12.current = false
		if ref15.current then
			ref15.current:Disconnect()
			ref15.current = nil
		end
		if ref16.current then
			ref16.current:Disconnect()
			ref16.current = nil
		end
	end, {})

	local callback4 = useCallback(function(current: string)
		if not isPointer then
			return
		end
		callback3()
		ref11.current = current
		ref12.current = true
		ref5.current = ref.current
		ref6.current = ref2.current

		ref15.current = userInputService.InputChanged:Connect(function(_)
			if ref11.current == nil then
				return
			end
			local vector = callback2()
			if vector == nil then
				return
			end

			local vector_2 = userInputService:GetMouseLocation() - callback()

			if ref12.current then
				ref13.current = math.max((vector_2 - vector).Magnitude, 1)
				ref14.current = math.atan2(vector_2.Y - vector.Y, vector_2.X - vector.X)
				ref12.current = false
				return
			end
			if ref11.current == "resize" then
				local current = ref3.current
				if current then
					current(shapeScale(ref5.current, (vector_2 - vector).Magnitude / ref13.current)) -- inferred equivalent call
				end
			else
				local current = ref4.current
				if current then
					local v = math.atan2(vector_2.Y - vector.Y, vector_2.X - vector.X)
					current(ref6.current + math.deg(v - ref14.current))
				end
			end
		end)

		ref16.current = userInputService.InputEnded:Connect(function()
			if #userInputService:GetMouseButtonsPressed() == 0 then
				callback3()
			end
		end)
	end, { isPointer, callback2, callback, callback3, userInputService })

	useEffect(function()
		if not isPointer then
			callback3()
		end
		return function()
			callback3()
		end
	end, { isPointer, callback3 })

	local onResizeHandleInputBegan = useCallback(function(_)
		callback4("resize")
	end, { callback4 })
	local onRotateHandleInputBegan = useCallback(function(_)
		callback4("rotate")
	end, { callback4 })

	return {
		onResizeHandleInputBegan = onResizeHandleInputBegan,
		onRotateHandleInputBegan = onRotateHandleInputBegan,
	}
end

return useTextOverlayPreviewGestures