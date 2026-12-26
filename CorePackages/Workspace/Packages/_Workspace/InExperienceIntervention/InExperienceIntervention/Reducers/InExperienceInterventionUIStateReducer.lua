local InExperienceIntervention = script:FindFirstAncestor("InExperienceIntervention")
local parent = InExperienceIntervention.Parent

local Types = require(InExperienceIntervention.Utils.Types)
local constants = require(parent.InterventionShared).Utils.Constants
local uiStateActions = constants.UIStateActions
local duration = game:DefineFastInt("ChatInterventionUIRateLimitWindowSec", 5)
local defineFastFlag = game:DefineFastFlag("RateLimitNudgeToast", false)
local defineFastFlag2 = game:DefineFastFlag("RateLimitTimeoutToast", false)
local defineFastFlag3 = game:DefineFastFlag("RateLimitNudgeDialog", false)
local defineFastFlag4 = game:DefineFastFlag("RateLimitTimeoutDialog", false)

local function InExperienceInterventionUIStateReducer(p, data)
	local clone = table.clone(p)
	local kind = data.type

	local elapsed = DateTime.now().UnixTimestamp - p.dispatchTimestamp
	local flag = elapsed < duration
	local flag2 = data.treatmentType == p.treatmentType

	local v = false
	if defineFastFlag2 then
		local flag3 = data.treatmentType == constants.TreatmentType.ChatTimeoutChatAttempt
			and p.treatmentType == constants.TreatmentType.ChatTimeoutGameJoin
			or data.treatmentType == constants.TreatmentType.ChatTimeoutGameJoin
				and p.treatmentType == constants.TreatmentType.ChatTimeoutChatAttempt

		local isChatTimeoutChatAttempt = data.treatmentType == constants.TreatmentType.ChatTimeoutChatAttempt
			or data.treatmentType == constants.TreatmentType.ChatTimeoutGameJoin
		v = flag2 and isChatTimeoutChatAttempt or flag3
	end

	local v2 = false
	if defineFastFlag then
		local isChatNudgeToast = data.treatmentType == constants.TreatmentType.ChatNudgeToast
		v2 = isChatNudgeToast and flag2
	end

	local v3 = false
	if defineFastFlag3 then
		local isChatNudgeDialog = data.treatmentType == constants.TreatmentType.ChatNudgeDialog
		v3 = isChatNudgeDialog and flag2
	end

	local v4 = false
	if defineFastFlag4 then
		local isChatTimeoutDialog = data.treatmentType == constants.TreatmentType.ChatTimeoutDialog
		v4 = isChatTimeoutDialog and flag2
	end

	local v5 = (v or v2 or v3 or v4) and flag

	if kind == uiStateActions.ToggleNotificationDialog and not v5 then
		clone.isShown = data.isShown
		clone.treatmentType = data.treatmentType
		clone.detail = data.detail or {}
		clone.endTime = data.endTime or 0
		clone.dispatchTimestamp = data.dispatchTimestamp
		return clone
	end

	if v5 then
		print("Chat intervention UI treatment rate limited: ", data.treatmentType)
	end

	return p
end

return InExperienceInterventionUIStateReducer