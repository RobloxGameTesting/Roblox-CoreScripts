local parent = script.Parent.Parent
local parent2 = parent.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent2.React)
local ReactOtter = require(parent2.ReactOtter)
local ReactUtils = require(parent2.ReactUtils)

local isPointWithinBounds = require(parent.Utils.isPointWithinBounds)

local useMotor = ReactOtter.useMotor
local useCallback = React.useCallback
local useEffect = React.useEffect
local useEventConnection = ReactUtils.useEventConnection
local useRef = React.useRef
local useState = React.useState

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local function useZoomController(flag: boolean)
	local state, setState = useState(false)

	local ref = useRef(nil)
	local ref2 = useRef(nil)
	local ref3 = useRef(nil)

	local callback = useCallback(function(data)
		if not ref.current then
			return
		end

		ref.current.AnchorPoint = Vector2.new(data.xAnchor, data.yAnchor)
		ref.current.Position = UDim2.fromScale(data.xPos, data.yPos)
		ref.current.Size = UDim2.fromScale(data.scale, data.scale)
	end, {})

	local motor = useMotor({
		scale = 1,
		xAnchor = 0.5,
		yAnchor = 0.5,
		xPos = 0.5,
		yPos = 0.5,
	}, callback)

	useEffect(function()
		if not ref.current then
			return
		end

		if flag then
			ref2.current = ref.current.AbsolutePosition
			ref3.current = ref.current.AbsoluteSize
		else
			ref2.current = nil
			ref3.current = nil

			ref.current.AnchorPoint = Vector2.new(0.5, 0.5)
			ref.current.Position = UDim2.fromScale(0.5, 0.5)
			ref.current.Size = UDim2.fromScale(1, 1)
		end
	end, { flag })

	local callback2 = useCallback(function(list, value, _, userInputState, _)
		if not flag or not ref.current then
			return
		end

		if userInputState == Enum.UserInputState.End and state or #list < 2 then
			motor({
				scale = ReactOtter.spring(1, options),
				xPos = ReactOtter.spring(ref.current.AnchorPoint.X, options),
				yPos = ReactOtter.spring(ref.current.AnchorPoint.Y, options),
			})

			ref2.current = nil
			ref3.current = nil

			setState(false)
			return
		end

		if userInputState == Enum.UserInputState.Begin then
			local item = list[1]
			local item2 = list[2]
			local absolutePosition = ref.current.AbsolutePosition
			local absoluteSize = ref.current.AbsoluteSize

			if
				not isPointWithinBounds(item, absolutePosition, absoluteSize)
				or not isPointWithinBounds(item2, absolutePosition, absoluteSize)
			then
				return
			end

			ref2.current = absolutePosition
			ref3.current = absoluteSize

			local position = absolutePosition + absoluteSize / 2
			local vector = (item + item2) / 2 - position
			local v = vector.X / absoluteSize.X + 0.5
			local v2 = vector.Y / absoluteSize.Y + 0.5

			motor({
				xAnchor = ReactOtter.instant(v),
				yAnchor = ReactOtter.instant(v2),
				xPos = ReactOtter.instant(v),
				yPos = ReactOtter.instant(v2),
			})
			setState(true)
		end

		if not state then
			return
		end

		if not ref2.current or not ref3.current then
			return
		end

		local clamped = math.clamp(value, 0.5, 3)
		local sum = ref2.current + ref3.current / 2
		local vector = (list[1] + list[2]) / 2 - sum
		local v = vector.X / ref3.current.X + 0.5
		local v2 = vector.Y / ref3.current.Y + 0.5

		motor({
			scale = ReactOtter.instant(clamped),
			xPos = ReactOtter.instant(v),
			yPos = ReactOtter.instant(v2),
		})
	end, { flag, state, motor })

	useEventConnection(UserInputService.TouchPinch, callback2)

	return state, ref
end

return useZoomController