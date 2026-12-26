local dict = {
	month = {
		singular = "Feature.RobloxSubscription.Label.month",
		plural = "Feature.RobloxSubscription.Label.months",
	},
	year = {
		singular = "Feature.RobloxSubscription.Label.year",
		plural = "Feature.RobloxSubscription.Label.years",
	},

	week = {
		singular = "Feature.RobloxSubscription.label.week",
		plural = "Feature.RobloxSubscription.label.weeks",
	},
}

local v = {
	singular = "Feature.RobloxSubscription.Label.month",
	plural = "Feature.RobloxSubscription.Label.months",
}

local function getPeriodTypeDisplayLabel(text: string, flag: boolean)
	local text2 = string.lower(text)
	local v2 = dict[text2] or v

	if flag then
		return v2.plural
	end

	return v2.singular
end

return getPeriodTypeDisplayLabel