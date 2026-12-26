local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent
local FFlagEnablePlayWithRewardComponent = require(parent.SharedFlags).FFlagEnablePlayWithRewardComponent

return {
	ExperienceDetailsLink = "ExperienceDetailsLink",
	ExperienceAffiliateLink = "ExperienceAffiliateLink",
	PlayWithReward = FFlagEnablePlayWithRewardComponent and "PlayWithReward" or nil,
}