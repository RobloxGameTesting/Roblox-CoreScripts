local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local parent = GenericAbuseReporting.Parent

local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest
local analytics = require(parent.Analytics).Analytics.new(RbxAnalyticsService)
local Cryo = require(parent.Cryo)

local AnalyticsReducer = require(script.Parent.AnalyticsReducer)

local result = require(GenericAbuseReporting.Logger):new("AbuseReport Analytics")

local defineFastStrings = {
	ReportTimeSpent = game:DefineFastString("GenericAbuseReportingTimeSpentStat", "TimeSpent"),
	SubmittedAbuseType = game:DefineFastString("GenericAbuseReportingSubmittedAbuseTypeStat", "SubmittedAbuseType"),
}

local list = { "Unspecified", "Submit", "Abandon" }

local function submitAnalytics(data, p: string)
	local diag = analytics.Diag

	diag:reportStats(data.context .. "_" .. defineFastStrings.ReportTimeSpent, data.accumulated_time_ms)

	local text = data.context .. "_" .. defineFastStrings.SubmittedAbuseType .. "_" .. data.reason_selection
	diag:reportCounter(text, 1)

	local accumulated_time_ms = math.floor(workspace:GetServerTimeNow() * 1000 - data.accumulated_time_ms)

	local union = Cryo.Dictionary.union(data, {
		accumulated_time_ms = accumulated_time_ms,
		interaction_type = (table.find(list, p) or 1) - 1,
	})

	local object = eventIngest.new(EventIngestService)
	object:sendEventDeferred(data.context, data.event_type, union)

	result:info(
		"Submitted. context: {} interaction_type: {} abuseTypeCategory: {} timeSpent (ms): {}",
		data.context,
		p,
		text,
		accumulated_time_ms
	)
end

return submitAnalytics