local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local React = require(parent.React)
local CrossExperienceVoice = require(parent.CrossExperienceVoice)

local useIsLocalPlayerPartyVoiceEligible = require(script.Parent.Parent.Hooks.useIsLocalPlayerPartyVoiceEligible)
local useIsBackgroundDMActive = CrossExperienceVoice.Hooks.useIsBackgroundDMActive

return function(p)
	local isLocalPlayerPartyVoiceEligible = useIsLocalPlayerPartyVoiceEligible()
	local isBackgroundDMActive = useIsBackgroundDMActive()

	React.useEffect(function()
		p.onChange(isLocalPlayerPartyVoiceEligible and isBackgroundDMActive)
	end, { isLocalPlayerPartyVoiceEligible, isBackgroundDMActive })

	return nil
end