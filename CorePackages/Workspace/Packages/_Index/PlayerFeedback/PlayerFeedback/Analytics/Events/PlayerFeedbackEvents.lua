local PlayerFeedback = script:FindFirstAncestor("PlayerFeedback")
local parent = PlayerFeedback.Parent
local Constants = require(script.Parent.Parent.Constants)
local Cryo = require(parent.Cryo)
local t = require(parent.t)
local mutedError = require(parent.Loggers).mutedError

local optional = t.optional(t.strictInterface({
	categoryType = t.optional(t.string),
	value = t.optional(t.string),
}))
local function gamePlayerFeedbackEvent(player) -- 11 equivalent calls inferred from this helper
	return function(object, placeId, p)
		local success, result = optional(p)
		if not success then
			mutedError(result)
		end

		local v = { placeId = placeId }
		if p then
			v = Cryo.Dictionary.join(v, p)
		end
		object:sendEventDeferred(Constants.Context.GamePlayerFeedback, player, v)
	end
end

return {
	ClickPlayerFeedbackPromptCta = gamePlayerFeedbackEvent(Constants.EventNames.ClickPlayerFeedbackPromptCta), -- inferred equivalent call
	PlayerFeedbackPromptMounted = gamePlayerFeedbackEvent(Constants.EventNames.PlayerFeedbackPromptMounted), -- inferred equivalent call
	DismissPlayerFeedbackPrompt = gamePlayerFeedbackEvent(Constants.EventNames.DismissPlayerFeedbackPrompt), -- inferred equivalent call
	PlayerFeedbackFormModalMounted = gamePlayerFeedbackEvent(Constants.EventNames.PlayerFeedbackFormModalMounted), -- inferred equivalent call
	DismissPlayerFeedbackFormModal = gamePlayerFeedbackEvent(Constants.EventNames.DismissPlayerFeedbackFormModal), -- inferred equivalent call
	ClickPlayerFeedbackFormModalDisclaimer = gamePlayerFeedbackEvent(Constants.EventNames.ClickPlayerFeedbackFormModalDisclaimer), -- inferred equivalent call

	ClickPlayerFeedbackFormAbuseReportPrompt = gamePlayerFeedbackEvent(Constants.EventNames.ClickPlayerFeedbackFormAbuseReportPrompt), -- inferred equivalent call

	TogglePlayerFeedbackFormModalReason = gamePlayerFeedbackEvent(Constants.EventNames.TogglePlayerFeedbackFormModalReason), -- inferred equivalent call

	FocusPlayerFeedbackFormModalComment = gamePlayerFeedbackEvent(Constants.EventNames.FocusPlayerFeedbackFormModalComment), -- inferred equivalent call

	ClickPlayerFeedbackFormModalSubmit = gamePlayerFeedbackEvent(Constants.EventNames.ClickPlayerFeedbackFormModalSubmit), -- inferred equivalent call

	SubmitPlayerFeedbackFailCommentValidation = gamePlayerFeedbackEvent(Constants.EventNames.SubmitPlayerFeedbackFailCommentValidation), -- inferred equivalent call
}