local audioFocusManagement = game:GetEngineFeature("AudioFocusManagement")
local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local RoactUtils = dependencies.RoactUtils
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local getFFlagEnableCrossExpVoice = dependencies.SharedFlags.GetFFlagEnableCrossExpVoice

local useIsVoiceFocused = require(CrossExperienceVoice.Hooks.useIsVoiceFocused)

return function(activeUserId: number)
	if not getFFlagEnableCrossExpVoice() then
		return false
	end
	local isVoiceFocused = useIsVoiceFocused()
	local result = useSelector(function(p)
		if p and p.Squad and p.Squad.CrossExperienceVoice then
			local index = table.find(p.Squad.CrossExperienceVoice.Participants.activeUserIds, activeUserId)
			if index ~= nil then
				local participant = p.Squad.CrossExperienceVoice.Participants.participants[activeUserId]
				return participant and not participant.isMuted
			end
			return false
		end
		return false
	end)
	if audioFocusManagement and not isVoiceFocused then
		return false
	end
	return result
end