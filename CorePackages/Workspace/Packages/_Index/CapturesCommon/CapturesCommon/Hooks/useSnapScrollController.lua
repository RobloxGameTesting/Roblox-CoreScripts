local Package = script.Parent.Parent
local parent = Package.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactUtils = require(parent.ReactUtils)

local NavigationType = require(Package.Enums.NavigationType)

local isPointWithinBounds = require(Package.Utils.isPointWithinBounds)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useEventConnection = ReactUtils.useEventConnection
local useMotor = ReactOtter.useMotor
local useRef = React.useRef
local useState = React.useState

local function useSnapScrollController(flag: boolean, p: number, current: Vector2, max: number)
	local ref = useRef(nil)
	local state, setState = useState(p)
	local ref2 = useRef(nil)
	local ref3 = useRef(false)
	local ref4 = useRef(nil)
	local ref5 = useRef(nil)
	local ref6 = useRef(nil)
	local ref7 = useRef(nil)
	local ref8 = useRef(false)

	local callback = useCallback(function(yOffset)
		if not ref2.current then
			return
		end

		ref2.current.Position = UDim2.new(0.5, 0, 0, yOffset)
	end, {})

	local callback2 = useCallback(function()
		ref3.current = false
	end, {})

	local motor = useMotor((p - 1) * -current.Y, callback, callback2)

	local callback3 = React.useCallback(function(value: number, flag2: boolean?)
		if not flag or not ref2.current or not ref.current or ref3.current or ref8.current or max < 1 then
			return
		end

		assert(ref2.current ~= nil, "motionRef.current is nil")

		ref3.current = true

		local clamped = math.clamp(value, 1, max)
		local product = (clamped - 1) * -current.Y

		if flag2 then
			motor(ReactOtter.instant(product))
		else
			motor(ReactOtter.spring(product, { frequency = 8 }))
		end

		setState(clamped)
	end, { flag, current, max, motor })

	local callback4 = React.useCallback(function(p, flag: boolean?)
		if p == NavigationType.Previous then
			callback3(state - 1, flag)
		elseif p == NavigationType.Next then
			callback3(state + 1, flag)
		else
			callback3(state, flag)
		end
	end, { state, callback3 })

	useEffect(function()
		if not ref2.current or ref4.current == current then
			return
		end

		ref3.current = false
		callback4(NavigationType.Current, true)
		ref4.current = current
	end, { current, callback4 })

	local callback5 = React.useCallback(function(_, _, _, userInputState, _)
		if userInputState == Enum.UserInputState.Begin then
			callback4(NavigationType.Current)
			ref8.current = true
		elseif userInputState == Enum.UserInputState.End then
			ref8.current = false
			ref6.current = nil
		end
	end, { callback4 })

	useEventConnection(UserInputService.TouchPinch, callback5)

	local callback6 = React.useCallback(function(current)
		if not flag or not ref2.current or not ref.current or ref6.current then
			return
		end

		local pointWithinBounds = isPointWithinBounds(
			Vector2.new(current.Position.X, current.Position.Y),
			ref.current.AbsolutePosition,
			ref.current.AbsoluteSize
		)
		if not pointWithinBounds then
			return
		end

		ref5.current = ref2.current.Position.Y.Offset
		ref7.current = current.Position.Y
		ref6.current = current
		motor(ReactOtter.instant(ref2.current.Position.Y.Offset))
	end, { flag, motor })

	useEventConnection(UserInputService.TouchStarted, callback6)

	local callback7 = React.useCallback(function(current2)
		if
			not flag
			or not ref2.current
			or not ref.current
			or ref6.current ~= current2
			or not ref5.current
			or not ref7.current
			or ref8.current
		then
			return
		end

		local y = current2.Position.Y - ref7.current
		local value = ref5.current + y

		value = math.clamp(
			value,
			(max - 1) * -current.Y - 100,
			100
		)

		motor(ReactOtter.instant(value))
	end, { flag, current, max, motor })

	useEventConnection(UserInputService.TouchMoved, callback7)

	local callback8 = React.useCallback(function(swipeDirection)
		if not flag or not ref2.current or not ref.current or not ref6.current or ref8.current or ref3.current then
			return
		end

		if swipeDirection == Enum.SwipeDirection.Up then
			callback4(NavigationType.Next)
		elseif swipeDirection == Enum.SwipeDirection.Down then
			callback4(NavigationType.Previous)
		else
			callback4(NavigationType.Current)
		end
	end, { flag, callback4 })

	useEventConnection(UserInputService.TouchSwipe, callback8)

	local callback9 = React.useCallback(function(current2)
		if
			not flag
			or not ref2.current
			or not ref.current
			or ref6.current ~= current2
			or not ref5.current
			or ref3.current
		then
			return
		end

		local difference = ref2.current.Position.Y.Offset - ref5.current

		if -difference > current.Y * 0.25 then
			callback4(NavigationType.Next)
		elseif difference > current.Y * 0.25 then
			callback4(NavigationType.Previous)
		else
			callback4(NavigationType.Current)
		end

		ref6.current = nil
		ref5.current = nil
	end, { flag, current, callback4 })

	useEventConnection(UserInputService.TouchEnded, callback9)

	local callback10 = React.useCallback(function(p: number, vector2: Vector2)
		if not flag then
			return
		end

		if p < 0 or vector2.Y < -0.1 then
			callback4(NavigationType.Next)
		elseif p > 0 or vector2.Y > 0.1 then
			callback4(NavigationType.Previous)
		end
	end, { flag, callback4 })

	useEventConnection(UserInputService.PointerAction, callback10)

	return state, ref, ref2, callback3, callback4
end

return useSnapScrollController