local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local Dash = require(parent.Dash)

local FFlagInlineSurveyBranching = require(parent.SharedFlags).FFlagInlineSurveyBranching

local inlineSurveyHelpers = require(OnPlatformSurveys.Utils.inlineSurveyHelpers)
local Phase = require(OnPlatformSurveys.Enums.Phase)
local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local answer = {}

local function getInitialState(hasInvite: boolean?)
	return {
		phase = Phase.Loading,
		hasInvite = hasInvite == true,
		questions = {},
		index = 1,
		answersByQuestionId = {},
		answer = answer,
		surveyId = nil,
		idempotencyKey = nil,
		errorType = nil,
	}
end

local function closedState(hasInvite: boolean)
	return Dash.join(getInitialState(hasInvite), { phase = Phase.Closed })
end

local function reducer(data, data2)
	if data2.type == "fetchRequested" then
		return getInitialState(data.hasInvite)
	elseif data2.type == "questionsReceived" then
		local response = data2.response

		if response == nil or response.shouldPromptSurvey ~= true then
			return closedState(data.hasInvite)
		end
		local questions = response.questions
		if questions == nil or #questions == 0 then
			return closedState(data.hasInvite)
		end
		return Dash.join(getInitialState(data.hasInvite), {
			phase = if data.hasInvite then Phase.Invite else Phase.Started,
			questions = questions,
			surveyId = response.surveyId,
		})
	elseif data2.type == "fetchFailed" then
		return Dash.join(data, { phase = Phase.Error, errorType = "fetch" })
	elseif data2.type == "setAnswer" then
		return Dash.join(data, { answer = data2.answer })
	elseif data2.type == "next" then
		local answersByQuestionId = inlineSurveyHelpers.mergeCurrentAnswerIntoBatch(
			data.answersByQuestionId,
			data.questions[data.index],
			data.answer
		)

		local index
		if FFlagInlineSurveyBranching then
			index = inlineSurveyHelpers.resolveNextIndex(data.questions, data.index, data.answer) or data.index + 1
		else
			index = data.index + 1
		end
		return Dash.join(data, {
			index = index,
			answersByQuestionId = answersByQuestionId,
			answer = answer,
			errorType = Dash.None,
		})
	elseif data2.type == "submitStarted" then
		return Dash.join(data, {
			phase = Phase.Submitting,
			answersByQuestionId = inlineSurveyHelpers.mergeCurrentAnswerIntoBatch(
				data.answersByQuestionId,
				data.questions[data.index],
				data.answer
			),
			idempotencyKey = data2.idempotencyKey,
			errorType = Dash.None,
		})
	elseif data2.type == "submitSucceeded" then
		return Dash.join(data, { phase = Phase.Completed, errorType = Dash.None })
	elseif data2.type == "submitFailed" then
		return Dash.join(data, { phase = Phase.Error, errorType = "submit" })
	elseif data2.type == "inviteAccepted" then
		return Dash.join(data, { phase = Phase.Started })
	elseif data2.type == "inviteDeclined" then
		return closedState(data.hasInvite)
	elseif data2.type == "dismissed" then
		return closedState(data.hasInvite)
	end

	return data
end

return {
	getInitialState = getInitialState,
	reducer = reducer,
}