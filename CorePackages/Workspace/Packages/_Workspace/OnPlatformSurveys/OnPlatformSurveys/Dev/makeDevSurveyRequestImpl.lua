local OnPlatformSurveys = script:FindFirstAncestor("OnPlatformSurveys")
local parent = OnPlatformSurveys.Parent

local Promise = require(parent.Promise)

local InlineQuestionType = require(OnPlatformSurveys.Enums.InlineQuestionType)
local InlineSurveyTypes = require(OnPlatformSurveys.Types.InlineSurveyTypes)

local questions = {
	{
		questionId = "q1",
		type = InlineQuestionType.MultipleChoiceSingle,
		title = "How would you rate your experience today?",
		required = true,
		choices = {
			{ id = "great", label = "Great" },
			{ id = "ok", label = "Okay" },
			{
				id = "bad",
				label = "Not great",
			},
		},
	},
}

local questions2 = {
	{
		questionId = "rating",
		type = InlineQuestionType.MultipleChoiceSingle,
		title = "How would you rate your experience today?",
		required = true,
		choices = {
			{ id = "great", label = "Great", next = "details" },
			{ id = "ok", label = "Okay", next = "details" },
			{ id = "bad", label = "Not great", next = "issues" },
		},
	},
	{
		questionId = "issues",
		type = InlineQuestionType.MultipleChoiceMulti,
		title = "What went wrong?",
		required = true,
		choices = {
			{ id = "performance", label = "Performance" },
			{ id = "bugs", label = "Bugs" },
			{ id = "confusing", label = "Confusing to use" },
		},
	},
	{
		questionId = "details",
		type = InlineQuestionType.Text,
		title = "Anything else you'd like to share?",
	},
}

local function isResponseUrl(text: string): boolean -- 1 equivalent call inferred from this helper
	return string.sub(text, -16) == "/survey/response"
end

local function makeRequestImplFor(surveyId: string, questions) -- 2 equivalent calls inferred from this helper
	return function(text: string, _: string, _)
		return Promise.new(function(resolve)
			task.delay(0.4, function()
				if isResponseUrl(text) then -- inferred equivalent call
					resolve({
						responseBody = { responseId = "dev-response" },
						responseCode = 200,
					})
				else
					resolve({
						responseBody = {
							surveyId = surveyId,
							shouldPromptSurvey = true,
							questions = questions,
						},
						responseCode = 200,
					})
				end
			end)
		end)
	end
end

local function makeRequestImpl()
	return makeRequestImplFor("dev-survey", questions) -- inferred equivalent call
end

local function makeBranchingRequestImpl()
	return makeRequestImplFor("dev-branching-survey", questions2) -- inferred equivalent call
end

return {
	makeRequestImpl = makeRequestImpl,
	makeBranchingRequestImpl = makeBranchingRequestImpl,
	QUESTIONS = questions,
	BRANCHING_QUESTIONS = questions2,
	SURVEY_ID = "dev-survey",
	BRANCHING_SURVEY_ID = "dev-branching-survey",
	RESPONSE_DELAY_SECONDS = 0.4,
}