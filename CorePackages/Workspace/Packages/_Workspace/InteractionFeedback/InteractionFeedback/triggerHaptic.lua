local InteractionFeedback = script:FindFirstAncestor("InteractionFeedback")
local parent = InteractionFeedback.Parent
local Cryo = require(parent.Cryo)

local InteractionFeedbackContext = require(script.Parent.InteractionFeedbackContext)
local sendHapticAnalytics = require(script.Parent.sendHapticAnalytics)

local hapticEffects = {}

local function triggerHaptic(
	kind,
	position: Vector3,
	radius: number,
	contextKey: string?,
	interactionType,
	p: string?,
	options
)
	if not hapticEffects[kind] then
		hapticEffects[kind] = Instance.new("HapticEffect")
		hapticEffects[kind].Parent = workspace
		hapticEffects[kind].Type = kind
	end
	hapticEffects[kind].Position = position
	hapticEffects[kind].Radius = radius
	hapticEffects[kind]:Play()

	if p then
		local joined = Cryo.Dictionary.join({
			hapticType = kind.Name,
			contextKey = contextKey,
			interactionType = interactionType,
		}, options or {})

		sendHapticAnalytics(joined, p)
	end
end

return triggerHaptic