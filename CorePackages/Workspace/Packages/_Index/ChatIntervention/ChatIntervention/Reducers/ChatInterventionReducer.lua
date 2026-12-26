local ChatIntervention = script:FindFirstAncestor("ChatIntervention")
local parent = ChatIntervention.Parent
local Rodux = require(parent.Rodux)
local Actions = ChatIntervention.Actions
local llama = require(parent.llama)
local Dictionary = llama.Dictionary

local UpdateShowChatFeedbackModalAction = require(Actions.UpdateShowChatFeedbackModalAction)
local UpdateShowChatFeedbackPillAction = require(Actions.UpdateShowChatFeedbackPillAction)
local UpdateShowChatNudgeModalAction = require(Actions.UpdateShowChatNudgeModalAction)
local UpdateShowChatTimeoutModalAction = require(Actions.UpdateShowChatTimeoutModalAction)

local v = {
	isShowChatFeedbackModal = false,
	isShowChatFeedbackPill = false,
	isShowChatNudgeModal = false,
	isShowChatTimeoutModal = false,
}

local function setIsShowChatTimeoutModal(p, isShowChatTimeoutModal)
	return Dictionary.set(p, "isShowChatTimeoutModal", isShowChatTimeoutModal.isShow)
end

local function setIsShowChatNudgeModal(p, isShowChatNudgeModal)
	return Dictionary.set(p, "isShowChatNudgeModal", isShowChatNudgeModal.isShow)
end

local function setIsShowChatFeedbackModal(p, isShowChatFeedbackModal)
	return Dictionary.set(p, "isShowChatFeedbackModal", isShowChatFeedbackModal.isShow)
end

local function setIsShowChatFeedbackPill(p, isShowChatFeedbackPill)
	return Dictionary.set(p, "isShowChatFeedbackPill", isShowChatFeedbackPill.isShow)
end

return Rodux.createReducer(v, {
	[UpdateShowChatFeedbackModalAction.name] = setIsShowChatFeedbackModal,
	[UpdateShowChatFeedbackPillAction.name] = setIsShowChatFeedbackPill,
	[UpdateShowChatNudgeModalAction.name] = setIsShowChatNudgeModal,
	[UpdateShowChatTimeoutModalAction.name] = setIsShowChatTimeoutModal,
})