local GameJoinCard = script:FindFirstAncestor("GameJoinCard")
local parent = GameJoinCard.Parent
local userCtaAction = require(parent.UserCtaCommon).Enums.UserCtaAction

local SharedFlags = require(parent.SharedFlags)
local FFlagJoinabilityCTAContextCopy = SharedFlags.FFlagJoinabilityCTAContextCopy
local FFlagJoinabilityCTARefactor = SharedFlags.FFlagJoinabilityCTARefactor

return {
	[userCtaAction.JoinExperience] = "Feature.Profile.Action.JoinGame",
	[userCtaAction.PlayExperience] = FFlagJoinabilityCTAContextCopy and "Feature.ExperienceDetails.PlayButtonText.Play"
		or FFlagJoinabilityCTARefactor and "Feature.Profile.Action.JoinGame"
		or nil,

	[userCtaAction.Chat] = "Feature.Profile.Action.Chat",
	[userCtaAction.ViewProfile] = "Feature.Profile.Action.ViewProfile",
	[userCtaAction.UnlockExperience] = "Feature.ExperienceDetails.PlayButtonText.Unlock",
}