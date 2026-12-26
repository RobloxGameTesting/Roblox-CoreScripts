local EventNames = require(script.Parent.EventNames)
local RealtimeEventNames = require(script.Parent.RealtimeEventNames)
local RealtimeTelemetryActionList = require(script.Parent.RealtimeTelemetryActionList)
local realtimeTelemetryEmitter = require(script.Parent.realtimeTelemetryEmitter)

local dict = {
	[EventNames.MomentCommentsListLoadAttempted] = {
		counter = RealtimeEventNames.MomentsCommentsListLoad,
		status = "attempted",
	},
	[EventNames.MomentCommentsListLoadSucceeded] = {
		counter = RealtimeEventNames.MomentsCommentsListLoad,
		status = "succeeded",
	},
	[EventNames.MomentCommentsListLoadFailed] = {
		counter = RealtimeEventNames.MomentsCommentsListLoad,
		status = "failed",
	},
	[EventNames.MomentCommentPostAttempted] = {
		counter = RealtimeEventNames.MomentsCommentPost,
		status = "attempted",
	},
	[EventNames.MomentCommentPostResult] = {
		counter = RealtimeEventNames.MomentsCommentPost,
		statusField = "outcome",
	},
	[EventNames.MomentCommentTranslationToggled] = {
		counter = RealtimeEventNames.MomentsCommentTranslationToggle,
		statusField = "isTranslationShown",
		statusLabels = { ["true"] = "translated", ["false"] = "original" },
	},
}

local set = {
	[RealtimeEventNames.MomentsCommentReaction] = true,
	[RealtimeEventNames.MomentsCommentDelete] = true,
	[RealtimeEventNames.MomentsCommentReport] = true,
	[RealtimeEventNames.MomentsCommentAuthorBlock] = true,
}

local function emit(key, p, callback) -- 2 equivalent calls inferred from this helper
	(callback or realtimeTelemetryEmitter.emit)(RealtimeTelemetryActionList[key], p)
end

local function reportMomentsComments(key: string, data, callback)
	local entry = dict[key]
	if entry == nil then
		return
	end
	local status = entry.status
	if status == nil and entry.statusField ~= nil then
		status = data[entry.statusField]
		local statusLabels = entry.statusLabels
		if statusLabels ~= nil and status ~= nil then
			status = statusLabels[status]
		end
	end
	emit(entry.counter, { -- inferred equivalent call
		status = status or "",
		loadType = data.loadType,
		surface = data.surface or "",
		failureReason = data.failureReason,
	}, callback)
end

local function reportMomentsCommentAction(key: string, options, callback)
	if not set[key] then
		return
	end
	emit(key, { -- inferred equivalent call
		status = options.status or "",
		action = options.action,
		surface = options.surface or "",
		failureReason = options.failureReason,
	}, callback)
end

return {
	reportMomentsComments = reportMomentsComments,
	reportMomentsCommentAction = reportMomentsCommentAction,
}