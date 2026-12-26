local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local AvatarExperienceFormValidation = require(parent.AvatarExperienceFormValidation)

local FIntAXOutfitNameMaxLength = AvatarExperienceFlags.FIntAXOutfitNameMaxLength

local formValidator = AvatarExperienceFormValidation.buildFormValidator({
	AvatarExperienceFormValidation.Validators.isNotNull,
	AvatarExperienceFormValidation.Validators.String.buildIsShorterThanOrEqualTo(FIntAXOutfitNameMaxLength),
	AvatarExperienceFormValidation.Validators.String.isNotWhitespace,
})

return formValidator