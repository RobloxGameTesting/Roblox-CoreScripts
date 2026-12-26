local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local FFlagAbuseReportCenteredDialogs = require(GenericAbuseReporting.Flags.FFlagAbuseReportCenteredDialogs)

local UserInputService = game:GetService("UserInputService")

return function(flag: boolean?)
	local isKeyboardShowing, setIsKeyboardShowing = React.useState(false)
	local onScreenKeyboardHeight, setOnScreenKeyboardHeight = React.useState(0)
	local keyboardPositionY, setKeyboardPositionY = React.useState(0)

	React.useEffect(function()
		if FFlagAbuseReportCenteredDialogs and flag == false then
			setIsKeyboardShowing(false)
			setOnScreenKeyboardHeight(0)
			setKeyboardPositionY(0)
			return nil
		end

		local function updateKeyboardState() -- 1 equivalent call inferred from this helper
			local onScreenKeyboardVisible = UserInputService.OnScreenKeyboardVisible
			local y = UserInputService.OnScreenKeyboardSize.Y
			local y2 = UserInputService.OnScreenKeyboardPosition.Y

			setIsKeyboardShowing(onScreenKeyboardVisible)
			setOnScreenKeyboardHeight(if onScreenKeyboardVisible then y else 0)
			setKeyboardPositionY(if onScreenKeyboardVisible then y2 else 0)
		end
		updateKeyboardState() -- inferred equivalent call

		local onScreenKeyboardVisibleChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:Connect(updateKeyboardState)
		local onScreenKeyboardSizeChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardSize")
			:Connect(updateKeyboardState)
		local onScreenKeyboardPositionChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition")
			:Connect(updateKeyboardState)

		return function()
			if onScreenKeyboardVisibleChangedConnection then
				onScreenKeyboardVisibleChangedConnection:Disconnect()
			end
			if onScreenKeyboardSizeChangedConnection then
				onScreenKeyboardSizeChangedConnection:Disconnect()
			end
			if onScreenKeyboardPositionChangedConnection then
				onScreenKeyboardPositionChangedConnection:Disconnect()
			end
		end
	end, { flag })

	return {
		isKeyboardShowing = isKeyboardShowing,
		onScreenKeyboardHeight = onScreenKeyboardHeight,
		keyboardPositionY = keyboardPositionY,
	}
end