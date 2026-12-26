local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)

local scrollFrameUtils = require(script.Parent.scrollFrameUtils)

local function useThumbstickScroll(p)
	React.useEffect(function()
		if not p.enabled then
			return
		end

		local currentInput

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			if currentInput == nil or currentInput.KeyCode ~= Enum.KeyCode.Thumbstick2 then
				return
			end

			local containerRef = p.containerRef
			local current = containerRef.current
			if current == nil then
				return
			end

			local selectedCoreObject = GuiService.SelectedCoreObject
			local scrollTarget = scrollFrameUtils.resolveScrollTarget(selectedCoreObject, current)
			if scrollTarget == nil then
				return
			end

			scrollFrameUtils.scrollByAnalogInput(scrollTarget, currentInput, dt)
		end)

		local inputChangedConnection = UserInputService.InputChanged:Connect(function(input, _)
			if input.KeyCode ~= Enum.KeyCode.Thumbstick2 then
				return
			end

			if input.UserInputState == Enum.UserInputState.Change then
				currentInput = input
			elseif input.UserInputState == Enum.UserInputState.End then
				currentInput = nil
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
			inputChangedConnection:Disconnect()
		end
	end, { p.enabled, p.containerRef })
end

return useThumbstickScroll