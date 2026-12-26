local CorePackages = game:GetService("CorePackages")

local fFlagExperienceAgeRatingBadge = require(CorePackages.Workspace.Packages.InExperienceTopBar).Flags.FFlagExperienceAgeRatingBadge

local function isEligible(flag: boolean?, flag2: boolean, flag3: boolean, flag4: boolean)
	return fFlagExperienceAgeRatingBadge and flag == true and flag2 and flag3 and not flag4
end

return {
	isEligible = isEligible,
	keepOutAreaId = "experience-age-rating",
}