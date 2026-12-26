local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local NumberLocalization = require(parent.Localization).NumberLocalization

local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local function formatFileSize(x: number)
	local flag = x >= 1048576
	local ratio = x / (flag and 1048576 or 1024)
	return {
		if flag then LocalizationStrings.FILE_SIZE_MB else LocalizationStrings.FILE_SIZE_KB,
		number = NumberLocalization.localizeDecimal(
			ratio,
			game:GetService("LocalizationService").RobloxLocaleId,
			1
		),
	}
end

return formatFileSize