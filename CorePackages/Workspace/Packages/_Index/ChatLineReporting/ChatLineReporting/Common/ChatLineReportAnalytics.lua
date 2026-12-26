local ChatLineReporting = script:FindFirstAncestor("ChatLineReporting")
local EventIngestService = game:GetService("EventIngestService")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")
local parent = ChatLineReporting.Parent

local eventIngest = require(parent.Analytics).AnalyticsReporters.EventIngest
local analytics = require(parent.Analytics).Analytics.new(RbxAnalyticsService)
local Cryo = require(parent.Cryo)

local Types = require(ChatLineReporting.Common.Types)

local defineFastStrings = {
	ReportTimeSpent = game:DefineFastString("ChatLineReportingTimeSpentStat", "TimeSpent"),
	SubmittedAbuseType = game:DefineFastString("ChatLineReportingSubmittedAbuseTypeStat", "SubmittedAbuseType"),
}

function submitAnalytics(data, interaction_type: number, mute_button_clicked: boolean)
	local object = eventIngest.new(EventIngestService)
	local diag = analytics.Diag

	local accumulated_time_ms = math.floor(workspace:GetServerTimeNow() * 1000 - data.accumulated_time_ms)
	local joined = Cryo.Dictionary.join(data, {
		accumulated_time_ms = accumulated_time_ms,
		interaction_type = interaction_type,
		mute_button_clicked = mute_button_clicked,
	})

	local text = data.context .. "_" .. defineFastStrings.ReportTimeSpent
	local text2 = data.context .. "_" .. defineFastStrings.SubmittedAbuseType .. "_" .. data.reason_selection

	diag:reportStats(text, accumulated_time_ms)
	diag:reportCounter(text2, 1)
	object:sendEventDeferred(data.context, data.event_type, joined)
end

return submitAnalytics