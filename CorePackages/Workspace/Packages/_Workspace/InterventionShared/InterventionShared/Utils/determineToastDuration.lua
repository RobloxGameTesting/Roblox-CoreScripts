local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.RobloxAppLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local list = {
	{
		threshold = 1380,
		unit = 1440,
		headingPlural = "Feature.InExperienceIntervention.Description.CannotSendDays",
		headingSingle = "Feature.InExperienceIntervention.Description.CannotSend1Day",
	},

	{
		threshold = 59,
		unit = 60,
		headingPlural = "Feature.InExperienceIntervention.Description.CannotSendHours",
		headingSingle = "Feature.InExperienceIntervention.Description.CannotSend1Hour",
	},

	{
		threshold = 1,
		unit = 1,
		headingPlural = "Feature.InExperienceIntervention.Description.CannotSend",
		headingSingle = "Feature.InExperienceIntervention.Description.CannotSend1Min",
	},
}

local function determineToastDuration(seconds: number)
	local formatted = ""

	for _, item in list do
		if item.threshold <= seconds then
			local number = math.ceil(seconds / item.unit)

			if number == 1 then
				formatted = localization:Format(item.headingSingle)
			else
				formatted = localization:Format(item.headingPlural, { number = number })
			end

			break
		end
	end

	return formatted
end

return determineToastDuration