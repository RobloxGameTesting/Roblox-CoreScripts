local SocialCards = script:FindFirstAncestor("SocialCards")
local parent = SocialCards.Parent

local RoactUtils = require(parent.RoactUtils)

local FFlagEnableCallCard = require(SocialCards.Flags.FFlagEnableCallCard)
local FFlagEnableExperienceInviteCard = require(parent.SharedFlags).FFlagEnableExperienceInviteCard
local createLazyComponent = RoactUtils.Components.createLazyComponent

local cardComponent = {
	scheduled_group_up = createLazyComponent(function()
		return require(SocialCards.Components).ScheduledSquadCard
	end),
	group_up = createLazyComponent(function()
		return require(SocialCards.Components).SquadCard.SquadCard
	end),
}

if FFlagEnableCallCard then
	cardComponent.call = createLazyComponent(function()
		return require(SocialCards.Components.CallCard)
	end)
end

if FFlagEnableExperienceInviteCard then
	cardComponent.experience_invite = createLazyComponent(function()
		return require(SocialCards.Components.ExperienceInviteCard)
	end)
end

return { CardComponent = cardComponent }