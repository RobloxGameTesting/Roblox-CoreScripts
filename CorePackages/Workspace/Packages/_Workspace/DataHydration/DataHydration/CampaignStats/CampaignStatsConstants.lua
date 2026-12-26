local value = game:DefineFastInt("BuildAdsCampaignStatsWindowDays", 60)

return { WINDOW_DAYS = math.clamp(value, 1, 365) }