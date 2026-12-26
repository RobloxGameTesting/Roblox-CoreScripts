local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local RoactUtils = dependencies.RoactUtils
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

return function(key: number)
	return useSelector(function(p)
		if p and p.Squad and p.Squad.CrossExperienceVoice then
			local participant = p.Squad.CrossExperienceVoice.Participants.participants[key]
			if participant then
				return participant.isMutedLocally
			end
			return nil
		end
		return nil
	end)
end