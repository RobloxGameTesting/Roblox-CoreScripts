local VRService = game:GetService("VRService")

local RoactUtils = script:FindFirstAncestor("RoactUtils")
local parent = RoactUtils.Parent

local React = require(parent.React)
local useExternalEvent = require(script.Parent.useExternalEvent)

local _ = {
	Right = "Right",
	Left = "Left",
}

local function useLaserPointerHand()
	local state, setState = React.useState("Right")

	local callback = React.useCallback(function(input)
		if
			(
				input.KeyCode == Enum.KeyCode.ButtonR1
				or input.KeyCode == Enum.KeyCode.ButtonR2
				or input.KeyCode == Enum.KeyCode.ButtonR3
				or input.KeyCode == Enum.KeyCode.ButtonA
				or input.KeyCode == Enum.KeyCode.ButtonB
			)
			and state ~= "Right"
		then
			setState("Right")
		elseif
			(
				input.KeyCode == Enum.KeyCode.ButtonL1
				or input.KeyCode == Enum.KeyCode.ButtonL2
				or input.KeyCode == Enum.KeyCode.ButtonL3
				or input.KeyCode == Enum.KeyCode.ButtonX
				or input.KeyCode == Enum.KeyCode.ButtonY
			)
			and state ~= "Left"
		then
			setState("Left")
		end
	end)

	useExternalEvent(VRService.LaserPointerTriggered, callback)

	return state
end

return useLaserPointerHand