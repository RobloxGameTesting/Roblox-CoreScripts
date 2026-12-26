local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local Localization = require(parent.InExperienceLocales).Localization

local localization = Localization.new("en-us")

local function getEnglishString(p: string, p2)
	return localization:Format(p, p2)
end

return getEnglishString