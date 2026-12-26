local list = {
	{
		limitMs = 3_600_000,
		unitMs = 60000,
		oneKey = "TimestampOneMinuteAbbreviated",
		pluralKey = "TimestampMinutesAbbreviatedPlural",
		argName = "num_minutes",
	},
	{
		limitMs = 86_400_000,
		unitMs = 3_600_000,
		oneKey = "TimestampOneHourAbbreviated",
		pluralKey = "TimestampHoursAbbreviatedPlural",
		argName = "num_hours",
	},
	{
		limitMs = 604_800_000,
		unitMs = 86_400_000,
		oneKey = "TimestampOneDayAbbreviated",
		pluralKey = "TimestampDaysAbbreviatedPlural",
		argName = "num_days",
	},
	{
		limitMs = 2_592_000_000,
		unitMs = 604_800_000,
		oneKey = "TimestampOneWeekAbbreviated",
		pluralKey = "TimestampWeeksAbbreviatedPlural",
		argName = "num_weeks",
	},
}

local function getRelativeTimestampLabel(p: number, p2: number, callback, callback2)
	local clamped = math.max(p2 - p, 0)

	if clamped < 60000 then
		return callback("Feature.Chat.Label.TimestampNow")
	end

	for _, item in list do
		if clamped < item.limitMs then
			local v = clamped // item.unitMs
			if v == 1 then
				return callback("Feature.Chat.Label." .. item.oneKey)
			end
			return callback("Feature.Chat.Label." .. item.pluralKey, { [item.argName] = v })
		end
	end

	return callback2(p, p2)
end

return getRelativeTimestampLabel