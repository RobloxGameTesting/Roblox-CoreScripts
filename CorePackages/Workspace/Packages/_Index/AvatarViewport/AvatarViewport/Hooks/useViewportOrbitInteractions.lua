local AvatarViewport = script:FindFirstAncestor("AvatarViewport")
local parent = AvatarViewport.Parent

local React = require(parent.React)

local CameraMath = require(AvatarViewport.CameraMath)
local GetFIntAvatarViewportDegreesPerPixel = require(AvatarViewport.Flags.GetFIntAvatarViewportDegreesPerPixel)
local Types = require(AvatarViewport.Types)
local ViewportInputTypes = require(AvatarViewport.ViewportInputTypes)
local ViewportUserInputSubscriptions = require(AvatarViewport.ViewportUserInputSubscriptions)

local function useViewportOrbitInteractions(data)
	local v = data.enabled == nil or data.enabled
	local degreesPerPixel = data.degreesPerPixel or GetFIntAvatarViewportDegreesPerPixel()
	local pinchDeltaToZoomDelta = data.pinchDeltaToZoomDelta or CameraMath.PINCH_DELTA_TO_ZOOM_DELTA

	local clampedYRotDeg = CameraMath.clampYRotDeg(data.initialYRotDeg or 0)
	local yRotDeg, setYRotDeg = React.useState(clampedYRotDeg)
	local ref = React.useRef(clampedYRotDeg)

	local ref2 = React.useRef(false)
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(0)

	local ref6 = React.useRef({})

	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(1)

	local ref9 = React.useRef(data.distanceScale)
	local ref10 = React.useRef(data.onYRotDegChanged)
	local ref11 = React.useRef(data.onDistanceScaleChanged)
	local ref12 = React.useRef(data.onCameraUpdateRequested)
	ref10.current = data.onYRotDegChanged
	ref11.current = data.onDistanceScaleChanged
	ref12.current = data.onCameraUpdateRequested

	React.useEffect(function()
		ref9.current = CameraMath.clampDistanceScale(data.distanceScale)
	end, { data.distanceScale })

	local callback = React.useCallback(
		function(current: number, p)
			ref.current = current
			if p and p.syncReactState then
				setYRotDeg(current)
			end
			if p and p.notifyParent == true and ref10.current then
				ref10.current(current)
			end
			if ref12.current then
				ref12.current()
			end
		end,
		{}
	)

	local ref13 = React.useRef(clampedYRotDeg)
	local ref14 = React.useRef(nil)

	local callback2 = React.useCallback(function()
		local current = ref.current
		if current == ref13.current then
			return
		end
		ref13.current = current
		setYRotDeg(current)
		if ref10.current then
			ref10.current(current)
		end
	end, {})
	ref14.current = callback2

	local resetYaw = React.useCallback(function(p: number?)
		local current = CameraMath.clampYRotDeg(p or data.initialYRotDeg or 0)
		ref13.current = current
		callback(current, { syncReactState = true })
	end, { callback, data.initialYRotDeg })

	local applyZoomGesture = React.useCallback(function(p: number)
		local current = CameraMath.adjustDistanceScaleByZoomGesture(ref9.current, p)
		if current == ref9.current then
			return
		end
		ref9.current = current
		if ref11.current then
			ref11.current(current)
		end
		if ref12.current then
			ref12.current()
		end
	end, {})

	local callback3 = React.useCallback(function(p)
		if ref5.current > 1 or not ref2.current or not v then
			return
		end

		local current = ref4.current
		if not current then
			ref4.current = p.Position
			return
		end

		local dx = p.Position.X - current.X
		ref4.current = p.Position

		local clampedYRotDeg = CameraMath.clampYRotDeg(ref.current - dx * degreesPerPixel)

		callback(clampedYRotDeg, { syncReactState = false, notifyParent = false })
	end, { v, degreesPerPixel, callback })

	local applyYawDelta = React.useCallback(function(x: number)
		if not v then
			return
		end
		local clampedYRotDeg = CameraMath.clampYRotDeg(ref.current + x)
		callback(clampedYRotDeg, { syncReactState = false, notifyParent = false })
	end, { v, callback })

	React.useEffect(function()
		if ref2.current then
			return
		end
		resetYaw(clampedYRotDeg)
	end, { clampedYRotDeg, resetYaw })

	React.useEffect(function()
		local connection = ViewportUserInputSubscriptions.connectInputChanged(function(current)
			if ref3.current then
				if ViewportInputTypes.isMouseMovement(current) then
					callback3(current)
				end
				return
			end

			if
				ref2.current
				and ref5.current == 1
				and ViewportInputTypes.isTouch(current)
				and current == ref7.current
			then
				callback3(current)
			end
		end)

		local connection2 = ViewportUserInputSubscriptions.connectInputEnded(function(key)
			if ViewportInputTypes.isPrimaryPointerEnded(key) then
				if not ref3.current then
					return
				end
				ref3.current = false
				ref2.current = false
				ref4.current = nil
				if ref14.current then
					ref14.current()
				end
				return
			end

			if ViewportInputTypes.isTouch(key) then
				if not ref6.current[key] then
					return
				end
				ref6.current[key] = nil
				ref5.current = math.max(0, ref5.current - 1)
				if ref5.current == 0 then
					ref2.current = false
					ref7.current = nil
					ref4.current = nil
					if ref14.current then
						ref14.current()
					end
				elseif ref5.current > 1 then
					ref2.current = false
					ref7.current = nil
					ref4.current = nil
				end
			end
		end)

		return function()
			connection:Disconnect()
			connection2:Disconnect()
			ref3.current = false
			ref2.current = false
			ref4.current = nil
			ref5.current = 0
			table.clear(ref6.current)
			ref7.current = nil
		end
	end, { callback3 })

	local onTouchPinch = React.useCallback(
		function(_, list, _: number, _: Vector2, userInputState)
			if not v or #list < 2 then
				return
			end
			if userInputState == Enum.UserInputState.Begin then
				ref8.current = (list[1] - list[2]).Magnitude
				ref2.current = false
				ref7.current = nil
				ref4.current = nil
				return
			end

			local distance = (list[1] - list[2]).Magnitude
			local difference = distance - ref8.current
			ref8.current = distance
			applyZoomGesture(difference * pinchDeltaToZoomDelta)
		end,
		{ v, applyZoomGesture, pinchDeltaToZoomDelta }
	)

	local onInputBegan = React.useCallback(function(_, current)
		if not v then
			return
		end

		if ViewportInputTypes.isPrimaryPointerBegan(current) then
			ref3.current = true
			ref2.current = true
			ref4.current = current.Position
			return
		end

		if not ViewportInputTypes.isTouch(current) then
			return
		end

		if ref6.current[current] then
			return
		end

		ref6.current[current] = true
		ref5.current += 1
		if ref5.current > 1 then
			ref2.current = false
			ref7.current = nil
			ref4.current = nil
			return
		end

		ref2.current = true
		ref7.current = current
		ref4.current = current.Position
	end, { v })

	local onInputChanged = React.useCallback(function(_, p)
		if ViewportInputTypes.isMouseWheel(p) then
			applyZoomGesture(p.Position.Z)
			return
		end

		if ref3.current then
			return
		end

		if ref2.current and ref5.current >= 1 and ViewportInputTypes.isTouch(p) then
			return
		end

		callback3(p)
	end, { callback3, applyZoomGesture })

	local onInputEnded = React.useCallback(function(_, p)
		if ViewportInputTypes.isPrimaryPointerEnded(p) then
			ref3.current = false
			ref2.current = false
			ref4.current = nil
			if ref14.current then
				ref14.current()
			end
		end
	end, {})

	return {
		yRotDeg = yRotDeg,
		yRotDegRef = ref,
		distanceScaleRef = ref9,
		resetYaw = resetYaw,
		commitYaw = callback2,
		applyYawDelta = applyYawDelta,
		applyZoomGesture = applyZoomGesture,
		inputHandlers = {
			onInputBegan = onInputBegan,
			onInputChanged = onInputChanged,
			onInputEnded = onInputEnded,
			onTouchPinch = onTouchPinch,
		},
	}
end

return useViewportOrbitInteractions