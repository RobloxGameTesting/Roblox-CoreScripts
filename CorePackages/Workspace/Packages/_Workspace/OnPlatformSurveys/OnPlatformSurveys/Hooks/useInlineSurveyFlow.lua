local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)

local SharedFlags = require(parent.SharedFlags)
local FFlagInlineSurveyEnhancements = SharedFlags.FFlagInlineSurveyEnhancements
local FFlagInlineSurveyBranching = SharedFlags.FFlagInlineSurveyBranching
local FFlagInlineSurveyPartialResponse = SharedFlags.FFlagInlineSurveyPartialResponse

local inlineSurveyHelpers = require(OnPlatformSurveys.Utils.inlineSurveyHelpers)
local inlineSurveyApi = require(OnPlatformSurveys.Api.inlineSurveyApi)
local Phase = require(OnPlatformSurveys.Enums.Phase)
local inlineSurveyReducer = require(OnPlatformSurveys.Hooks.inlineSurveyReducer)
local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local function releaseKeyboardFocus() -- 2 equivalent calls inferred from this helper
	local focusedTextBox = UserInputService:GetFocusedTextBox()
	if focusedTextBox ~= nil then
		focusedTextBox:ReleaseFocus()
	end
end

local function useInlineSurveyFlow(data)
	local networkImpl = data.networkImpl
	local eventType = data.eventType

	local v, fn = React.useReducer(
		inlineSurveyReducer.reducer,
		data.hasInvite == true,
		inlineSurveyReducer.getInitialState
	)

	local ref = React.useRef(0)

	local ref2 = React.useRef(false)

	local ref3 = React.useRef(v)
	ref3.current = v
	local ref4 = React.useRef(data.onClose)
	ref4.current = data.onClose
	local ref5 = React.useRef(data.onComplete)
	ref5.current = data.onComplete
	local ref6 = React.useRef(data.onEligible)
	ref6.current = data.onEligible
	local ref7 = React.useRef(false)

	local callback = React.useCallback(function()
		local current = ref.current + 1
		ref.current = current
		ref2.current = false
		ref7.current = false
		fn({ type = "fetchRequested" })
		inlineSurveyApi.fetchInlineSurvey(networkImpl, eventType)
			:andThen(function(response)
				if ref.current ~= current then
					return
				end
				fn({ type = "questionsReceived", response = response })
			end)
			:catch(function(err)
				if ref.current ~= current then
					return
				end
				warn("Inline survey fetch failed:", err)
				fn({ type = "fetchFailed" })
			end)
	end, { networkImpl, eventType })

	local callback2 = React.useCallback(function()
		local current = ref3.current
		if ref2.current then
			return
		end
		local question = current.questions[current.index]
		local surveyId = current.surveyId
		if question == nil or surveyId == nil then
			return
		end

		local mergedCurrentAnswer = inlineSurveyHelpers.mergeCurrentAnswerIntoBatch(
			current.answersByQuestionId,
			question,
			current.answer
		)

		local questions
		if FFlagInlineSurveyBranching then
			questions = inlineSurveyHelpers.getVisitedQuestions(current.questions, mergedCurrentAnswer)
		else
			questions = current.questions
		end
		if not inlineSurveyHelpers.canSubmitAll(questions, mergedCurrentAnswer) then
			return
		end

		local idempotencyKey = current.idempotencyKey or HttpService:GenerateGUID(false)
		local submitPayload = inlineSurveyHelpers.buildSubmitPayload(
			surveyId,
			questions,
			mergedCurrentAnswer,
			idempotencyKey
		)

		if #submitPayload.answers == 0 then
			fn({ type = "submitSucceeded" })
			return
		end

		local current2 = ref.current + 1
		ref.current = current2
		ref2.current = true
		fn({ type = "submitStarted", idempotencyKey = idempotencyKey })
		inlineSurveyApi.submitSurveyResponse(networkImpl, submitPayload)
			:andThen(function(_)
				if ref.current ~= current2 then
					return
				end
				ref2.current = false
				fn({ type = "submitSucceeded" })
			end)
			:catch(function(err)
				if ref.current ~= current2 then
					return
				end
				ref2.current = false
				warn("Inline survey submit failed:", err)
				fn({ type = "submitFailed" })
			end)
	end, { networkImpl })

	local submit = React.useCallback(function()
		local current = ref3.current
		local question = current.questions[current.index]
		if question == nil or ref2.current then
			return
		end

		if not FFlagInlineSurveyEnhancements then
			callback2()
			return
		end

		if not inlineSurveyHelpers.canAdvance(
			current.questions,
			current.index,
			current.answersByQuestionId,
			current.answer
		) then
			return
		end
		releaseKeyboardFocus() -- inferred equivalent call

		if inlineSurveyHelpers.isLastQuestion(current.questions, current.index, current.answer) then
			callback2()
		else
			fn({ type = "next" })
		end
	end, { callback2 })

	local retry = React.useCallback(function()
		if ref3.current.errorType == "submit" then
			callback2()
		else
			callback()
		end
	end, { callback2, callback })

	local setAnswer = React.useCallback(function(answer)
		fn({ type = "setAnswer", answer = answer })
	end, {})

	local callback3 = React.useCallback(function()
		if ref2.current then
			return
		end
		local current = ref3.current
		local surveyId = current.surveyId
		if surveyId == nil or current.phase == Phase.Completed then
			return
		end
		local idempotencyKey = current.idempotencyKey or HttpService:GenerateGUID(false)
		local submitPayload = inlineSurveyHelpers.buildSubmitPayload(
			surveyId,
			current.questions,
			current.answersByQuestionId,
			idempotencyKey,
			{ finished = false }
		)
		if #submitPayload.answers == 0 then
			return
		end
		inlineSurveyApi.submitSurveyResponse(networkImpl, submitPayload):catch(function(err)
			warn("Inline survey partial submit failed:", err)
		end)
	end, { networkImpl })

	local dismiss = React.useCallback(function()
		if FFlagInlineSurveyEnhancements then
			releaseKeyboardFocus() -- inferred equivalent call
		end
		if FFlagInlineSurveyPartialResponse then
			callback3()
		end
		ref.current += 1
		ref2.current = false
		fn({ type = "dismissed" })
	end, if FFlagInlineSurveyPartialResponse then { callback3 } else {})

	local acceptInvite = React.useCallback(function()
		fn({ type = "inviteAccepted" })
	end, {})

	local declineInvite = React.useCallback(function()
		ref.current += 1
		ref2.current = false
		fn({ type = "inviteDeclined" })
	end, {})

	React.useEffect(function()
		callback()
		return function()
			ref.current += 1
		end
	end, { callback })

	React.useEffect(function()
		if v.phase == Phase.Completed and ref5.current then
			ref5.current()
		elseif v.phase == Phase.Closed and ref4.current then
			ref4.current()
		elseif (v.phase == Phase.Started or v.phase == Phase.Invite) and not ref7.current and ref6.current then
			ref7.current = true
			ref6.current()
		end
	end, { v.phase })

	return {
		state = v,
		setAnswer = setAnswer,
		submit = submit,
		retry = retry,
		dismiss = dismiss,
		acceptInvite = acceptInvite,
		declineInvite = declineInvite,
	}
end

return useInlineSurveyFlow