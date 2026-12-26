local VariableItemWidthCarousel = script:FindFirstAncestor("VariableItemWidthCarousel")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local TweenService = game:GetService("TweenService")
local parent = VariableItemWidthCarousel.Parent

local React = require(parent.React)

local function clampTargetCanvasPosition(scrollingFrame, value: number): Vector2 -- 1 equivalent call inferred from this helper
	return Vector2.new(
		math.round(math.clamp(value, 0, scrollingFrame.AbsoluteCanvasSize.X - scrollingFrame.AbsoluteSize.X)),
		0
	)
end

function useVariableItemWidthScrollHandlers(list, p: number, callback, p2, value: number?)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(0)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(true)
	local state3, setState3 = React.useState(Vector2.zero)
	local result = React.useMemo(function()
		local result = { [0] = 0 }
		for i, _ in ipairs(list) do
			result[i] = callback(i)
		end
		return result
	end, { list, callback })

	React.useEffect(function()
		local absoluteSizeChangedConnection

		if p2.current then
			local current = p2.current

			setState3(current.AbsoluteSize)

			absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				setState3(current.AbsoluteSize)
			end)
		end

		return function()
			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { p2 })

	local callback2 = React.useCallback(
		function(scrollingFrame, canvasPosition: Vector2)
			if ref.current then
				ref.current:Cancel()
			end
			ref2.current = canvasPosition.X
			if UserGameSettings.ReducedMotion then
				scrollingFrame.CanvasPosition = canvasPosition
			else
				local tweenInfo = TweenInfo.new(value or 0.75, Enum.EasingStyle.Cubic, Enum.EasingDirection.InOut)
				ref.current = TweenService:Create(scrollingFrame, tweenInfo, { CanvasPosition = canvasPosition }):Play()
			end
		end,
		{ UserGameSettings.ReducedMotion, value }
	)

	local callback3 = React.useCallback(function()
		local current = p2.current
		if current then
			setState(ref2.current > 0)
			setState2(ref2.current < current.AbsoluteCanvasSize.X - state3.X)
		else
			setState(false)
			setState2(false)
		end
	end, { setState, setState2, state3 })

	local callback4 = React.useCallback(function(_): number
		local sum = 0
		for i = #list, 1, -1 do
			local entry = result[i]
			sum += entry + (entry > 0 and p or 0)
			if sum >= state3.X then
				return i
			end
		end
		return 1
	end, { list, result, p, state3 })

	local callback5 = React.useCallback(
		function(scrollingFrame, p3: number)
			local x = state3.X
			local sum = 0
			local current = ref3.current
			local count = 0
			local sum2 = 0
			for i = math.max(current, 1), #list do
				local entry = result[i]
				sum2 += entry + (entry > 0 and p or 0)
				if sum2 >= x then
					break
				end
				count += 1
			end
			local clamped = math.clamp(math.max(1, count) * p3, -#list, #list)
			for i = 0, math.clamp(current + clamped, 0, #list) do
				local entry = result[i]
				sum += entry + (entry > 0 and p or 0)
			end

			local clamped2 = math.clamp(current + clamped, 0, callback4(scrollingFrame))

			return clampTargetCanvasPosition(scrollingFrame, sum), clamped2 -- inferred equivalent call
		end,
		{
			list,
			result,
			p,
			clampTargetCanvasPosition,
			callback4,
			state3,
		}
	)

	local callback6 = React.useCallback(
		function()
			local current = p2.current
			if current then
				local v, current2 = callback5(current, -1)
				ref3.current = current2
				callback2(current, v)
				callback3()
			end
		end,
		{
			callback2,
			callback3,
			callback5,
		}
	)

	local callback7 = React.useCallback(
		function()
			local current = p2.current
			if current then
				local v, current2 = callback5(current, 1)
				ref3.current = current2
				callback2(current, v)
				callback3()
			end
		end,
		{
			callback2,
			callback3,
			callback5,
		}
	)

	React.useEffect(callback3, { callback3 })

	return callback6, callback7, state, state2, callback3
end

return useVariableItemWidthScrollHandlers