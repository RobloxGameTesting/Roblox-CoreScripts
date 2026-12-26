local LocalizationService = game:GetService("LocalizationService")

local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local DateTime2 = require(parent.Time).DateTime
local Localization = require(parent.RobloxAppLocales).Localization

local RobloxLocaleId = LocalizationService.RobloxLocaleId
local localization = Localization.new(RobloxLocaleId)

return function(object)
	local elapsed = DateTime.now().UnixTimestamp - object.dateTime.UnixTimestamp

	if elapsed < 60 then
		return localization:Format("Feature.Chat.Label.TimestampNow")
	elseif elapsed < 3600 then
		local num_minutes = math.floor(elapsed / 60)
		if num_minutes == 1 then
			return localization:Format("Feature.Chat.Label.TimestampOneMinuteAbbreviated")
		end
		return localization:Format("Feature.Chat.Label.TimestampMinutesAbbreviatedPlural", {
			num_minutes = num_minutes,
		})
	end
	if elapsed < 86400 then
		local num_hours = math.floor(elapsed / 3600)
		if num_hours == 1 then
			return localization:Format("Feature.Chat.Label.TimestampOneHourAbbreviated")
		end
		return localization:Format("Feature.Chat.Label.TimestampHoursAbbreviatedPlural", { num_hours = num_hours })
	end
	if elapsed < 604800 then
		local num_days = math.floor(elapsed / 86400)
		if num_days == 1 then
			return localization:Format("Feature.Chat.Label.TimestampOneDayAbbreviated")
		end
		return localization:Format("Feature.Chat.Label.TimestampDaysAbbreviatedPlural", { num_days = num_days })
	end
	if elapsed < 2_592_000 then
		local num_weeks = math.floor(elapsed / 604800)
		if num_weeks == 1 then
			return localization:Format("Feature.Chat.Label.TimestampOneWeekAbbreviated")
		end
		return localization:Format("Feature.Chat.Label.TimestampWeeksAbbreviatedPlural", { num_weeks = num_weeks })
	end

	return object:Format("ll")
end