local InteractionFeedback = script:FindFirstAncestor("InteractionFeedback")
local parent = InteractionFeedback.Parent

local triggerFeedback = require(script.Parent.triggerFeedback)
local InteractionFeedbackContext = require(script.Parent.InteractionFeedbackContext)
local RoactUtils = require(parent.RoactUtils)
local useInputType = RoactUtils.Hooks.useInputType
local useLaserPointerHand = RoactUtils.Hooks.useLaserPointerHand
local React = require(parent.React)
local isSpatial = require(parent.AppCommonLib).isSpatial

local function useHapticPositionAndRadius()
	local inputType = useInputType()
	local laserPointerHand = useLaserPointerHand()
	local result = React.useMemo(function()
		if isSpatial() then
			if laserPointerHand == "Right" then
				return { Vector3.xAxis, 0.1 }
			end
			return { Vector3.new(-1, 0, 0), 0.1 }
		end

		return { Vector3.zero, 100 }
	end, { inputType, laserPointerHand })

	return result
end

local function useTriggerFeedback()
	local interactionFeedback = React.useContext(InteractionFeedbackContext)

	local hapticPositionAndRadius = useHapticPositionAndRadius()
	local entry = hapticPositionAndRadius[1]
	local entry2 = hapticPositionAndRadius[2]

	if not interactionFeedback then
		error("useTriggerFeedback must be used within an InteractionFeedbackProvider")
	end

	local callback = React.useCallback(
		function(p: string, p2, p3: string?, p4)
			return triggerFeedback(
				p,
				p2,
				interactionFeedback,
				entry,
				entry2,
				p3,
				p4
			)
		end,
		{ interactionFeedback, entry, entry2 }
	)

	return callback
end

return useTriggerFeedback