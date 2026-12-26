local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local RoactUtils = dependencies.RoactUtils
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local getFFlagEnableCrossExpVoice = dependencies.SharedFlags.GetFFlagEnableCrossExpVoice

return function(key: number)
	if not getFFlagEnableCrossExpVoice() then
		return nil
	end
	return useSelector(function(p)
		if p and p.Squad and p.Squad.CrossExperienceVoice then
			return p.Squad.CrossExperienceVoice.Participants.participants[key]
		end
		return nil
	end)
end