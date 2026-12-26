local MomentsCommon = script:FindFirstAncestor("MomentsCommon")
local parent = MomentsCommon.Parent

local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local SupportedTelemetryBackends = SocialLuaAnalytics.Analytics.Enums.SupportedTelemetryBackends

local RealtimeEventNames = require(script.Parent.RealtimeEventNames)
local FFlagMomentsParentTimeLimit = require(MomentsCommon.Flags.FFlagMomentsParentTimeLimit)

local Telemetry = SocialLuaAnalytics.Telemetry

local bySource = {
	watch_tab = "watch_tab",
	deeplink = "deeplink",
	profile = "profile",
	flyout_menu = "flyout_menu",
}

local function normalizeViewSource(source: string) -- 4 equivalent calls inferred from this helper
	return bySource[source] or "unknown"
end

local function normalizeRequestFailureReason(failureReason: string?): string? -- 2 equivalent calls inferred from this helper
	if failureReason == nil or failureReason == "" then
		return "unknown"
	end
	if failureReason == "requestFailed" or failureReason == "malformedResponse" then
		return failureReason
	end
	if FFlagMomentsParentTimeLimit and failureReason == "parentalTimeLimitReached" then
		return failureReason
	end
	return "unknown"
end

local function normalizeMediaFailureReason(text: string?): string
	if text == nil or text == "" then
		return "unknown"
	end
	if string.find(text, "video load errored:", 1, true) == 1 then
		return "videoLoadErrored"
	elseif string.find(text, "video load failed:", 1, true) == 1 then
		return "videoLoadFailed"
	elseif string.find(text, "screenshot load failed:", 1, true) == 1 then
		return "screenshotLoadFailed"
	end
	return "unknown"
end

local byAction = {
	reaction_add = "reaction_add",
	reaction_remove = "reaction_remove",
	share = "share",
	join = "join",
	report = "report",
	report_click = "report_click",
}

local function normalizeEngagementAction(action: string) -- 1 equivalent call inferred from this helper
	return byAction[action] or "unknown"
end

local byStep = {
	create_intent = "create_intent",
	gallery_selected = "gallery_selected",
	published = "published",
	upload = "upload",
	post_review = "post_review",
}

local function normalizeCreationStep(step: string) -- 1 equivalent call inferred from this helper
	return byStep[step] or "unknown"
end

local function normalizeCreationStatus(status: string): string -- 1 equivalent call inferred from this helper
	return if status == "success" or status == "failed" then status else "unknown"
end

local byReason = {
	Moderated = "moderated",
	CaptureModerated = "moderated",
	UploadQuotaReached = "quota",
	Timeout = "timeout",
	StartUploadFailed = "startFailed",
	RegistrationFailed = "registrationFailed",
	PollError = "pollError",
	NetworkError = "network",
	ServerError = "serverError",
	InvalidRequest = "invalidRequest",
	GenericFailure = "generic",
}

local function normalizeUploadFailureReason(reason: string) -- 1 equivalent call inferred from this helper
	return byReason[reason] or "unknown"
end

local byReason2 = {
	malformed = "malformed",
	duplicate = "duplicate",
	moderated = "moderated",
	deleted = "deleted",
}

local function normalizeFilterReason(reason: string) -- 1 equivalent call inferred from this helper
	return byReason2[reason] or "unknown"
end

local byEditType = {
	music = "music",
	trim = "trim",
	text_overlay = "text_overlay",
	sticker = "sticker",
	description = "description",
	tts = "tts",
}

local function normalizePublishedEditType(editType: string) -- 1 equivalent call inferred from this helper
	return byEditType[editType] or "unknown"
end

local byTool = {
	music = "music",
	trim = "trim",
	text = "text",
	sticker = "sticker",
	generateText = "generateText",
	voice = "voice",
}

local function normalizeEditTool(tool: string) -- 2 equivalent calls inferred from this helper
	return byTool[tool] or "unknown"
