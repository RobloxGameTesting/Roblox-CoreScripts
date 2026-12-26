local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local LocalizationService = game:GetService("LocalizationService")
local Localization = require(parent.RobloxAppLocales).Localization
local localization = Localization.new(LocalizationService.RobloxLocaleId)

local list = {
	{
		threshold = 86400,
		headingPlural = "Feature.InExperienceIntervention.Heading.ChatSuspension.Plural",
		headingSingle = "Feature.InExperienceIntervention.Heading.ChatSuspension.1Day",
		descriptionActive = "Feature.InExperienceIntervention.Description.ChatSuspension.Days",

		descriptionActiveFormatFunction = function(seconds: number): string
			return tostring(math.ceil(seconds / 86400))
		end,
		descriptionExpired = "Feature.InExperienceIntervention.Description.ChatSuspension.Day.Expired",
		unitInSeconds = 86400,
	},
	{
		threshold = 3600,
		headingPlural = "Feature.InExperienceIntervention.Heading.ChatSuspension.MultiHour",
		headingSingle = "Feature.InExperienceIntervention.Heading.ChatSuspension.1Hour",
		descriptionActive = "Feature.InExperienceIntervention.Description.ChatSuspension.Hours",
		descriptionActiveFormatFunction = function(p: number)
			return DateTime.fromUnixTimestamp(p)
				:FormatUniversalTime("HH:mm", LocalizationService.RobloxLocaleId)
		end,
		descriptionExpired = "Feature.InExperienceIntervention.Description.ChatSuspension.Hour.Expired",
		unitInSeconds = 3600,
	},
	{
		threshold = 1,
		headingPlural = "Feature.InExperienceIntervention.Heading.ChatSuspension.MultiMinute",
		headingSingle = "Feature.InExperienceIntervention.Heading.ChatSuspension.1Minute",
		descriptionActive = "Feature.InExperienceIntervention.Description.ChatSuspension.Minutes",

		descriptionActiveFormatFunction = function(p: number)
			return DateTime.fromUnixTimestamp(p)
				:FormatUniversalTime("mm:ss", LocalizationService.RobloxLocaleId)
		end,
		descriptionExpired = "Feature.InExperienceIntervention.Description.ChatSuspension.Minute.Expired",
		unitInSeconds = 60,
	},
}

local function fn(unitInSeconds: number, flag: boolean)
	if flag then
		return localization:Format("Feature.InExperienceIntervention.Heading.ChatSuspension.Expired")
	end

	local formatted = ""

	for _, item in list do
		if unitInSeconds == item.unitInSeconds then
			formatted = localization:Format(item.headingSingle)
			break
		elseif item.threshold < unitInSeconds then
			local number = math.ceil(unitInSeconds / item.unitInSeconds)
			formatted = localization:Format(item.headingPlural, { number = number })
			break
		end
	end

	return formatted
end

local function determineChatTimeoutInfo(value, seconds: number?)
	if value == nil or seconds == nil then
		return 0, "", ""
	end

	local now = DateTime.now()
	local unixTimestampDifference = math.max(value.UnixTimestamp - now.UnixTimestamp, 0)
	local unitInSeconds = seconds / 1_000_000_000
	local flag = unixTimestampDifference <= 0

	local formatted = ""
	local result = fn(unitInSeconds, flag)

	for _, item in list do
		if flag then
			if unitInSeconds >= item.threshold then
				formatted = localization:Format(item.descriptionExpired, {
					number = math.ceil(unitInSeconds / item.unitInSeconds),
				})
				break
			end
		elseif unixTimestampDifference >= item.threshold then
			formatted = localization:Format(item.descriptionActive, {
				number = item.descriptionActiveFormatFunction(unixTimestampDifference),
			})
			break
		end
	end

	return unixTimestampDifference, result, formatted
end

return determineChatTimeoutInfo