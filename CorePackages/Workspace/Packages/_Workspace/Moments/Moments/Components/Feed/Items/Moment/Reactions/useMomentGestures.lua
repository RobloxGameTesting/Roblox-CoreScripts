local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)

local useEventConnection = ReactUtils.useEventConnection

local function isActivationInput(current): boolean -- 2 equivalent calls inferred from this helper
	return current.UserInputType == Enum.UserInputType.MouseButton1 or current.UserInputType == Enum.UserInputType.Touch
end

local function withinDistance(vector2: Vector2, current: Vector2, movementThreshold: number): boolean -- 4 equivalent calls inferred from this helper
	return (vector2 - current).Magnitude <= movementThreshold
end

local function containsPoint(current, mouseLocation: Vector2): boolean -- 1 equivalent call inferred from this helper
	local absolutePosition = current.AbsolutePosition
	local position = absolutePosition + current.AbsoluteSize
	return mouseLocation.X >= absolutePosition.X
		and mouseLocation.X <= position.X
		and mouseLocation.Y >= absolutePosition.Y
		and mouseLocation.Y <= position.Y
end

local function useMomentGestures(flag: boolean, current, callback, data)
	local ref = React.useRef(nil)

	local ref2 = React.useRef(current)
	ref2.current = current

	local fn = callback or os.clock

	local ref3 = React.useRef(0)
	local ref4 = React.useRef(Vector2.zero)
	local ref5 = React.useRef(0)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(nil)
	local ref9 = React.useRef(false)
	local ref10 = React.useRef(false)
	local ref11 = React.useRef(nil)
	local ref12 = React.useRef(false)
	local ref13 = React.useRef(false)
	local movementThreshold = if data ~= nil and data.movementThreshold ~= nil then data.movementThreshold else 50

	local longPressThreshold = if data ~= nil and data.longPressThreshold ~= nil then data.longPressThreshold else 0.5

	local scrollingFrameRef = if data ~= nil then data.scrollingFrameRef else nil
	local cancellationSignal = if data ~= nil then data.cancellationSignal else nil
	local cancelWhenInactive = data ~= nil and data.cancelWhenInactive == true
	local cancelOnUserScroll = data ~= nil and data.cancelOnUserScroll == true

	local callback2 = React.useCallback(function()
		if not ref10.current then
			return
		end
		ref10.current = false
		local onLongPressCancel = ref2.current.onLongPressCancel
		if onLongPressCancel then
			onLongPressCancel()
		end
	end, {})

	local callback3 = React.useCallback(function()
		callback2()
		ref8.current = nil
		ref11.current = nil
		ref12.current = false
		ref13.current = false
		ref9.current = false
		ref5.current = 0
		if ref6.current then
			task.cancel(ref6.current)
			ref6.current = nil
		end
		if ref7.current then
			task.cancel(ref7.current)
			ref7.current = nil
		end
	end, {})

	local onInputBegan = React.useCallback(function(current)
		if not flag or not isActivationInput(current) then -- inferred equivalent call
			return
		end

		ref8.current = current
		ref9.current = false
		ref12.current = false
		ref13.current = false

		local current2 = fn()
		local vector2 = Vector2.new(current.Position.X, current.Position.Y)
		ref11.current = vector2

		local flag2 = current2 - ref3.current <= 0.25
		local withinDistance2 = withinDistance(vector2, ref4.current, 50) -- inferred equivalent call
		if flag2 and withinDistance2 then
			ref5.current += 1
		else
			ref5.current = 1
		end
		ref3.current = current2
		ref4.current = vector2

		if ref5.current >= 2 and ref7.current then
			task.cancel(ref7.current)
			ref7.current = nil
		end

		if ref6.current then
			task.cancel(ref6.current)
		end
		callback2()
		ref10.current = true
		local onLongPressStart = ref2.current.onLongPressStart
		if onLongPressStart then
			onLongPressStart()
		end
		ref6.current = task.delay(longPressThreshold, function()
			if not flag then
				return
			end
			if ref8.current == current and not ref9.current then
				ref9.current = true
				ref10.current = false
				local onLongPress = ref2.current.onLongPress
				if onLongPress then
					onLongPress()
				end
			end
		end)
	end, { flag, fn, longPressThreshold, callback2 })

	local onInputChanged = React.useCallback(
		function(input)
			local current = ref8.current
			local refCurrent = ref11.current
			local current2 = if scrollingFrameRef ~= nil then scrollingFrameRef.current else nil
			if cancelOnUserScroll and current2 ~= nil then
				local userInputType = input.UserInputType
				local vector2 = Vector2.new(input.Position.X, input.Position.Y)
				local flag2 = userInputType == Enum.UserInputType.Touch and input == current
				local isMouseButton1 = userInputType == Enum.UserInputType.MouseMovement
					and current ~= nil
					and current.UserInputType == Enum.UserInputType.MouseButton1
				local v = current ~= nil
					and refCurrent ~= nil
					and (flag2 or isMouseButton1)
					and not withinDistance(vector2, refCurrent, 2) -- inferred equivalent call
				local v2 = userInputType == Enum.UserInputType.MouseWheel
					and containsPoint(current2, UserInputService:GetMouseLocation()) -- inferred equivalent call
				local hasOnLongPress = ref6.current ~= nil and ref2.current.onLongPress ~= nil
				if v and hasOnLongPress and withinDistance(vector2, refCurrent, 10) then -- inferred equivalent call
					ref13.current = true
					ref5.current = 0
					if ref7.current then
						task.cancel(ref7.current)
						ref7.current = nil
					end
				elseif v or v2 then
					callback3()
					return
				end
			end
			if not flag or current == nil then
				return
			end

			if input.UserInputType == Enum.UserInputType.Touch and input ~= current then
				return
			end
			if
				refCurrent ~= nil
				and not ref12.current
				and not withinDistance(Vector2.new(input.Position.X, input.Position.Y), refCurrent, movementThreshold) -- inferred equivalent call
			then
				ref12.current = true
				if ref6.current then
					task.cancel(ref6.current)
					ref6.current = nil
				end
				callback2()
			end
		end,
		{
			flag,
			movementThreshold,
			scrollingFrameRef,
			cancelOnUserScroll,
			callback3,
			callback2,
		}
	)

	useEventConnection(UserInputService.InputChanged, onInputChanged, { onInputChanged })

	local onInputEnded = React.useCallback(function(current)
		if ref8.current ~= current then
			return
		end
		ref8.current = nil

		if ref6.current then
			task.cancel(ref6.current)
			ref6.current = nil
		end
		callback2()

		if ref9.current or ref12.current or ref13.current or not isActivationInput(current) then -- inferred equivalent call
			return
		end

		local onTap = ref2.current.onTap
		if onTap then
			onTap(ref4.current, ref5.current)
		end

		if ref5.current >= 2 then
			if ref7.current then
				task.cancel(ref7.current)
				ref7.current = nil
			end
			ref5.current = 0
			local onDoubleTap = ref2.current.onDoubleTap
			if onDoubleTap then
				onDoubleTap(ref4.current)
			end
		else
			if ref7.current then
				task.cancel(ref7.current)
			end

			local refCurrent = ref4.current
			ref7.current = task.delay(0.25, function()
				ref7.current = nil
				if ref5.current == 1 then
					local onSingleTapConfirmed = ref2.current.onSingleTapConfirmed
					if onSingleTapConfirmed then
						onSingleTapConfirmed(refCurrent)
					end
				end
				ref5.current = 0
			end)
		end
	end, { callback2 })

	useEventConnection(UserInputService.InputEnded, onInputEnded, { onInputEnded })

	React.useEffect(function()
		if cancellationSignal == nil then
			return
		end
		local connection = cancellationSignal:Connect(callback3)
		return function()
			connection:Disconnect()
		end
	end, { cancellationSignal, callback3 })

	React.useEffect(function()
		if cancelWhenInactive and not flag then
			callback3()
		end
	end, { flag, cancelWhenInactive, callback3 })

	React.useEffect(function()
		local current = ref.current
		if current == nil then
			return
		end
		local inputBeganConnection = current.InputBegan:Connect(onInputBegan)
		return function()
			inputBeganConnection:Disconnect()
		end
	end, { onInputBegan })

	React.useEffect(function()
		return function()
			ref10.current = false
			callback3()
		end
	end, { callback3 })

	return {
		ref = ref,
		onInputBegan = onInputBegan,
		onInputChanged = onInputChanged,
		onInputEnded = onInputEnded,
	}
end

return useMomentGestures