end

local function normalizeCaptureType(captureType: string): string -- 1 equivalent call inferred from this helper
	return if captureType == "screenshot" or captureType == "video" then captureType else "unknown"
end

local function normalizeGenerateTextStatus(status: string): string -- 1 equivalent call inferred from this helper
	return if status == "succeeded" or status == "failed" or status == "filtered" then status else "unknown"
end

local function normalizeCommentsSurface(surface: string): string -- 7 equivalent calls inferred from this helper
	return if surface == "watch_tab" or surface == "profile" then surface else "unknown"
end

local byStatus = {
	attempted = "attempted",
	succeeded = "succeeded",
	failed = "failed",
}

local function normalizeCommentsListLoadStatus(status: string) -- 1 equivalent call inferred from this helper
	return byStatus[status] or "unknown"
end

local byLoadType = {
	initial = "initial",
	pagination = "pagination",
	refresh = "refresh",
}

local function normalizeCommentsLoadType(loadType: string) -- 1 equivalent call inferred from this helper
	return byLoadType[loadType] or "unknown"
end

local byStatus2 = {
	attempted = "attempted",
	success = "success",
	rejected = "rejected",
	failed = "failed",
	unknown = "unknown",
	cancelled = "cancelled",
}

local function normalizeCommentPostStatus(status: string) -- 1 equivalent call inferred from this helper
	return byStatus2[status] or "unknown"
end

local function normalizeCommentsFailureReason(failureReason: string?): string? -- 4 equivalent calls inferred from this helper
	return (failureReason == nil or string.find(failureReason, "^unknown_") ~= nil) and "unknown" or failureReason
end

local set = {
	rejected = true,
	failed = true,
	unknown = true,
}

local byStatus3 = {
	attempted = "attempted",
	succeeded = "succeeded",
	failed = "failed",
}

local function normalizeCommentRequestStatus(status: string) -- 3 equivalent calls inferred from this helper
	return byStatus3[status] or "unknown"
end

local function normalizeCommentReactionAction(action: string): string -- 1 equivalent call inferred from this helper
	return if action == "add" or action == "remove" then action else "unknown"
end

local function normalizeCommentDeleteStatus(status: string) -- 1 equivalent call inferred from this helper
	if status == "already_deleted" then return status end
	return normalizeCommentRequestStatus(status) -- inferred equivalent call
end
local function normalizeCommentReportStatus(status: string): string -- 1 equivalent call inferred from this helper
	return if status == "clicked" then status else "unknown"
end

local byQuery = {
	views = "views",
	lifetime_views = "lifetime_views",
	lifetime_watch_time = "lifetime_watch_time",
	lifetime_watch_time_no_replay = "lifetime_watch_time_no_replay",
	lifetime_joins = "lifetime_joins",
}

local function normalizePostInsightsQuery(query: string) -- 2 equivalent calls inferred from this helper
	return byQuery[query] or "unknown"
end

local function normalizePostInsightsRequestStatus(status: string): string -- 2 equivalent calls inferred from this helper
	return if status == "success" or status == "failed" then status else "unknown"
end

local function normalizeCommentTranslationShown(status: string): string -- 1 equivalent call inferred from this helper
	return if status == "translated" or status == "original" then status else "unknown"
end

local function normalizeTimeLimitState(state: string): string -- 1 equivalent call inferred from this helper
	return if state == "time_up" or state == "moments_off" then state else "unknown"
end

local byKind = {
	comments = "comments",
	reactionMilestone = "reactionMilestone",
	likes = "likes",
	rollup = "rollup",
}

local function normalizeEngagementToastKind(kind: string) -- 1 equivalent call inferred from this helper
	return byKind[kind] or "unknown"
end

local byAction2 = {
	opened = "opened",
	submitted = "submitted",
	result_pressed = "result_pressed",
	recommendation_pressed = "recommendation_pressed",
	closed = "closed",
}

