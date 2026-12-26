local InExperienceTopBar = script:FindFirstAncestor("InExperienceTopBar")
local parent = InExperienceTopBar.Parent

local React = require(parent.React)
local ExperienceAgeRatingBadgeView = require(script.Parent.ExperienceAgeRatingBadgeView)
local useExperienceAgeRatingBadgeViewModel = require(script.Parent.useExperienceAgeRatingBadgeViewModel)

local function ExperienceAgeRatingBadgeContainer(seconds)
	local experienceAgeRatingBadgeViewModel = useExperienceAgeRatingBadgeViewModel(seconds)
	if experienceAgeRatingBadgeViewModel then
		return (React.createElement(ExperienceAgeRatingBadgeView, experienceAgeRatingBadgeViewModel))
	end
	return nil
end

return ExperienceAgeRatingBadgeContainer