local GameDetail = script:FindFirstAncestor("GameDetail")
local parent = GameDetail.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage

local function getExperienceDetailsPageKey(p: string?)
	if p == nil then
		return AppPage.ExperienceDetail .. "-Unknown"
	end
	return AppPage.ExperienceDetail .. "-" .. p
end

return getExperienceDetailsPageKey