local UserInputService = game:GetService("UserInputService")

local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)

local function isPointerInput(input): boolean -- 1 equivalent call inferred from this helper
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isGamepadActivation(input): boolean -- 1 equivalent call inferred from this helper
	return input.KeyCode == Enum.KeyCode.ButtonA
end

local function isGestureInput(input): boolean -- 2 equivalent calls inferred from this helper
	if isPointerInput(input) then -- inferred equivalent call
		return true
	end
	if UserInputService.GamepadEnabled and isGamepadActivation(input) then -- inferred equivalent call
		return true
	end
	return false
end

local function useLongPress(data)
	local onLongPress = data.onLongPress
	local onTap = data.onTap
	local thresholdSeconds = data.thresholdSeconds or 0.5

	local ref = React.useRef(nil)

	local ref2 = React.useRef(false)

	React.useEffect(function()
		return function()
			local current = ref.current
			if current ~= nil then
				pcall(task.cancel, current)
				ref.current = nil
			end
		end
	end, {})

	local callback = React.useCallback(function()
		if ref2.current then
			ref2.current = false
			return
		end
		if onTap ~= nil then
			onTap()
		end
	end, { onTap })

	local callback2 = React.useCallback(function(_, p)
		if onLongPress == nil or not isGestureInput(p) then -- inferred equivalent call
			return
		end

		local current = ref.current
		if current ~= nil then
			pcall(task.cancel, current)
			ref.current = nil
		end
		ref2.current = false
		ref.current = task.delay(thresholdSeconds, function()
			ref.current = nil
			ref2.current = true
			if onLongPress ~= nil then
				onLongPress()
			end
		end)
	end, { onLongPress, thresholdSeconds })

	local callback3 = React.useCallback(function(_, p)
		if onLongPress == nil or not isGestureInput(p) then -- inferred equivalent call
			return
		end
		local current = ref.current
		if current ~= nil then
			pcall(task.cancel, current)
			ref.current = nil
		end
	end, { onLongPress })

	if onLongPress == nil then
		return nil
	end

	return {
		[React.Event.Activated] = callback,
		[React.Event.InputBegan] = callback2,
		[React.Event.InputEnded] = callback3,
	}
end

return useLongPress