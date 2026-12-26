local HttpService = game:GetService("HttpService")
local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local MomentsCommon = require(parent.MomentsCommon)
local EventNames = MomentsCommon.Analytics.EventNames
local reportMomentsComments = MomentsCommon.Analytics.reportMomentsComments
local reportMomentsCommentAction = MomentsCommon.Analytics.reportMomentsCommentAction

local function createCommentsAnalyticsSession(
	feedItemId: string,
	surface: string,
	callback,
	p,
	p2: string?,
	callback2,
	callback3
)
	local fn = p or MomentsCommon.Analytics.fireAnalyticsEvent
	local commentPanelSessionId = p2 or HttpService:GenerateGUID(false)
	local flag = false
	local flag2 = false
	local flag3 = false

	local function logEvent(p, options)
		if flag3 or not callback() then
			return
		end
		local clone = table.clone(options or {})
		clone.feedItemId = feedItemId
		clone.surface = surface
		clone.commentPanelSessionId = commentPanelSessionId
		fn(p, clone)
		reportMomentsComments(p, clone, callback2)
	end

	local function logRealtimeEvent(p, p3)
		if flag3 or not callback() then
			return
		end
		local clone = table.clone(p3)
		clone.surface = surface
		reportMomentsCommentAction(p, clone, callback2)
	end

	return {
		open = function()
			if not flag2 then
				flag2 = true
				logEvent(EventNames.MomentCommentsPanelOpened, if callback3 then callback3() else nil)
			end
		end,
		startView = function()
			if not flag3 then
				flag = true
			end
		end,
		finishView = function(closeReason: string)
			if flag then
				flag = false
				logEvent(EventNames.MomentCommentsPanelClosed, { closeReason = closeReason })
			end
		end,
		cancel = function()
			flag3 = true
			flag = false
		end,
		logEvent = logEvent,
		logRealtimeEvent = logRealtimeEvent,
	}
end

return createCommentsAnalyticsSession