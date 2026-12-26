local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)

local function isPointerPress(current): boolean -- 1 equivalent call inferred from this helper
	return current.UserInputType == Enum.UserInputType.MouseButton1 or current.UserInputType == Enum.UserInputType.Touch
end

local function createDragTracker()
	local v
	local v2 = 0
	local v3 = 0
	local v4 = 0
	local v5 = 0
	local v6 = 0

	local function begin(p: number, p2: number)
		v = p
		v2 = p
		v3 = p2
		v4 = p
		v5 = p2
		v6 = 0
	end

	local function move(p: number, delta: number)
		local v7 = v
		if v7 == nil then
			return 0
		end
		local difference = delta - v5
		if difference >= 1 / 240 then
			v6 = (p - v4) / difference
			v4 = p
			v5 = delta
		end
		v2 = p
		v3 = delta
		return p - v7
	end

	local function finish(x: number)
		local v7 = v
		v = nil
		if v7 == nil then
			return 0, 0
		end
		local v8 = if x - v3 > 0.1 then 0 else v6
		return v2 - v7, v8
	end

	local function isActive(): boolean
		return v ~= nil
	end

	return {
		begin = begin,
		move = move,
		finish = finish,
		isActive = isActive,
	}
end

local function useBuildChatCarouselDrag(current, p, callback)
	local v = p or UserInputService
	local fn = callback or os.clock
	local result = React.useMemo(createDragTracker, {})
	local ref = React.useRef(nil)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(0)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(current)
	ref5.current = current

	React.useEffect(function()
		local function release() -- 2 equivalent calls inferred from this helper
			if not result.isActive() then
				return
			end
			ref.current = nil
			local v, v2 = result.finish(fn())
			ref5.current.onDragEnded(v, v2)
		end

		local inputChangedConnection = v.InputChanged:Connect(function(input)
			local current = ref.current
			if current == nil then
				return
			end
			local isMouseMovement = current.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseMovement
			if not isMouseMovement and input ~= current then
				return
			end

			if isMouseMovement and not v:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				release() -- inferred equivalent call
				return
			end
			if ref4.current == false then
				return
			end
			if ref4.current == nil then
				local x = math.abs(input.Position.X - ref2.current)
				local y = math.abs(input.Position.Y - ref3.current)
				if math.max(x, y) < 8 or x == y then
					return
				end
				ref4.current = x > y
				if not ref4.current then
					return
				end
			end
			ref5.current.onDragChanged(result.move(input.Position.X, fn()))
		end)
		local inputEndedConnection = v.InputEnded:Connect(function(input)
			local current = ref.current
			if current == nil then
				return
			end
			local isMouseButton1 = current.UserInputType == Enum.UserInputType.MouseButton1
				and input.UserInputType == Enum.UserInputType.MouseButton1
			if input == current or isMouseButton1 then
				release() -- inferred equivalent call
			end
		end)
		local windowFocusReleasedConnection = v.WindowFocusReleased:Connect(release)

		return function()
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			windowFocusReleasedConnection:Disconnect()
			ref.current = nil
			result.finish(fn())
		end
	end, { result, v, fn })

	return React.useCallback(function(_, current)
		if not isPointerPress(current) then -- inferred equivalent call
			return
		end
		if ref.current ~= nil then
			local v, v2 = result.finish(fn())
			ref.current = nil
			ref5.current.onDragEnded(v, v2)
		end
		ref.current = current
		ref2.current = current.Position.X
		ref3.current = current.Position.Y
		ref4.current = nil
		result.begin(current.Position.X, fn())
		ref5.current.onDragStarted()
	end, { result, fn })
end

return useBuildChatCarouselDrag