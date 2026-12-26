local audioFocusManagement = game:GetEngineFeature("AudioFocusManagement")
local CrossExperienceVoice = script:FindFirstAncestor("CrossExperienceVoice")
local dependencies = require(CrossExperienceVoice.dependencies)

local RoactUtils = dependencies.RoactUtils
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local useIsVoiceFocused = require(CrossExperienceVoice.Hooks.useIsVoiceFocused)
local getFFlagEnableCrossExpVoice = dependencies.SharedFlags.GetFFlagEnableCrossExpVoice

return function()
	if not getFFlagEnableCrossExpVoice() then
		return nil
	end
	local isVoiceFocused = useIsVoiceFocused()

	local result = useSelector(function(p)
		if p and p.Squad and p.Squad.CrossExperienceVoice then
			local activeUserIds = p.Squad.CrossExperienceVoice.Participants.activeUserIds

			for i = #activeUserIds, 1, -1 do
				local activeUserId = activeUserIds[i]

				local participant = p.Squad.CrossExperienceVoice.Participants.participants[activeUserId]
				if participant and not participant.isMuted then
					return participant
				end
			end
			return nil
		end
		return nil
	end)

	if audioFocusManagement and not isVoiceFocused then
		return nil
	end
	return result
end