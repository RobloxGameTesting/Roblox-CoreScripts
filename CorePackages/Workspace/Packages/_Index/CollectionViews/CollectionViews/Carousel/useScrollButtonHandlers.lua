local TweenService = game:GetService("TweenService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local parent = script:FindFirstAncestor("CollectionViews").Parent
local React = require(parent.React)
local ArgCheck = require(parent.ArgCheck)
local FFlagFixCarouselScrollButtonPosition = require(parent.SharedFlags).FFlagFixCarouselScrollButtonPosition

local function useScrollButtonHandlers(p, p2: number, flag: boolean, p3: number, object, p4: number, value: number?)
	ArgCheck.assert(p3 >= 1)
	ArgCheck.assert(p2 >= 0)

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(flag)

	local ref = React.useRef(0)
	local clamped = math.max(0, p2 - p3)

	local ref2 = React.useRef(nil)

	local callback = React.useCallback(function(x: number?)
		ref.current = math.max(0, math.min(clamped, x))
		return ref.current
	end, { clamped, ref })

	local callback2 = React.useCallback(
		function()
			if not flag then
				setState(false)
				setState2(false)
			else
				local v
				if FFlagFixCarouselScrollButtonPosition then
					v = false
					local current = p.current
					if current ~= nil and current.AbsoluteWindowSize.X > 0 then
						local dx = math.max(0, current.AbsoluteCanvasSize.X - current.AbsoluteWindowSize.X)
						v = dx > 0 and dx <= current.CanvasPosition.X
					end
				end
				setState(ref.current > 0)
				setState2(
					if FFlagFixCarouselScrollButtonPosition then ref.current < clamped and not v else ref.current < clamped
				)
			end
		end,
		{
			flag,
			clamped,
			ref,
		}
	)

	local callback3 = React.useCallback(
		function(p5: number, flag: boolean?)
			local current = p.current
			if current ~= nil then
				local x = object:getValue().X + p4
				local x2 = p5 * x
				local canvasPosition = current.CanvasPosition
				local vector2 = Vector2.new(x2, canvasPosition.Y)
				if flag and not UserGameSettings.ReducedMotion then
					if ref2.current then
						ref2.current:Cancel()
					end
					local tween = TweenService:Create(
						current,
						TweenInfo.new(
							value or 0.75,
							Enum.EasingStyle.Cubic,
							Enum.EasingDirection.InOut
						),
						{ CanvasPosition = vector2 }
					)
					if FFlagFixCarouselScrollButtonPosition then
						ref2.current = tween
						local completedConnection
						completedConnection = tween.Completed:Connect(function()
							completedConnection:Disconnect()
							if ref2.current ~= tween then
								return
							end
							ref2.current = nil
							callback2()
						end)
						tween:Play()
						return
					end
					ref2.current = tween:Play()
				else
					current.CanvasPosition = vector2
					callback2()
				end
			end
		end,
		{
			callback2,
			object,
			p4,
			ref2,
			value,
			p,
		}
	)

	local callback4 = React.useCallback(function()
		local result = callback(ref.current - p3)
		callback3(result, true)
	end, { callback3, callback, p3, ref })

	local callback5 = React.useCallback(function()
		local result = callback(ref.current + p3)
		callback3(result, true)
	end, { callback3, callback, p3, ref })

	React.useEffect(
		function()
			callback(ref.current)
			if flag then
				callback3(ref.current)
			end
			callback2()
		end,
		{
			callback,
			callback3,
			flag,
			if FFlagFixCarouselScrollButtonPosition then callback2 else nil,
		}
	)

	React.useEffect(
		function()
			if not flag then
				return nil
			end

			local connections = {}
			if p.current ~= nil then
				local current = p.current
				table.insert(
					connections,
					current:GetPropertyChangedSignal("CanvasSize"):Connect(function()
						callback(ref.current)
						callback3(ref.current)
						callback2()
					end)
				)

				table.insert(
					connections,
					current:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
						if FFlagFixCarouselScrollButtonPosition then
							if ref2.current == nil then
								local x = object:getValue().X + p4
								callback(if x > 0 then current.CanvasPosition.X / x else 0)
							end
						else
							callback(ref.current)
						end
						callback2()
					end)
				)
			end

			return function()
				for _, connection in connections do
					connection:Disconnect()
				end
			end
		end,
		{
			callback3,
			ref,
			p,
			flag,
			callback,
			if FFlagFixCarouselScrollButtonPosition then callback2 else nil,
			if FFlagFixCarouselScrollButtonPosition then object else nil,
			if FFlagFixCarouselScrollButtonPosition then p4 else nil,
			if FFlagFixCarouselScrollButtonPosition then ref2 else nil,
		}
	)

	return callback4, callback5, state, state2
end

return useScrollButtonHandlers