local function normalizeSearchAction(action: string) -- 1 equivalent call inferred from this helper
	return byAction2[action] or "unknown"
end

local byStatus4 = {
	ready = "ready",
	empty = "empty",
	failed = "failed",
}

local function normalizeSearchResultStatus(status: string) -- 2 equivalent calls inferred from this helper
	return byStatus4[status] or "unknown"
end

local function formatFeedOperationInfo(data, callback) -- 1 equivalent call inferred from this helper
	local state = {
		status = data.status,
		feedType = data.feedType,
	}
	if data.status == "failed" then
		state.failureReason = callback(data.failureReason)
	end
	return state
end

return {
	[RealtimeEventNames.MomentsFeedLoadAttempt] = Telemetry.new({
		name = RealtimeEventNames.MomentsFeedLoadAttempt,
		description = "Counts Moments feed load attempts in real time, providing the denominator for feed outcome rates.",
		lastUpdated = { 2026, 7, 30 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { feedType = value.feedType }
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsFeedState] = Telemetry.new({
		name = RealtimeEventNames.MomentsFeedState,
		description = "Counts completed Moments top-of-feed outcomes in real time, dimensioned by status, feed type, and bounded failure reason.",
		lastUpdated = { 2026, 7, 30 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					local state = {
						status = data.status,
						feedType = data.feedType,
					}
					if data.status == "failed" then
						state.failureReason = normalizeRequestFailureReason(data.failureReason) -- inferred equivalent call
					end
					return state
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsFeedLoadMore] = Telemetry.new({
		name = RealtimeEventNames.MomentsFeedLoadMore,
		description = "Counts attempted and failed Moments pagination requests in real time.",
		lastUpdated = { 2026, 7, 30 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					local state = {
						status = data.status,
						feedType = data.feedType,
					}
					if data.status == "failed" then
						state.failureReason = normalizeRequestFailureReason(data.failureReason) -- inferred equivalent call
					end
					return state
				end,
			},
		},
	}),

	[RealtimeEventNames.MomentsFeedMediaLoad] = Telemetry.new({
		name = RealtimeEventNames.MomentsFeedMediaLoad,
		description = "Counts attempted and failed unique Moments media loads in the coordinator download window.",
		lastUpdated = { 2026, 7, 30 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					return formatFeedOperationInfo(data, normalizeMediaFailureReason) -- inferred equivalent call
				end,
			},
		},
	}),

	[RealtimeEventNames.MomentsSurfaceLoadAbort] = Telemetry.new({
		name = RealtimeEventNames.MomentsSurfaceLoadAbort,
		description = "Counts Moments surface loads that end before the first frame, dimensioned by bounded abort reason.",
		lastUpdated = { 2026, 7, 30 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { reason = value.reason }
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsViewBegan] = Telemetry.new({
		name = RealtimeEventNames.MomentsViewBegan,
		description = "Counts Moments views in real time, dimensioned by a bounded source.",
		lastUpdated = { 2026, 7, 30 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						source = normalizeViewSource(value.source), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsSessionStarted] = Telemetry.new({
		name = RealtimeEventNames.MomentsSessionStarted,
		description = "Counts Moments session starts in real time, dimensioned by a bounded entry source.",
		lastUpdated = { 2026, 8, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						source = normalizeViewSource(value.source), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsSessionEnded] = Telemetry.new({
		name = RealtimeEventNames.MomentsSessionEnded,
		description = "Counts Moments session ends in real time, dimensioned by a bounded entry source.",
		lastUpdated = { 2026, 8, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						source = normalizeViewSource(value.source), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsSessionHeartbeat] = Telemetry.new({
		name = RealtimeEventNames.MomentsSessionHeartbeat,
		description = "Counts periodic heartbeats emitted while a Moments session is active; multiply the per-second rate by the heartbeat interval to estimate concurrent sessions (CCU).",
		lastUpdated = { 2026, 8, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						source = normalizeViewSource(value.source), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsEngagement] = Telemetry.new({
		name = RealtimeEventNames.MomentsEngagement,
		description = "Counts Moments engagement actions (reactions, shares, joins, report submissions, report clicks, experience-detail opens) in real time, dimensioned by a bounded action.",
		lastUpdated = { 2026, 10, 2 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						action = normalizeEngagementAction(value.action), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCreationStep] = Telemetry.new({
		name = RealtimeEventNames.MomentsCreationStep,
		description = "Counts Moments creation-flow steps in real time, dimensioned by bounded step and (for upload) status.",
		lastUpdated = { 2026, 8, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					local v = {
						step = normalizeCreationStep(data.step), -- inferred equivalent call
					}
					if data.status ~= nil then
						v.status = normalizeCreationStatus(data.status) -- inferred equivalent call
					end

					if data.reason ~= nil then
						v.reason = normalizeUploadFailureReason(data.reason) -- inferred equivalent call
					end
					return v
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsFeedItemsReceived] = Telemetry.new({
		name = RealtimeEventNames.MomentsFeedItemsReceived,
		description = "Counts feed items received from the backend before client-side filtering; the denominator for the filtered-item rate.",
		lastUpdated = { 2026, 8, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { feedType = value.feedType }
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsFeedItemFiltered] = Telemetry.new({
		name = RealtimeEventNames.MomentsFeedItemFiltered,
		description = "Counts feed items the client dropped, dimensioned by bounded reason. deleted/moderated are dropped by the feed source's availability filter; malformed/duplicate are dropped by the feed store's dedupe. Denominator is MomentsFeedItemsReceived.",
		lastUpdated = { 2026, 8, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						reason = normalizeFilterReason(value.reason), -- inferred equivalent call
						feedType = value.feedType,
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsPublishedWithEdit] = Telemetry.new({
		name = RealtimeEventNames.MomentsPublishedWithEdit,
		description = "Counts published moments carrying each edit type (one increment per edit type present), dimensioned by bounded editType.",
		lastUpdated = { 2026, 8, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						editType = normalizePublishedEditType(value.editType), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsPublishedEditCount] = Telemetry.new({
		name = RealtimeEventNames.MomentsPublishedEditCount,
		description = "Counts published moments by how many edit types they carry, dimensioned by a bounded bucket (0/1/2/3plus).",
		lastUpdated = { 2026, 8, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { bucket = value.bucket }
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsPublishedByCaptureType] = Telemetry.new({
		name = RealtimeEventNames.MomentsPublishedByCaptureType,
		description = "Counts published moments by bounded capture type (screenshot/video).",
		lastUpdated = { 2026, 8, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						captureType = normalizeCaptureType(value.captureType), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsEditToolOpened] = Telemetry.new({
		name = RealtimeEventNames.MomentsEditToolOpened,
		description = "Counts creation edit-tool opens, dimensioned by bounded tool (music/trim/text/sticker/generateText/voice).",
		lastUpdated = { 2026, 8, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { tool = normalizeEditTool(value.tool) } -- inferred equivalent call
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsEditToolAbandoned] = Telemetry.new({
		name = RealtimeEventNames.MomentsEditToolAbandoned,
		description = "Counts creation edit-tool cancels (Back without applying), dimensioned by bounded tool. Pairs with MomentsEditToolOpened for an open→apply conversion.",
		lastUpdated = { 2026, 8, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { tool = normalizeEditTool(value.tool) } -- inferred equivalent call
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsGenerateText] = Telemetry.new({
		name = RealtimeEventNames.MomentsGenerateText,
		description = "Counts AI generate-text attempts by bounded status (succeeded/failed/filtered).",
		lastUpdated = { 2026, 8, 17 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						status = normalizeGenerateTextStatus(value.status), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCommentsListLoad] = Telemetry.new({
		name = RealtimeEventNames.MomentsCommentsListLoad,
		description = "Counts Moments comment list requests in real time by bounded status, load type, surface and (failed only) failure reason. Mirrors the product list-load events.",
		lastUpdated = { 2026, 9, 29 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					local commentsListLoadStatus = normalizeCommentsListLoadStatus(data.status) -- inferred equivalent call
					local state = {
						status = commentsListLoadStatus,
						loadType = normalizeCommentsLoadType(data.loadType), -- inferred equivalent call
						surface = normalizeCommentsSurface(data.surface), -- inferred equivalent call
					}
					if commentsListLoadStatus == "failed" then
						state.failureReason = normalizeCommentsFailureReason(data.failureReason) -- inferred equivalent call
					end
					return state
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCommentPost] = Telemetry.new({
		name = RealtimeEventNames.MomentsCommentPost,
		description = "Counts Moments comment post requests and outcomes in real time by bounded status, surface and (rejected/failed/unknown only) failure reason. Mirrors the product post events.",
		lastUpdated = { 2026, 9, 29 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					local commentPostStatus = normalizeCommentPostStatus(data.status) -- inferred equivalent call
					local state = {
						status = commentPostStatus,
						surface = normalizeCommentsSurface(data.surface), -- inferred equivalent call
					}
					if set[commentPostStatus] then
						state.failureReason = normalizeCommentsFailureReason(data.failureReason) -- inferred equivalent call
					end
					return state
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCommentReaction] = Telemetry.new({
		name = RealtimeEventNames.MomentsCommentReaction,
		description = "Counts Moments comment reaction requests in real time, one attempt per network request including retries, by bounded status, action (add/remove), surface and (failed only) failure reason.",
		lastUpdated = { 2026, 10, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					local commentRequestStatus = normalizeCommentRequestStatus(data.status) -- inferred equivalent call
					local state = {
						status = commentRequestStatus,
						action = normalizeCommentReactionAction(data.action), -- inferred equivalent call
						surface = normalizeCommentsSurface(data.surface), -- inferred equivalent call
					}
					if commentRequestStatus == "failed" then
						state.failureReason = normalizeCommentsFailureReason(data.failureReason) -- inferred equivalent call
					end
					return state
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCommentDelete] = Telemetry.new({
		name = RealtimeEventNames.MomentsCommentDelete,
		description = "Counts Moments comment delete requests and outcomes in real time by bounded status (already_deleted = the server reported the comment gone), surface and (failed only) failure reason.",
		lastUpdated = { 2026, 10, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(data)
					local commentDeleteStatus = normalizeCommentDeleteStatus(data.status) -- inferred equivalent call
					local state = {
						status = commentDeleteStatus,
						surface = normalizeCommentsSurface(data.surface), -- inferred equivalent call
					}
					if commentDeleteStatus == "failed" then
						state.failureReason = normalizeCommentsFailureReason(data.failureReason) -- inferred equivalent call
					end
					return state
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCommentReport] = Telemetry.new({
		name = RealtimeEventNames.MomentsCommentReport,
		description = "Counts Moments comment report flow opens in real time by surface, including Block and Report. Counted at the same point as the product report-click event; submission happens in the host abuse-report flow.",
		lastUpdated = { 2026, 10, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						status = normalizeCommentReportStatus(value.status), -- inferred equivalent call
						surface = normalizeCommentsSurface(value.surface), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCommentAuthorBlock] = Telemetry.new({
		name = RealtimeEventNames.MomentsCommentAuthorBlock,
		description = "Counts blocks of a comment author started from a Moments comment in real time by bounded status (attempted on confirm, then succeeded/failed) and surface.",
		lastUpdated = { 2026, 10, 1 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						status = normalizeCommentRequestStatus(value.status), -- inferred equivalent call
						surface = normalizeCommentsSurface(value.surface), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsPostInsightsRequest] = Telemetry.new({
		name = RealtimeEventNames.MomentsPostInsightsRequest,
		description = "Counts Post insights Creator Analytics (CAaaS) request outcomes in real time, once per query per page open, by bounded query (views series or one of the four lifetime totals) and status (success or failed).",
		lastUpdated = { 2026, 11, 10 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						query = normalizePostInsightsQuery(value.query), -- inferred equivalent call
						status = normalizePostInsightsRequestStatus(value.status), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsPostInsightsRequestLatency] = Telemetry.new({
		name = RealtimeEventNames.MomentsPostInsightsRequestLatency,
		description = "Post insights Creator Analytics (CAaaS) request latency in ms, as a stat (p50/p95/p99), by bounded query and status. Same requests as MomentsPostInsightsRequest: each query's first request on a cold page open, including the gateway's polling.",
		lastUpdated = { 2026, 11, 6 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryStat,
				format = function(value)
					return {
						query = normalizePostInsightsQuery(value.query), -- inferred equivalent call
						status = normalizePostInsightsRequestStatus(value.status), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsCommentTranslationToggle] = Telemetry.new({
		name = RealtimeEventNames.MomentsCommentTranslationToggle,
		description = "Counts taps on a Moments comment's translation toggle in real time by the text shown after the tap (translated/original) and surface. Counted at the same point as the product translation-toggled event.",
		lastUpdated = { 2026, 11, 5 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return {
						status = normalizeCommentTranslationShown(value.status), -- inferred equivalent call
						surface = normalizeCommentsSurface(value.surface), -- inferred equivalent call
					}
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsTimeLimitShown] = Telemetry.new({
		name = RealtimeEventNames.MomentsTimeLimitShown,
		description = "Counts the parent-managed daily limit's screens in real time by state: time_up (today's limit is used up) or moments_off (the limit is 0). Counted at the same point as the product time-limit-shown event.",
		lastUpdated = { 2026, 11, 12 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { state = normalizeTimeLimitState(value.state) } -- inferred equivalent call
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsEngagementToastShown] = Telemetry.new({
		name = RealtimeEventNames.MomentsEngagementToastShown,
		description = "Counts engagement toasts shown in Moments in real time by kind: comments, reactionMilestone, likes or rollup (a digest). Counted at the same point as the product engagement-toast-shown event.",
		lastUpdated = { 2026, 11, 17 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { kind = normalizeEngagementToastKind(value.kind) } -- inferred equivalent call
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsSearchAction] = Telemetry.new({
		name = RealtimeEventNames.MomentsSearchAction,
		description = "Counts Moments search UI funnel actions in real time by bounded action (opened, submitted, result_pressed, recommendation_pressed, closed). Counted at the same points as the product search UI events.",
		lastUpdated = { 2026, 12, 4 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { action = normalizeSearchAction(value.action) } -- inferred equivalent call
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsSearchResults] = Telemetry.new({
		name = RealtimeEventNames.MomentsSearchResults,
		description = "Counts Moments search first-page request outcomes in real time by bounded status (ready, empty, failed). Counted at the same points as SearchResultsReady and SearchResultsFailed.",
		lastUpdated = { 2026, 12, 4 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryCounter,
				incrementValue = 1,
				format = function(value)
					return { status = normalizeSearchResultStatus(value.status) } -- inferred equivalent call
				end,
			},
		},
	}),
	[RealtimeEventNames.MomentsSearchLatency] = Telemetry.new({
		name = RealtimeEventNames.MomentsSearchLatency,
		description = "Moments search first-page request latency in ms, as a stat (p50/p95/p99), by bounded status (ready, empty, failed).",
		lastUpdated = { 2026, 12, 4 },
		throttlingThousandths = 10000,
		backendsList = {
			{
				type = SupportedTelemetryBackends.RobloxTelemetryStat,
				format = function(value)
					return { status = normalizeSearchResultStatus(value.status) } -- inferred equivalent call
				end,
			},
		},
	}),
}