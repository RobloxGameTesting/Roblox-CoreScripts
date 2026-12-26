local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Types = require(Foundation.Components.Types)

local Tokens = require(Foundation.Providers.Style.Tokens)

local React = require(parent.React)

local Motion = require(parent.Motion)
local TransitionPreset = Motion.TransitionPreset

local function useInputMotionStates(input, p)
	local strokeStyle
	if p and p.backgroundStyle then
		strokeStyle = p.backgroundStyle
	else
		strokeStyle = input.Color.Content.Default
	end
	local v
	if p and p.checkedStyle then
		v = p.checkedStyle
	else
		v = input.Color.ActionSubEmphasis.Background
	end
	local emphasis = input.Color.Content.Emphasis

	return {
		Default = Motion.createState({
			backgroundStyle = {
				Color3 = strokeStyle.Color3,
				Transparency = if p and p.backgroundStyle then p.backgroundStyle.Transparency else 1,
			},
			strokeStyle = strokeStyle,
			labelStyle = emphasis,
		}, {
			default = Motion.transition(TransitionPreset.Default, { duration = 0.2 }),
			transparency = Motion.transition({ easingStyle = Enum.EasingStyle.Linear, duration = 0.2 }),
		}),
		Checked = Motion.createState({
			backgroundStyle = v,
			strokeStyle = v,
			labelStyle = emphasis,
		}, {
			default = Motion.transition(TransitionPreset.Default, { duration = 0.2 }),
			transparency = Motion.transition({ easingStyle = Enum.EasingStyle.Linear, duration = 0.2 }),
		}),
	}
end

return useInputMotionStates