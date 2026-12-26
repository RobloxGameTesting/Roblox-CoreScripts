local InGameAssetReporting = script:FindFirstAncestor("InGameAssetReporting")
local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local parent = InGameAssetReporting.Parent

local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest
local analytics = require(parent.Analytics).Analytics.new(RbxAnalyticsService)
local Cryo = require(parent.Cryo)

local Types = require(InGameAssetReporting.InGameAssetReportUI.Resources.Types)

local defineFastStrings = {
	ReportTimeSpent = game:DefineFastString("InGameAssetReportingTimeSpentStat", "TimeSpent"),
	SubmittedAbuseType = game:DefineFastString("InGameAssetReportingSubmittedAbuseTypeStat", "SubmittedAbuseType"),
}

function submitAnalytics(data, interaction_type: number)
	local object = eventIngest.new(EventIngestService)
	local diag = analytics.Diag

	local accumulated_time_ms = math.floor(workspace:GetServerTimeNow() * 1000 - data.accumulated_time_ms)
	local joined = Cryo.Dictionary.join(data, {
		accumulated_time_ms = accumulated_time_ms,
		interaction_type = interaction_type,
	})

	local text = data.context .. "_" .. defineFastStrings.ReportTimeSpent
	local text2 = data.context .. "_" .. defineFastStrings.SubmittedAbuseType .. "_" .. data.reason_selection

	diag:reportStats(text, accumulated_time_ms)
	diag:reportCounter(text2, 1)
	object:sendEventDeferred(data.context, data.event_type, joined)
end

return submitAnalytics