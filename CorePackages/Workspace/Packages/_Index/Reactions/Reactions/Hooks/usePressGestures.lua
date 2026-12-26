local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local UserInputService = game:GetService("UserInputService")

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local function isPressInput(current): boolean -- 1 equivalent call inferred from this helper
	return current.UserInputType == Enum.UserInputType.Touch or current.UserInputType == Enum.UserInputType.MouseButton1
end

local function toVector2(position: Vector3): Vector2 -- 3 equivalent calls inferred from this helper
	return Vector2.new(position.X, position.Y)
end

local function usePressGestures(p, current)
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(Vector2.zero)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(false)
	local ref7 = React.useRef(false)

	local ref8 = React.useRef(nil)
	local ref9 = React.useRef(Vector2.zero)
	local ref10 = React.useRef(nil)
	local ref11 = React.useRef(nil)

	local callback = React.useCallback(function()
		ref2.current = nil
		ref6.current = false
		ref7.current = false
		if ref3.current ~= nil then
			ref3.current:Disconnect()
			ref3.current = nil
		end
		if ref5.current ~= nil then
			task.cancel(ref5.current)
			ref5.current = nil
		end
	end, {})

	local callback2 = React.useCallback(function(vector2: Vector2)
		if ref6.current then
			local onHoldMoved = ref.current.onHoldMoved
			if onHoldMoved then
				onHoldMoved(vector2)
			end
		elseif (vector2 - ref4.current).Magnitude > 10 then
			callback()
		end
	end, { callback })

	local callback3 = React.useCallback(function(input)
		local current = ref6.current
		local refCurrent = ref7.current
		local isCancel = input.UserInputState == Enum.UserInputState.Cancel
		callback()

		local current2 = ref.current
		if current then
			if current2.onHoldEnded then
				current2.onHoldEnded(if isCancel then nil else toVector2(input.Position)) -- inferred equivalent call
			end
			return
		end
		if isCancel then
			return
		end

		local current3 = toVector2(input.Position) -- inferred equivalent call
		if current2.onDoubleTap == nil then
			if current2.onTap then
				current2.onTap()
			end
		elseif refCurrent then
			current2.onDoubleTap(current3)
		else
			ref9.current = current3
			ref8.current = task.delay(0.25, function()
				ref8.current = nil
				local onTap = ref.current.onTap
				if onTap then
					onTap()
				end
			end)
		end
	end, { callback })

	local onInputBegan = React.useCallback(function(current)
		if not isPressInput(current) or ref2.current ~= nil then -- inferred equivalent call
			return
		end
		local current2 = toVector2(current.Position) -- inferred equivalent call

		local refCurrent = ref8.current
		if refCurrent ~= nil then
			task.cancel(refCurrent)
			ref8.current = nil
			if (current2 - ref9.current).Magnitude <= 50 then
				ref7.current = true
			else
				local onTap = ref.current.onTap
				if onTap then
					onTap()
				end
			end
		end

		ref2.current = current
		ref4.current = current2
		ref3.current = current.Changed:Connect(function(kind: string)
			if kind == "Position" then
				callback2(toVector2(current.Position))
			elseif kind == "UserInputState" then
				local userInputState = current.UserInputState
				if userInputState == Enum.UserInputState.End or userInputState == Enum.UserInputState.Cancel then
					callback3(current)
				end
			end
		end)

		if ref.current.onHold == nil then
			return
		end
		local holdDuration = ref.current.holdDuration or 0.4
		ref5.current = task.delay(holdDuration, function()
			ref5.current = nil
			if ref2.current ~= current then
				return
			end
			ref6.current = true
			local onHold = ref.current.onHold
			if onHold then
				onHold()
			end
		end)
	end, { callback2, callback3 })

	local onInputChanged = React.useCallback(function(input)
		local current = ref2.current
		if
			current == nil
			or current.UserInputType ~= Enum.UserInputType.MouseButton1
			or input.UserInputType ~= Enum.UserInputType.MouseMovement
		then
			return
		end
		callback2(toVector2(input.Position))
	end, { callback2 })

	React.useEffect(function()
		local current = p.current
		if current == ref10.current then
			return
		end
		if ref11.current ~= nil then
			ref11.current:Disconnect()
			ref11.current = nil
		end
		ref10.current = current

		local v = current ~= nil
			and (if typeof(current) == "Instance" then current:IsA("GuiObject") else current.InputBegan ~= nil)
		if v then
			ref11.current = current.InputBegan:Connect(onInputBegan)
		end
	end)

	React.useEffect(function()
		local inputChangedConnection = UserInputService.InputChanged:Connect(onInputChanged)
		return function()
			inputChangedConnection:Disconnect()
		end
	end, { onInputChanged })

	React.useEffect(function()
		return function()
			callback()
			if ref11.current ~= nil then
				ref11.current:Disconnect()
				ref11.current = nil
			end
			if ref8.current ~= nil then
				task.cancel(ref8.current)
				ref8.current = nil
			end
		end
	end, { callback })

	return {
		onInputBegan = onInputBegan,
		onInputChanged = onInputChanged,
	}
end

return usePressGestures