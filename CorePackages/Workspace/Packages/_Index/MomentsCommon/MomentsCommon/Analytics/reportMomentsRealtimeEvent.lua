local RealtimeEventNames = require(script.Parent.RealtimeEventNames)
local RealtimeTelemetryActionList = require(script.Parent.RealtimeTelemetryActionList)
local realtimeTelemetryEmitter = require(script.Parent.realtimeTelemetryEmitter)

local function emit(realtimeTelemetryAction, p, callback) -- 26 equivalent calls inferred from this helper
	(callback or realtimeTelemetryEmitter.emit)(realtimeTelemetryAction, p)
end

local function reportMomentsFeedLoadAttempt(feedType: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsFeedLoadAttempt], { -- inferred equivalent call
		feedType = feedType,
	}, callback)
end

local function reportMomentsFeedState(status, feedType: string, failureReason: string?, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsFeedState], { -- inferred equivalent call
		status = status,
		feedType = feedType,
		failureReason = failureReason,
	}, callback)
end

local function reportMomentsFeedLoadMore(status, feedType: string, failureReason: string?, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsFeedLoadMore], { -- inferred equivalent call
		status = status,
		feedType = feedType,
		failureReason = failureReason,
	}, callback)
end

local function reportMomentsFeedMediaLoad(status, feedType: string, failureReason: string?, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsFeedMediaLoad], { -- inferred equivalent call
		status = status,
		feedType = feedType,
		failureReason = failureReason,
	}, callback)
end

local function reportMomentsSurfaceLoadAbort(reason, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsSurfaceLoadAbort], { reason = reason }, callback) -- inferred equivalent call
end

local function reportMomentsViewBegan(source: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsViewBegan], { source = source }, callback) -- inferred equivalent call
end

local function reportMomentsSessionStarted(source: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsSessionStarted], { source = source }, callback) -- inferred equivalent call
end

local function reportMomentsSessionEnded(source: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsSessionEnded], { source = source }, callback) -- inferred equivalent call
end

local function reportMomentsSessionHeartbeat(source: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsSessionHeartbeat], { -- inferred equivalent call
		source = source,
	}, callback)
end

local function reportMomentsEngagement(action: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsEngagement], { action = action }, callback) -- inferred equivalent call
end

local function reportMomentsCreationStep(step: string, status: string?, reason: string?, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsCreationStep], { -- inferred equivalent call
		step = step,
		status = status,
		reason = reason,
	}, callback)
end

local function reportMomentsFeedItemsReceived(feedType: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsFeedItemsReceived], { -- inferred equivalent call
		feedType = feedType,
	}, callback)
end

local function reportMomentsFeedItemFiltered(reason: string, feedType: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsFeedItemFiltered], { -- inferred equivalent call
		reason = reason,
		feedType = feedType,
	}, callback)
end

local function reportMomentsPublishedWithEdit(editType: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsPublishedWithEdit], { -- inferred equivalent call
		editType = editType,
	}, callback)
end

local function reportMomentsPublishedEditCount(p: number, callback)
	local bucket = p >= 3 and "3plus" or p == 2 and "2" or p == 1 and "1" or "0"
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsPublishedEditCount], { -- inferred equivalent call
		bucket = bucket,
	}, callback)
end

local function reportMomentsPublishedByCaptureType(captureType: string, callback)
	emit( -- inferred equivalent call
		RealtimeTelemetryActionList[RealtimeEventNames.MomentsPublishedByCaptureType],
		{ captureType = captureType },
		callback
	)
end

local function reportMomentsEditToolOpened(tool: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsEditToolOpened], { tool = tool }, callback) -- inferred equivalent call
end

local function reportMomentsEditToolAbandoned(tool: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsEditToolAbandoned], { tool = tool }, callback) -- inferred equivalent call
end

local function reportMomentsGenerateText(status: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsGenerateText], { status = status }, callback) -- inferred equivalent call
end

local function reportMomentsPostInsightsRequest(query: string, status: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsPostInsightsRequest], { -- inferred equivalent call
		query = query,
		status = status,
	}, callback)
end

local function reportMomentsPostInsightsRequestLatency(query: string, status: string, statValue: number, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsPostInsightsRequestLatency], { -- inferred equivalent call
		query = query,
		status = status,
		statValue = statValue,
	}, callback)
end

local function reportMomentsTimeLimitShown(state, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsTimeLimitShown], { state = state }, callback) -- inferred equivalent call
end

local function reportMomentsEngagementToastShown(kind: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsEngagementToastShown], { kind = kind }, callback) -- inferred equivalent call
end

local function reportMomentsSearchAction(action: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsSearchAction], { action = action }, callback) -- inferred equivalent call
end

local function reportMomentsSearchResults(status: string, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsSearchResults], { status = status }, callback) -- inferred equivalent call
end

local function reportMomentsSearchLatency(status: string, statValue: number, callback)
	emit(RealtimeTelemetryActionList[RealtimeEventNames.MomentsSearchLatency], { -- inferred equivalent call
		status = status,
		statValue = statValue,
	}, callback)
end

return {
	reportMomentsFeedLoadAttempt = reportMomentsFeedLoadAttempt,
	reportMomentsFeedLoadMore = reportMomentsFeedLoadMore,
	reportMomentsFeedMediaLoad = reportMomentsFeedMediaLoad,
	reportMomentsFeedState = reportMomentsFeedState,
	reportMomentsSurfaceLoadAbort = reportMomentsSurfaceLoadAbort,
	reportMomentsViewBegan = reportMomentsViewBegan,
	reportMomentsSessionStarted = reportMomentsSessionStarted,
	reportMomentsSessionEnded = reportMomentsSessionEnded,
	reportMomentsSessionHeartbeat = reportMomentsSessionHeartbeat,
	reportMomentsEngagement = reportMomentsEngagement,
	reportMomentsCreationStep = reportMomentsCreationStep,
	reportMomentsFeedItemsReceived = reportMomentsFeedItemsReceived,
	reportMomentsFeedItemFiltered = reportMomentsFeedItemFiltered,
	reportMomentsPublishedWithEdit = reportMomentsPublishedWithEdit,
	reportMomentsPublishedEditCount = reportMomentsPublishedEditCount,
	reportMomentsPublishedByCaptureType = reportMomentsPublishedByCaptureType,
	reportMomentsEditToolOpened = reportMomentsEditToolOpened,
	reportMomentsEditToolAbandoned = reportMomentsEditToolAbandoned,
	reportMomentsGenerateText = reportMomentsGenerateText,
	reportMomentsPostInsightsRequest = reportMomentsPostInsightsRequest,
	reportMomentsPostInsightsRequestLatency = reportMomentsPostInsightsRequestLatency,
	reportMomentsTimeLimitShown = reportMomentsTimeLimitShown,
	reportMomentsEngagementToastShown = reportMomentsEngagementToastShown,
	reportMomentsSearchAction = reportMomentsSearchAction,
	reportMomentsSearchResults = reportMomentsSearchResults,
	reportMomentsSearchLatency = reportMomentsSearchLatency,
}