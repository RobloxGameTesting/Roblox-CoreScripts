local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAnalytics = require(parent.DataHydration.CreatorAnalytics)
local AnalyticsMetric = require(BuildExperience.Analytics.AnalyticsMetric)
local AnalyticsWindow = require(BuildExperience.Analytics.AnalyticsWindow)
local useExperienceMetricSeries = require(BuildExperience.Analytics.useExperienceMetricSeries)

local function useOverviewStats(p: number, p2, byId)
	local function latestFor(p) -- 6 equivalent calls inferred from this helper
		return if byId ~= nil then byId[p.id] else nil
	end

	local experienceMetricSeries = useExperienceMetricSeries(
		p,
		AnalyticsMetric.DailyActiveUsers,
		p2,
		latestFor(AnalyticsMetric.DailyActiveUsers) -- inferred equivalent call
	)
	local experienceMetricSeries2 = useExperienceMetricSeries(
		p,
		AnalyticsMetric.TotalPlaytime,
		p2,
		latestFor(AnalyticsMetric.TotalPlaytime) -- inferred equivalent call
	)
	local experienceMetricSeries3 = useExperienceMetricSeries(
		p,
		AnalyticsMetric.PlaythroughRate,
		p2,
		latestFor(AnalyticsMetric.PlaythroughRate) -- inferred equivalent call
	)
	local experienceMetricSeries4 = useExperienceMetricSeries(
		p,
		AnalyticsMetric.D1Retention,
		p2,
		latestFor(AnalyticsMetric.D1Retention) -- inferred equivalent call
	)
	local experienceMetricSeries5 = useExperienceMetricSeries(
		p,
		AnalyticsMetric.PayerConversion,
		p2,
		latestFor(AnalyticsMetric.PayerConversion) -- inferred equivalent call
	)
	local experienceMetricSeries6 = useExperienceMetricSeries(
		p,
		AnalyticsMetric.Arppu,
		p2,
		latestFor(AnalyticsMetric.Arppu) -- inferred equivalent call
	)

	return {
		[AnalyticsMetric.DailyActiveUsers.id] = experienceMetricSeries,
		[AnalyticsMetric.TotalPlaytime.id] = experienceMetricSeries2,
		[AnalyticsMetric.PlaythroughRate.id] = experienceMetricSeries3,
		[AnalyticsMetric.D1Retention.id] = experienceMetricSeries4,
		[AnalyticsMetric.PayerConversion.id] = experienceMetricSeries5,
		[AnalyticsMetric.Arppu.id] = experienceMetricSeries6,
	}
end

return useOverviewStats