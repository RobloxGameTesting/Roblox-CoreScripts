local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local SharedFlags = require(parent.SharedFlags)
local MomentsGetMomentsUserStore = require(parent.DataHydration.MomentsGetMomentsUserStore)

local getLocalUserId = require(Moments.Utils.getLocalUserId)
local dispatchPostOutcome = require(script.Parent.dispatchPostOutcome)
local findPostOutcomeRecord = require(script.Parent.findPostOutcomeRecord)
local sendrPostOutcomeToast = require(script.Parent.sendrPostOutcomeToast)

local result = require(parent.Loggers).Logger:new("Moments.Upload")

local FFlagMomentsHidePostOutcomeToast = SharedFlags.FFlagMomentsHidePostOutcomeToast

local function handlePostOutcomeToast(p, callback)
	local parsed = sendrPostOutcomeToast.parse(p)
	if parsed == nil then
		result:debug(
			"event=post_outcome_toast decision=shown reason=no_outcome hasLifecycleData={}",
			tostring(p.lifecycleData ~= nil)
		)
		return
	end
	local localUserId = getLocalUserId()
	local pendingUserMoment
	if localUserId ~= nil then
		pendingUserMoment = MomentsGetMomentsUserStore(false).getPendingUserMoments(false)[localUserId]
	end
	local postOutcomeRecord, matchedByCorrelationId = findPostOutcomeRecord(
		pendingUserMoment or {},
		parsed.correlationId
	)
	if localUserId == nil or postOutcomeRecord == nil then
		result:debug(
			"event=post_outcome_toast status={} decision=shown reason=unmatched correlationId={}",
			parsed.status,
			parsed.correlationId
		)
		return
	end
	dispatchPostOutcome({
		outcome = parsed,
		record = postOutcomeRecord,
		userId = localUserId,
		matchedByCorrelationId = matchedByCorrelationId,
		shownElsewhere =
			if SharedFlags.FFlagMomentsPostFeedbackListener then callback ~= nil and callback() ~= nil else nil,

		hideToast = function()
			if not FFlagMomentsHidePostOutcomeToast then
				return false, "hide_flag_off"
			end
			local v = if callback ~= nil then callback() else nil
			if v ~= nil then
				return false, v
			end
			if not sendrPostOutcomeToast.dismiss(p) then
				return false, "no_notification_id"
			end
			return true, nil
		end,
	})
end

return handlePostOutcomeToast