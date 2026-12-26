local ModelViewport = script:FindFirstAncestor("ModelViewport")
local parent = ModelViewport.Parent

local React = require(parent.React)

local Constants = require(ModelViewport.Constants)
local MouseDragKind = require(ModelViewport.Enums.MouseDragKind)
local Types = require(ModelViewport.Types)
local ViewportInputTypes = require(ModelViewport.ViewportInputTypes)
local ViewportUserInputSubscriptions = require(ModelViewport.ViewportUserInputSubscriptions)

local function useViewportPointerInput(current)
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(nil)

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(false)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(0)

	local ref7 = React.useRef({})

	local ref8 = React.useRef({})

	local ref9 = React.useRef(nil)

	local ref10 = React.useRef(false)
	local ref11 = React.useRef(0)
	local ref12 = React.useRef(Vector2.zero)
	local ref13 = React.useRef(false)

	local ref14 = React.useRef(false)

	local callback = React.useCallback(function()
		if ref13.current then
			ref13.current = false
			ref.current.onEnded()
		end
	end, {})

	local callback2 = React.useCallback(function(flag: boolean, p)
		local current = ref5.current
		ref5.current = p.Position
		if not current then
			return
		end

		local refCurrent = ref.current
		local vector2 = Vector2.new(p.Position.X - current.X, p.Position.Y - current.Y)
		if not refCurrent.enabled or vector2 == Vector2.zero then
			return
		end

		if flag then
			if refCurrent.canPan then
				ref13.current = true
				refCurrent.onPan(vector2)
			end
		elseif refCurrent.canRotate then
			ref13.current = true
			refCurrent.onRotate(vector2)
		end
	end, {})

	local callback3 = React.useCallback(function()
		ref4.current = false
		ref9.current = nil
		ref5.current = nil
	end, {})

	local callback4 = React.useCallback(function()
		ref2.current = nil
		ref3.current = nil
		ref5.current = nil
		callback()
	end, { callback })

	local callback5 = React.useCallback(function(input)
		return ref2.current ~= nil and input.UserInputType == ref3.current
	end, {})

	local callback6 = React.useCallback(function(current)
		local refCurrent = ref2.current
		if refCurrent then
			if ViewportInputTypes.isMouseMovement(current) then
				callback2(refCurrent == MouseDragKind.Pan, current)
			end
			return
		end

		if ref4.current and ref6.current == 1 and current == ref9.current then
			callback2(false, current)
		end
	end, { callback2 })

	React.useEffect(function()
		local connection = ViewportUserInputSubscriptions.connectInputChanged(function(p)
			ref14.current = true
			callback6(p)
		end)

		return function()
			connection:Disconnect()
		end
	end, { callback6 })

	React.useEffect(function()
		local connection = ViewportUserInputSubscriptions.connectInputEnded(function(key)
			if callback5(key) then
				callback4()
				return
			end

			if ref8.current[key] then
				ref8.current[key] = nil
				return
			end
			if not ViewportInputTypes.isTouch(key) or not ref7.current[key] then
				return
			end
			ref7.current[key] = nil
			ref6.current = math.max(0, ref6.current - 1)
			if ref6.current == 0 then
				ref10.current = false
				callback3()
				callback()
			elseif ref6.current > 1 then
				callback3()
			else
				local current = next(ref7.current)
				if current then
					ref4.current = true
					ref9.current = current
					ref5.current = current.Position
				end
			end
		end)

		return function()
			connection:Disconnect()
		end
	end, { callback4, callback5, callback3, callback })

	React.useEffect(function()
		local connection = ViewportUserInputSubscriptions.connectWindowFocusReleased(function()
			callback4()
			ref6.current = 0
			table.clear(ref7.current)
			table.clear(ref8.current)
			ref10.current = false
			callback3()
			callback()
		end)

		return function()
			connection:Disconnect()
		end
	end, { callback4, callback3, callback })

	React.useEffect(function()
		return function()
			ref2.current = nil
			ref3.current = nil
			ref6.current = 0
			table.clear(ref7.current)
			table.clear(ref8.current)
			ref10.current = false
			callback3()
			callback()
		end
	end, { callback3, callback })

	local onInputBegan = React.useCallback(function(_, current)
		local refCurrent = ref.current
		if not refCurrent.enabled then
			return
		end

		local flag = ref2.current == nil and ref6.current == 0

		if ViewportInputTypes.isPrimaryPointer(current) then
			if refCurrent.canRotate and flag then
				ref2.current = MouseDragKind.Rotate
				ref3.current = current.UserInputType
				ref5.current = current.Position
			end
			return
		end

		if ViewportInputTypes.isPanPointer(current) then
			if refCurrent.canPan and flag then
				ref2.current = MouseDragKind.Pan
				ref3.current = current.UserInputType
				ref5.current = current.Position
			end
			return
		end

		if not ViewportInputTypes.isTouch(current) then
			return
		end

		if ref2.current then
			ref8.current[current] = true
			return
		end

		if ref8.current[current] or ref7.current[current] then
			return
		end

		ref7.current[current] = true
		ref6.current += 1
		if ref6.current > 1 then
			callback3()
			return
		end

		ref4.current = true
		ref9.current = current
		ref5.current = current.Position
	end, { callback3 })

	local onInputChanged = React.useCallback(function(_, p)
		if not ViewportInputTypes.isMouseWheel(p) then
			callback6(p)
			return
		end

		local current = ref.current
		if current.enabled and current.canZoom then
			current.onZoom(p.Position.Z)
			ref13.current = true

			if ref2.current == nil and ref6.current == 0 then
				callback()
			end
		end
	end, { callback6, callback })

	local onInputEnded = React.useCallback(function(_, p)
		if callback5(p) or ref2.current and not ref14.current and ViewportInputTypes.isMouseMovement(p) then
			callback4()
		end
	end, { callback5, callback4 })

	local onTouchPinch = React.useCallback(
		function(_, list, _: number, _: number, userInputState)
			local current = ref.current
			if not current.enabled or #list < 2 then
				return
			end

			local distance = (list[1] - list[2]).Magnitude
			local current2 = (list[1] + list[2]) / 2
			if userInputState == Enum.UserInputState.Begin then
				ref10.current = ref2.current == nil and ref6.current > 0 and next(ref8.current) == nil
				if not ref10.current then
					return
				end
				ref11.current = distance
				ref12.current = current2
				callback3()
				return
			end
			if not ref10.current then
				return
			end

			local difference = distance - ref11.current
			local difference2 = current2 - ref12.current
			ref11.current = distance
			ref12.current = current2

			if current.canZoom and difference ~= 0 then
				ref13.current = true

				current.onZoom(difference / Constants.PinchPixelsPerZoomStep)
			end
			if current.canPan and difference2 ~= Vector2.zero then
				ref13.current = true
				current.onPan(difference2)
			end
		end,
		{ callback3 }
	)

	return React.useMemo(function()
		return {
			onInputBegan = onInputBegan,
			onInputChanged = onInputChanged,
			onInputEnded = onInputEnded,
			onTouchPinch = onTouchPinch,
		}
	end, { onInputBegan, onInputChanged, onInputEnded, onTouchPinch })
end

return useViewportPointerInput