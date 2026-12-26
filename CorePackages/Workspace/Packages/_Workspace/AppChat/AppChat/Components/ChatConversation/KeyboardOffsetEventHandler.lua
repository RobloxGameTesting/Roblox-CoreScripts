local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local UserInputService = game:GetService("UserInputService")

local usePositionOffsetForVirtualKeyboard = require(AppChat.Hooks.usePositionOffsetForVirtualKeyboard)

local React = require(parent.React)
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local function KeyboardOffsetEventHandler(p)
	local result = useSelector(function(p)
		return if p.GlobalGuiInset then p.GlobalGuiInset.top else 0
	end)

	local current = if p.parentViewRef then p.parentViewRef.current else nil
	local positionOffsetForVirtualKeyboard = usePositionOffsetForVirtualKeyboard({ isNearBottomOfScreen = true })
	local callback = React.useCallback(function()
		local v = 0
		if UserInputService.OnScreenKeyboardVisible then
			if positionOffsetForVirtualKeyboard ~= nil then
				v = positionOffsetForVirtualKeyboard
			elseif current then
				local y = current.AbsolutePosition.Y + current.AbsoluteSize.Y
				v = y - (UserInputService.OnScreenKeyboardPosition.Y - result)
			end
		end

		if p.onKeyboardOffsetChanged then
			p.onKeyboardOffsetChanged(v)
		end
	end, { positionOffsetForVirtualKeyboard, result, p.onKeyboardOffsetChanged, current })

	React.useEffect(function()
		callback()
		local onScreenKeyboardVisibleChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:Connect(callback)
		local onScreenKeyboardPositionChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition")
			:Connect(callback)

		local absoluteSizeChangedConnection
		if current then
			absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(callback)
		end

		return function()
			if onScreenKeyboardVisibleChangedConnection then
				onScreenKeyboardVisibleChangedConnection:Disconnect()
			end

			if onScreenKeyboardPositionChangedConnection then
				onScreenKeyboardPositionChangedConnection:Disconnect()
			end

			if absoluteSizeChangedConnection then
				absoluteSizeChangedConnection:Disconnect()
			end
		end
	end, { callback, current })

	return nil
end

return KeyboardOffsetEventHandler